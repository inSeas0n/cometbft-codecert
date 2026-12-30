#!/usr/bin/env python3
"""End-to-end release verification suite for CometBftCodeCert (cometbft/cometbft v0.38.27)."""

from __future__ import annotations

import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys

import yaml

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
if str(REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(REPO_ROOT))

from scripts.audit_live_cometbft import run_live_audit
from scripts.pin_upstream import verify_upstream_pin
from scripts.trust_audit import audit_boundary, run_self_test

ALLOWED_PUBLIC_CODECERT_SLUGS = {
    "cometbft-codecert",
    "etcd-codecert",
    "coredns-codecert",
    "traefik-codecert",
    "argocd-codecert",
    "nats-codecert",
    "caddy-codecert",
    "libcrux-codecert",
    "wasmtime-codecert",
}

WORKSTATION_PATH_RE = re.compile(
    r"(?:[A-Za-z]:[/\\]+(?:Us"
    + r"ers|Anti"
    + r"gravity)|App"
    + r"Data[/\\]+Local[/\\]+Temp|\bj"
    + r"dend\b)",
    re.IGNORECASE,
)
CODECERT_SLUG_RE = re.compile(r"\b[a-z0-9_-]+-codecert\b")
LEAN_THM_BACKTICK_RE = re.compile(r"`((?:CometBftCodeCert\.)?(?:Proofs|BugInjection(?:\.[A-Za-z0-9_]+)+)\.[a-z][A-Za-z0-9_']*)`")


def test_upstream_pin_and_live_sha256() -> None:
    pin_path = REPO_ROOT / "artifacts" / "upstream_pin.json"
    res = verify_upstream_pin(REPO_ROOT, pin_path)
    assert res["ok"] is True, f"upstream pin verification failed: {res}"
    assert res["upstream_tag"] == "v0.38.27"
    assert res["upstream_commit"] == "5c01e19cd89342a8f9687000be177786f1014b2a"
    assert res["pinned_file_count"] == 22
    if res["upstream_present"]:
        assert res["live_files_verified"] == 22


def test_constellation_core_v400_vendor_pin_verbatim() -> None:
    pin = json.loads((REPO_ROOT / "artifacts" / "constellation_core_pin.json").read_text(encoding="utf-8"))
    vendor_path = REPO_ROOT / pin["vendored_path"]
    assert vendor_path.is_file()
    raw = vendor_path.read_bytes()
    expected = "5fc450f2ff026aad7317fd4086b1601c3d3eca12dd79d5ec28502b3cf2de8bf6"
    assert len(raw) == 1593724
    assert hashlib.sha256(raw).hexdigest() == expected
    assert pin["sha256"] == expected
    assert pin["source_version"] == "v4.0.0"
    assert pin["version"] == "4.0.0"
    assert "ConstellationCore.UniversalSixPillarBridge" in pin["pillars_consumed"]
    assert pin["excluded_from_tier1_tcb"] is True


