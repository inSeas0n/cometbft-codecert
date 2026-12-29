#!/usr/bin/env python3
"""Emit canonical Go HF bug-injection export (8 rows) gated live by scripts.audit_live_cometbft."""

from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import sys
from typing import Any

_REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
if str(_REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(_REPO_ROOT))

from scripts.audit_live_cometbft import run_live_audit

UPSTREAM_REPO = "https://github.com/cometbft/cometbft"
UPSTREAM_TAG = "v0.38.27"
UPSTREAM_COMMIT = "5c01e19cd89342a8f9687000be177786f1014b2a"

BUG_METADATA: dict[str, dict[str, Any]] = {
    "H1": {"severity": "MEDIUM", "cvss": None, "patched_version": "0.38.27", "companion_commit": None},
    "H2": {"severity": "CRITICAL", "cvss": None, "patched_version": "0.38.21", "companion_commit": None},
    "H3": {"severity": "HIGH", "cvss": None, "patched_version": "0.38.19", "companion_commit": None},
    "H4": {"severity": "HIGH", "cvss": None, "patched_version": "0.38.17", "companion_commit": None},
    "H5": {"severity": "HIGH", "cvss": None, "patched_version": "0.38.3", "companion_commit": None},
    "M1": {"severity": "MUTANT", "cvss": None, "patched_version": "0.38.27", "companion_commit": None},
    "M2": {"severity": "MUTANT", "cvss": None, "patched_version": "0.38.27", "companion_commit": None},
    "M3": {"severity": "MUTANT", "cvss": None, "patched_version": "0.38.27", "companion_commit": None},
}


def emit_hf_export(repo_root: pathlib.Path) -> tuple[dict[str, Any], int]:
    """Build canonical HF bug-injection export gated fail-closed by live audit_live_cometbft."""
    live_audit = run_live_audit(repo_root)
    embargoed = (
        bool(live_audit.get("auto_embargo_latched", True))
        or int(live_audit.get("unpatched_defects_found", 1)) > 0
        or live_audit.get("upstream_checkout_present") is False
        or live_audit.get("ok") is False
        or live_audit.get("status") != "CLEAR_PUBLIC_PATCHED_UPSTREAM"
    )
    if embargoed:
        return (
            {
                "schema_version": "1.0.0",
                "dataset": "cometbft-codecert-bug-injection",
                "language": "go",
                "domain": "go_bft_consensus_engine",
                "upstream_repo": UPSTREAM_REPO,
                "upstream_tag": UPSTREAM_TAG,
                "upstream_commit": UPSTREAM_COMMIT,
                "auto_embargo_latched": True,
                "embargo_status": "embargo_unpatched_or_missing",
                "total_rows": 0,
                "rows": [],
            },
            2,
        )

    spec = json.loads((repo_root / "artifacts" / "cve_reintro_spec.json").read_text(encoding="utf-8"))
    reintro = json.loads((repo_root / "artifacts" / "cve_reintro_report.json").read_text(encoding="utf-8"))
    reintro_by_id = {c["case_id"]: c for c in reintro["cases"]}

    hf_rows: list[dict[str, Any]] = []
    for c in spec["cases"]:
        cid = str(c["case_id"])
        category = str(c["category"])
        subdir = "Historical" if category == "historical_cve" else "Mutants"
        wpath = repo_root / "lean" / "CometBftCodeCert" / "BugInjection" / subdir / cid / "witness.json"
        wmeta = json.loads(wpath.read_text(encoding="utf-8"))
        ppath = repo_root / c["patch"]
        pbytes = ppath.read_bytes().replace(b"\r\n", b"\n")
        psha = hashlib.sha256(pbytes).hexdigest()
        assert psha == c["patch_sha256"], f"patch sha mismatch on {cid}"
        pdiff = pbytes.decode("utf-8")
        assert hashlib.sha256(pdiff.encode("utf-8")).hexdigest() == psha
        r_case = reintro_by_id[cid]
        assert r_case["verdict"] == "PASS_BUG_CAUGHT", f"{cid} did not pass cve-reintro"

        bmeta = BUG_METADATA[cid]
        hf_rows.append(
            {
                "bug_id": cid,
                "case_id": cid,
                "category": category,
                "domain": "go_bft_consensus_engine",
                "advisory_id": c["advisory_id"],
                "ghsa_id": c["ghsa_id"],
                "severity": bmeta["severity"],
                "cvss": bmeta["cvss"],
                "patched_version": bmeta["patched_version"],
                "fix_commit": wmeta["upstream_fix_commit"],
                "companion_commit": bmeta["companion_commit"],
                "upstream_repo": UPSTREAM_REPO,
                "upstream_tag": UPSTREAM_TAG,
                "upstream_commit": UPSTREAM_COMMIT,
                "language": "go",
                "target_files": c["target_files"],
                "patch": c["patch"],
                "patch_sha256": psha,
                "patch_diff": pdiff,
                "lean_file": c["lean_file"],
                "lean_disproof_theorem": c["lean_disproof_theorem"],
                "witness_token": c["expected_witness_token"],
                "cve_reintro_status": r_case["verdict"],
                "license": "MIT",
                "embargo_status": "clear_public_patched_upstream",
            }
        )

    return (
        {
            "schema_version": "1.0.0",
            "dataset": "cometbft-codecert-bug-injection",
            "language": "go",
            "domain": "go_bft_consensus_engine",
            "upstream_repo": UPSTREAM_REPO,
            "upstream_tag": UPSTREAM_TAG,
            "upstream_commit": UPSTREAM_COMMIT,
            "auto_embargo_latched": False,
            "embargo_status": "clear_public_patched_upstream",
            "total_rows": len(hf_rows),
            "rows": hf_rows,
        },
        0,
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Emit fail-closed HF bug-injection export")
    parser.add_argument("repo_root", nargs="?", default=".")
    parser.add_argument("--write", default="", help="Optional output path (default: stdout only)")
    parser.add_argument("--pretty", action="store_true")
    args = parser.parse_args(argv)

    repo_root = pathlib.Path(args.repo_root).resolve()
    hf_export, rc = emit_hf_export(repo_root)
    text = json.dumps(hf_export, indent=2 if args.pretty else None) + "\n"
    if args.write:
        wp = pathlib.Path(args.write)
        if not wp.is_absolute():
            wp = repo_root / wp
        wp.parent.mkdir(parents=True, exist_ok=True)
        wp.write_text(text, encoding="utf-8", newline="\n")
    sys.stdout.write(text)
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
