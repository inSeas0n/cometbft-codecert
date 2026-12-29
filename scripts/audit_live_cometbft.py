#!/usr/bin/env python3
"""Defensive-only offline live security surface audit for CometBFT v0.38.27."""

from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import sys

UPSTREAM_REPO = "https://github.com/cometbft/cometbft"
UPSTREAM_TAG = "v0.38.27"
UPSTREAM_COMMIT = "5c01e19cd89342a8f9687000be177786f1014b2a"

# Defensive presence assertions verifying all 8 modeled security invariants are active in v0.38.27
INVARIANT_PROBES: list[tuple[str, str, list[str], int]] = [
    (
        "H1_weighted_median_strict",
        "types/time/time.go",
        ["if median < weightedTime.Weight {"],
        1,
    ),
    (
        "H2_tachyon_addr_binding",
        "types/validation.go",
        ["if !bytes.Equal(val.Address, commitSig.ValidatorAddress) {"],
        2,
    ),
    (
        "H3_bitarray_bounds",
        "libs/bits/bit_array.go",
        [
            "if i >= bA.Bits || i/64 >= len(bA.Elems) {",
            "expectedElems := numElements(bA.Size())",
            "if expectedElems != len(bA.Elems) {",
        ],
        1,
    ),
    (
        "H4_partset_index_match",
        "types/part_set.go",
        ["if int64(part.Index) != part.Proof.Index {"],
        1,
    ),
    (
        "H5_vote_ext_enable_height",
        "types/params.go",
        [
            "if updated.Abci.VoteExtensionsEnableHeight < 0 {",
            "if params.ABCI.VoteExtensionsEnableHeight <= h {",
        ],
        1,
    ),
    (
        "M1_light_header_expiry",
        "light/verifier.go",
        ["expirationTime := h.Time.Add(trustingPeriod)", "return !expirationTime.After(now)"],
        1,
    ),
    (
        "M2_merkle_domain_sep",
        "crypto/merkle/hash.go",
        ["leafPrefix  = []byte{0}", "innerPrefix = []byte{1}"],
        1,
    ),
    (
        "M3_evidence_dup_vote",
        "evidence/verify.go",
        ["if e.VoteA.BlockID.Equals(e.VoteB.BlockID) {"],
        1,
    ),
]


def lf_sha256(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes().replace(b"\r\n", b"\n")).hexdigest()


def run_live_audit(repo_root: pathlib.Path) -> dict:
    up = repo_root / "third_party" / "cometbft"
    upstream_present = up.is_dir()
    checks: list[dict] = []
    per_file: dict[str, str] = {}
    unpatched_findings: list[str] = []

    if not upstream_present:
        unpatched_findings.append("missing_upstream_checkout:third_party/cometbft")
    else:
        for cid, rel, needles, min_count in INVARIANT_PROBES:
            fp = up / rel
            if not fp.is_file():
                unpatched_findings.append(f"{cid}:{rel}:missing_file")
                checks.append(
                    {
                        "check_id": cid,
                        "file": rel,
                        "ok": False,
                        "missing_guards": needles,
                    }
                )
                continue
            per_file[rel] = lf_sha256(fp)
            txt = fp.read_bytes().replace(b"\r\n", b"\n").decode("utf-8")
            missing = [n for n in needles if txt.count(n) < min_count]
            ok = len(missing) == 0
            if not ok:
                unpatched_findings.append(f"{cid}:{rel}:missing={missing}")
            checks.append(
                {
                    "check_id": cid,
                    "file": rel,
                    "ok": ok,
                    "missing_guards": missing,
                }
            )

    unpatched_count = len(unpatched_findings)
    auto_embargo = (not upstream_present) or (unpatched_count > 0)
    return {
        "schema_version": "1.0.0",
        "upstream_repo": UPSTREAM_REPO,
        "upstream_tag": UPSTREAM_TAG,
        "upstream_commit": UPSTREAM_COMMIT,
        "upstream_checkout_present": upstream_present,
        "audit_mode": "defensive_offline_static_and_witness",
        "crash_or_dos_payloads_authored": 0,
        "checks_total": len(checks),
        "checks_passed": sum(1 for c in checks if c["ok"]),
        "unpatched_defects_found": unpatched_count,
        "unpatched_live_defects": unpatched_count,
        "unpatched_findings": unpatched_findings,
        "auto_embargo_latched": auto_embargo,
        "ghsa_patched_verified": (not auto_embargo) and len(checks) == len(INVARIANT_PROBES),
        "upstream_security_contact": "security@interchain.io",
        "upstream_advisories_url": "https://github.com/cometbft/cometbft/security/advisories",
        "status": "EMBARGOED_UNPATCHED_LIVE_DEFECT" if auto_embargo else "CLEAR_PUBLIC_PATCHED_UPSTREAM",
        "per_file": per_file,
        "checks": checks,
        "ok": not auto_embargo,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Defensive offline live surface audit for CometBFT v0.38.27"
    )
    parser.add_argument("repo_root", nargs="?", default=".")
    parser.add_argument(
        "--write",
        default="",
        help="Optional output path for live_audit_report.json (default: stdout only)",
    )
    parser.add_argument("--pretty", action="store_true")
    args = parser.parse_args(argv)

    repo_root = pathlib.Path(args.repo_root).resolve()
    report = run_live_audit(repo_root)
    text = json.dumps(report, indent=2 if args.pretty else None) + "\n"
    if args.write:
        wp = pathlib.Path(args.write)
        if not wp.is_absolute():
            wp = repo_root / wp
        wp.write_text(text, encoding="utf-8", newline="\n")
    sys.stdout.write(text)
    return 0 if report["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