def test_lean_zero_choice_and_palomar_pins() -> None:
    comp = json.loads((REPO_ROOT / "comparator.json").read_text(encoding="utf-8"))
    comp_sub = json.loads((REPO_ROOT / "comparator" / "cometbft.json").read_text(encoding="utf-8"))
    assert comp == comp_sub
    assert comp["lake_dir"] == "lean"
    assert comp["solution_module"] == "CometBftCodeCert"
    assert comp["lean_toolchain"] == "leanprover/lean4:v4.37.0"
    assert len(comp["theorems"]) == 45
    assert len(comp["paranoid_kernel_receipt"]["kernels_passed"]) == 5

    chal_txt = (REPO_ROOT / "lean" / "Challenge.lean").read_text(encoding="utf-8")
    chal_thms = re.findall(r"#print axioms\s+([A-Za-z0-9_.']+)", chal_txt)
    assert chal_thms == comp["theorems"]
    chal_info = [ln for ln in chal_txt.splitlines() if ln.strip().startswith("/-- info:")]
    assert len(chal_info) == 45
    assert sum(1 for ln in chal_info if "does not depend on any axioms" in ln) == 19
    assert sum(1 for ln in chal_info if "depends on axioms: [propext]" in ln) == 26
    for line in chal_info:
        assert "Classical.choice" not in line
        assert "Quot.sound" not in line
        assert "sorryAx" not in line

    va_txt = (REPO_ROOT / "lean" / "VerifyAxioms.lean").read_text(encoding="utf-8")
    va_thms = set(re.findall(r"#print axioms\s+([A-Za-z0-9_.']+)", va_txt))
    va_info = [ln for ln in va_txt.splitlines() if ln.strip().startswith("/-- info:")]
    assert len(va_info) == 78
    assert sum(1 for ln in va_info if "does not depend on any axioms" in ln) == 44
    assert sum(1 for ln in va_info if "depends on axioms: [propext]" in ln) == 34
    for line in va_info:
        assert "Classical.choice" not in line
        assert "Quot.sound" not in line
        assert "sorryAx" not in line

    # Guard docs/REPORT.md theorem names against VerifyAxioms.lean
    report_path = REPO_ROOT / "docs" / "REPORT.md"
    if report_path.is_file():
        report_txt = report_path.read_text(encoding="utf-8")
        short_to_full = {t.split(".")[-1]: t for t in va_thms}
        for match in LEAN_THM_BACKTICK_RE.findall(report_txt):
            leaf = match.split(".")[-1]
            if leaf != "lean" and not leaf[0].isupper():
                assert match in va_thms or leaf in short_to_full, (
                    f"Theorem {match} cited in docs/REPORT.md missing from VerifyAxioms.lean"
                )


def test_lean_neg_controls_case_safe_and_count() -> None:
    neg_dir = REPO_ROOT / "lean" / "neg"
    assert neg_dir.is_dir()
    files = sorted(p.name for p in neg_dir.glob("*.lean"))
    assert len(files) == 8
    assert [name for name in files if name.startswith("Neg")] == []
    assert all(name.startswith("neg_") for name in files)


def test_golden_vectors_and_go_parity_locks() -> None:
    gv = json.loads((REPO_ROOT / "artifacts" / "golden_vectors.json").read_text(encoding="utf-8"))
    assert gv["total_vectors"] == 168
    assert len(gv["vectors"]) == 168

    per_suite: dict[str, dict[str, int]] = {}
    for v in gv["vectors"]:
        b = per_suite.setdefault(v["cve"], {"total": 0, "accept": 0, "reject": 0})
        b["total"] += 1
        b["accept" if v["lean_bit"] == 1 else "reject"] += 1
    assert len(per_suite) == 12
    assert all(st["total"] == 14 and st["accept"] == 7 and st["reject"] == 7 for st in per_suite.values())

    parity = json.loads((REPO_ROOT / "artifacts" / "go_parity_report.json").read_text(encoding="utf-8"))
    assert parity["ok"] is True
    assert parity["total_vectors"] == 168
    assert parity["agreed_vectors"] == 168
    assert parity["pearson_r"] == 1.0
    assert parity["integer_gate_20agr_ge_17tot"] is True
    assert parity["epistemic_null_n_ge_5"] is True
    assert "elapsed_sec" not in parity

    for rel in ("README.md", "llms.txt", "docs/REPORT.md", "formalization.yaml"):
        p = REPO_ROOT / rel
        assert p.is_file(), f"missing {rel}"
        assert "168" in p.read_text(encoding="utf-8"), f"total_vectors 168 missing in {rel}"


