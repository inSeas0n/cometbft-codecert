#!/usr/bin/env python3
"""Programmatic LF-canonical upstream pin generator and verifier for CometBFT v0.38.27."""

from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import subprocess
import sys

UPSTREAM_REPO = "https://github.com/cometbft/cometbft"
UPSTREAM_TAG = "v0.38.27"
UPSTREAM_COMMIT = "5c01e19cd89342a8f9687000be177786f1014b2a"
UPSTREAM_LICENSE = "Apache-2.0"

PINNED_FILES = [
    "go.mod",
    "go.sum",
    "LICENSE",
    "SECURITY.md",
    "types/time/time.go",
    "types/validation.go",
    "types/validator_set.go",
    "types/vote_set.go",
    "types/vote.go",
    "types/params.go",
    "types/part_set.go",
    "types/block.go",
    "types/evidence.go",
    "state/state.go",
    "light/verifier.go",
    "crypto/merkle/proof.go",
    "crypto/merkle/hash.go",
    "crypto/merkle/tree.go",
    "evidence/verify.go",
    "evidence/pool.go",
    "libs/bits/bit_array.go",
    "consensus/reactor.go",
]


def lf_sha256(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes().replace(b"\r\n", b"\n")).hexdigest()


def build_upstream_pin(repo_root: pathlib.Path) -> dict:
    up = repo_root / "third_party" / "cometbft"
    if not up.is_dir():
        raise RuntimeError(f"missing upstream checkout: {up}")
    head_proc = subprocess.run(
        ["git", "-C", str(up), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
        encoding="utf-8",
        check=True,
    )
    actual_commit = head_proc.stdout.strip()
    if actual_commit != UPSTREAM_COMMIT:
        raise RuntimeError(
            f"upstream HEAD mismatch: got {actual_commit}, expected {UPSTREAM_COMMIT}"
        )

    file_hashes: dict[str, str] = {}
    for rel in PINNED_FILES:
        fp = up / rel
        if not fp.is_file():
            raise RuntimeError(f"missing pinned upstream file: {rel}")
        file_hashes[rel] = lf_sha256(fp)

    return {
        "schema_version": "1.0.0",
        "upstream_repo": UPSTREAM_REPO,
        "upstream_tag": UPSTREAM_TAG,
        "upstream_commit": actual_commit,
        "license": UPSTREAM_LICENSE,
        "local_clone_path": "third_party/cometbft",
        "lf_canonical": True,
        "pinned_file_count": len(file_hashes),
        "file_sha256": file_hashes,
    }


def verify_upstream_pin(repo_root: pathlib.Path, pin_path: pathlib.Path) -> dict:
    if not pin_path.is_file():
        return {"ok": False, "error": f"missing pin file: {pin_path}"}
    pin = json.loads(pin_path.read_text(encoding="utf-8"))
    errors: list[str] = []
    if pin.get("upstream_repo") != UPSTREAM_REPO:
        errors.append("upstream_repo_mismatch")
    if pin.get("upstream_tag") != UPSTREAM_TAG:
        errors.append("upstream_tag_mismatch")
    if pin.get("upstream_commit") != UPSTREAM_COMMIT:
        errors.append("upstream_commit_mismatch")
    if pin.get("license") != UPSTREAM_LICENSE:
        errors.append("license_mismatch")
    if pin.get("lf_canonical") is not True:
        errors.append("lf_canonical_not_true")

    file_sha = pin.get("file_sha256", {})
    if len(file_sha) != len(PINNED_FILES):
        errors.append(f"pinned_count_mismatch:{len(file_sha)}!={len(PINNED_FILES)}")

    up = repo_root / "third_party" / "cometbft"
    upstream_present = up.is_dir()
    if upstream_present:
        head_proc = subprocess.run(
            ["git", "-C", str(up), "rev-parse", "HEAD"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )
        if head_proc.returncode != 0 or head_proc.stdout.strip() != UPSTREAM_COMMIT:
            errors.append(f"live_head_mismatch:{head_proc.stdout.strip()}")

    checked = 0
    for rel, expected in file_sha.items():
        if not re.fullmatch(r"[0-9a-f]{64}", str(expected)):
            errors.append(f"invalid_sha256_format:{rel}")
            continue
        if upstream_present:
            fp = up / rel
            if not fp.is_file():
                errors.append(f"missing_live_file:{rel}")
                continue
            actual = lf_sha256(fp)
            if actual != expected:
                errors.append(f"sha256_drift:{rel}")
            else:
                checked += 1

    return {
        "ok": len(errors) == 0,
        "upstream_present": upstream_present,
        "upstream_tag": pin.get("upstream_tag"),
        "upstream_commit": pin.get("upstream_commit"),
        "pinned_file_count": len(file_sha),
        "live_files_verified": checked,
        "errors": errors,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Generate or verify LF-canonical upstream_pin.json for CometBFT v0.38.27"
    )
    parser.add_argument("repo_root", nargs="?", default=".")
    parser.add_argument("--pin", default="artifacts/upstream_pin.json")
    parser.add_argument("--write", default="", help="Write pin JSON to this path")
    parser.add_argument("--verify", action="store_true", help="Verify existing pin JSON")
    parser.add_argument("--pretty", action="store_true")
    args = parser.parse_args(argv)

    repo_root = pathlib.Path(args.repo_root).resolve()
    pin_path = pathlib.Path(args.pin)
    if not pin_path.is_absolute():
        pin_path = repo_root / pin_path

    if args.verify:
        res = verify_upstream_pin(repo_root, pin_path)
        sys.stdout.write(json.dumps(res, indent=2 if args.pretty else None) + "\n")
        return 0 if res["ok"] else 1

    pin = build_upstream_pin(repo_root)
    text = json.dumps(pin, indent=2) + "\n"
    if args.write:
        wp = pathlib.Path(args.write)
        if not wp.is_absolute():
            wp = repo_root / wp
        wp.parent.mkdir(parents=True, exist_ok=True)
        wp.write_text(text, encoding="utf-8", newline="\n")
    sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