def test_cve_reintro_and_rc_receipt_consistency() -> None:
    spec = json.loads((REPO_ROOT / "artifacts" / "cve_reintro_spec.json").read_text(encoding="utf-8"))
    rep = json.loads((REPO_ROOT / "artifacts" / "cve_reintro_report.json").read_text(encoding="utf-8"))
    rc_rec = json.loads((REPO_ROOT / "artifacts" / "rc_cve_reintro_receipt.json").read_text(encoding="utf-8"))

    assert len(spec["cases"]) == 8
    assert rep["ok"] is True
    assert rep["passed_cases"] == 8
    assert rep["total_cases"] == 8
    assert rep["silent_pass_mirages"] == 0
    assert rep["compile_error_mirages"] == 0
    assert rep["live_repo_unchanged"] is True
    assert rep["u_curve_divergence_detected"] is False
    assert "elapsed_sec" not in rep

    assert rc_rec["live_repo_unchanged"] is True
    assert len(rc_rec["cases"]) == 8
    assert all(c["verdict"] == "PASS_BUG_CAUGHT" for c in rc_rec["cases"])

    for c in spec["cases"]:
        cid = c["case_id"]
        subdir = "Historical" if c["category"] == "historical_cve" else "Mutants"
        wdir = REPO_ROOT / "lean" / "CometBftCodeCert" / "BugInjection" / subdir / cid
        for req_name in ("Witness.lean", "NonVacuity.lean", "Disproof.lean", "witness.json", "README.md"):
            assert (wdir / req_name).is_file(), f"missing {wdir / req_name}"
        wmeta = json.loads((wdir / "witness.json").read_text(encoding="utf-8"))
        pbytes = (REPO_ROOT / c["patch"]).read_bytes().replace(b"\r\n", b"\n")
        psha = hashlib.sha256(pbytes).hexdigest()
        assert psha == c["patch_sha256"]
        assert psha == wmeta["patch_sha256"]
        assert c["expected_witness_token"] == wmeta["witness_token"]
        assert c["patch"] == wmeta["patch"]


def test_trust_audit_self_test_and_dual_tcb_boundary() -> None:
    st = run_self_test()
    assert st["ok"] is True
    assert st["passed"] is True
    for key in (
        "reject_unsafe_after_slash_star_string_literal",
        "reject_compact_go_unsafe_and_cgo_import",
        "reject_go_escaped_unsafe_and_cgo_import",
        "accept_clean_go_with_comment_and_string_mentions",
        "reject_compile_error_mirage",
        "reject_lean_sorry_after_dash_dash_string_literal",
        "reject_lean_sorry_after_quote_char_literal",
        "reject_lean_hole_after_primed_ident",
        "reject_lean_sorry_after_french_quote_ident",
        "reject_lean_sorry_in_string_interpolation",
        "accept_clean_lean_escaped_and_raw_strings",
        "reject_python_ast_evasions",
        "anti_goodhart_vendor_excluded",
    ):
        assert st["checks"][key] is True, f"self-test failed: {key}"

    live = audit_boundary(REPO_ROOT, tier1_max_pct=5.0)
    saved = json.loads((REPO_ROOT / "artifacts" / "trust_boundary_report.json").read_text(encoding="utf-8"))
    assert live["ok"] is True
    assert live["tier1_gate_pass"] is True
    assert live["vendor_pin_ok"] is True
    assert live["strata_4_project_owned"]["tier1_owned_pct"] <= 5.0
    assert live["strata_4_project_owned"]["partition_sum_exact"] is True
    assert live["violations"] == []
    assert live["strata_4_project_owned"] == saved["strata_4_project_owned"]
    assert live["strata_5_full_repo"] == saved["strata_5_full_repo"]
    assert live["theorems"] == saved["theorems"]


def test_live_audit_and_hf_export_fail_closed(tmp_path: pathlib.Path) -> None:
    saved_audit = json.loads((REPO_ROOT / "artifacts" / "live_audit_report.json").read_text(encoding="utf-8"))
    assert saved_audit["status"] == "CLEAR_PUBLIC_PATCHED_UPSTREAM"
    assert saved_audit["auto_embargo_latched"] is False
    assert saved_audit["unpatched_defects_found"] == 0
    assert saved_audit["crash_or_dos_payloads_authored"] == 0
    assert saved_audit["checks_passed"] == 8
    if (REPO_ROOT / "third_party" / "cometbft").is_dir():
        live = run_live_audit(REPO_ROOT)
        assert live["status"] == "CLEAR_PUBLIC_PATCHED_UPSTREAM"
        assert live["auto_embargo_latched"] is False
        assert live["per_file"] == saved_audit["per_file"]

    hf = json.loads((REPO_ROOT / "artifacts" / "hf_bug_injection_export.json").read_text(encoding="utf-8"))
    assert hf["language"] == "go"
    assert hf["domain"] == "go_bft_consensus_engine"
    assert hf["total_rows"] == 8
    assert len(hf["rows"]) == 8
    key_set = set(hf["rows"][0].keys())
    for row in hf["rows"]:
        assert set(row.keys()) == key_set
        assert row["language"] == "go"
        assert row["domain"] == "go_bft_consensus_engine"
        assert row["category"] in {"historical_cve", "mutant"}
        assert row["cve_reintro_status"] == "PASS_BUG_CAUGHT"
        assert row["embargo_status"] == "clear_public_patched_upstream"
        pbytes = (REPO_ROOT / row["patch"]).read_bytes().replace(b"\r\n", b"\n")
        assert hashlib.sha256(pbytes).hexdigest() == row["patch_sha256"]
        assert hashlib.sha256(row["patch_diff"].encode("utf-8")).hexdigest() == row["patch_sha256"]

    # Unmocked fail-closed test 1: missing upstream checkout MUST latch embargo
    missing_res = run_live_audit(tmp_path)
    assert missing_res["ok"] is False
    assert missing_res["auto_embargo_latched"] is True
    assert missing_res["status"] == "EMBARGOED_UNPATCHED_LIVE_DEFECT"

    # Unmocked fail-closed test 2: unpatched upstream files MUST latch embargo
    fake_up = tmp_path / "third_party" / "cometbft"
    for rel in (
        "types/time/time.go",
        "types/validation.go",
        "libs/bits/bit_array.go",
        "types/part_set.go",
        "types/params.go",
        "light/verifier.go",
        "crypto/merkle/hash.go",
        "evidence/verify.go",
    ):
        fp = fake_up / rel
        fp.parent.mkdir(parents=True, exist_ok=True)
        fp.write_text("package stub\n", encoding="utf-8", newline="\n")
    unpatched_res = run_live_audit(tmp_path)
    assert unpatched_res["ok"] is False
    assert unpatched_res["auto_embargo_latched"] is True
    assert unpatched_res["unpatched_defects_found"] == 8

    # Unmocked fail-closed test 3: direct CLI emit_exports.py with stripped PYTHONPATH MUST exit rc=2, 0 rows
    clean_env = os.environ.copy()
    clean_env.pop("PYTHONPATH", None)
    out_emb = tmp_path / "embargo_out.json"
    proc = subprocess.run(
        [sys.executable, "-B", str(REPO_ROOT / "scripts" / "emit_exports.py"), str(tmp_path), "--write", str(out_emb)],
        env=clean_env,
        capture_output=True,
        text=True,
        check=False,
    )
    assert proc.returncode == 2
    emb_doc = json.loads(out_emb.read_text(encoding="utf-8"))
    assert emb_doc["total_rows"] == 0
    assert emb_doc["auto_embargo_latched"] is True
    assert emb_doc["embargo_status"] == "embargo_unpatched_or_missing"


def test_formalization_yaml_and_metadata_budgets() -> None:
    fy = yaml.safe_load((REPO_ROOT / "formalization.yaml").read_text(encoding="utf-8"))
    assert fy["version"] == "v0.4"
    assert fy["project"]["name"] == "CometBftCodeCert"
    assert fy["automation"]["golden_vectors"] == 168
    assert fy["automation"]["lean_pos_files"] == 42
    assert fy["automation"]["lean_neg_files"] == 8
    assert fy["status"]["sorry_count"] == 0
    assert len(fy["status"]["main_results"]) >= 8
    assert all("declaration" in mr for mr in fy["status"]["main_results"])

    assert (REPO_ROOT / "llms.txt").stat().st_size <= 2560
    assert (REPO_ROOT / "AGENTS.md").stat().st_size <= 2048
    assert (REPO_ROOT / "README.md").stat().st_size <= 12288


def _verify_git_remotes(repo_root: pathlib.Path, *, require_no_remotes: bool = False) -> list[str]:
    """Validate git remotes: allow clean public CI clones by default; fail closed on leaks or strict mode."""
    rem = subprocess.run(
        ["git", "-C", str(repo_root), "remote"],
        capture_output=True,
        text=True,
        check=True,
    )
    remotes = [ln.strip() for ln in rem.stdout.splitlines() if ln.strip()]
    if require_no_remotes:
        assert remotes == [], f"unexpected git remotes under strict no-remote mode: {remotes}"
    for name in remotes:
        url = subprocess.run(
            ["git", "-C", str(repo_root), "remote", "get-url", name],
            capture_output=True,
            text=True,
            check=True,
        ).stdout.strip()
        assert WORKSTATION_PATH_RE.search(url) is None, f"workstation path leak in remote {name}: {url}"
        for slug in CODECERT_SLUG_RE.findall(url):
            assert slug in ALLOWED_PUBLIC_CODECERT_SLUGS, f"unexpected slug {slug} in remote {name}: {url}"
    return remotes


def test_zero_workstation_leaks_and_zero_git_remotes() -> None:
    fake_json = json.dumps({"repo_root": "C:" + "\\" + "Antigravity" + "\\" + "demo"})
    assert WORKSTATION_PATH_RE.search(fake_json) is not None

    scan_paths = (
        list((REPO_ROOT / "artifacts").glob("*.json"))
        + list((REPO_ROOT / "docs").glob("*.md"))
        + [
            REPO_ROOT / "README.md",
            REPO_ROOT / "llms.txt",
            REPO_ROOT / "AGENTS.md",
            REPO_ROOT / "SECURITY.md",
            REPO_ROOT / "CITATION.cff",
            REPO_ROOT / ".zenodo.json",
            REPO_ROOT / "codemeta.json",
            REPO_ROOT / "formalization.yaml",
        ]
    )
    for p in scan_paths:
        if not p.is_file():
            continue
        txt = p.read_text(encoding="utf-8")
        assert WORKSTATION_PATH_RE.search(txt) is None, f"workstation path leak in {p.relative_to(REPO_ROOT)}"
        for slug in CODECERT_SLUG_RE.findall(txt):
            assert slug in ALLOWED_PUBLIC_CODECERT_SLUGS, f"unexpected slug {slug} in {p.relative_to(REPO_ROOT)}"

    strict_no_remotes = os.environ.get("COMETBFT_REQUIRE_NO_REMOTES", "") == "1"
    _verify_git_remotes(REPO_ROOT, require_no_remotes=strict_no_remotes)


def test_git_remote_guard_allows_ci_origin_and_blocks_leaks(tmp_path: pathlib.Path) -> None:
    subprocess.run(["git", "init", str(tmp_path)], capture_output=True, text=True, check=True)
    assert _verify_git_remotes(tmp_path, require_no_remotes=True) == []

    subprocess.run(
        ["git", "-C", str(tmp_path), "remote", "add", "origin", "https://github.com/inSeas0n/cometbft-codecert.git"],
        capture_output=True,
        text=True,
        check=True,
    )
    assert _verify_git_remotes(tmp_path, require_no_remotes=False) == ["origin"]

    strict_failed = False
    try:
        _verify_git_remotes(tmp_path, require_no_remotes=True)
    except AssertionError:
        strict_failed = True
    assert strict_failed is True

    subprocess.run(
        ["git", "-C", str(tmp_path), "remote", "set-url", "origin", "https://github.com/inSeas0n/unlisted-codecert.git"],
        capture_output=True,
        text=True,
        check=True,
    )
    slug_failed = False
    try:
        _verify_git_remotes(tmp_path, require_no_remotes=False)
    except AssertionError:
        slug_failed = True
    assert slug_failed is True
