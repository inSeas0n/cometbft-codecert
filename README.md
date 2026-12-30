# CometBftCodeCert

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
  <img alt="CometBftCodeCert v1.0.0 Verification Hero" src="assets/hero-light.svg" width="900">
</picture>

[![Lean 4.37.0](https://img.shields.io/badge/Lean-4.37.0_Pure--Init-7C3AED)](lean/lean-toolchain)
[![Palomar 7/7](https://img.shields.io/badge/Palomar-7%2F7_Kernels-1A73E8)](comparator.json)
[![ConstellationCore v4.0.0](https://img.shields.io/badge/ConstellationCore-v4.0.0_Pillar_47-0F9D58)](artifacts/constellation_core_pin.json)
[![Go Parity](https://img.shields.io/badge/Go_Parity-168%2F168_(r%3D1.0)-137333)](artifacts/go_parity_report.json)
[![CVE Reintro](https://img.shields.io/badge/CVE--Reintro-8%2F8_Caught-D93025)](artifacts/rc_cve_reintro_receipt.json)
[![License: MIT](https://img.shields.io/badge/License-MIT-374151)](LICENSE)

Machine-checked Pure-`Init` Lean `4.37.0` real-code formal verification of **`cometbft/cometbft v0.38.27`** (`5c01e19cd89342a8f9687000be177786f1014b2a`, Interchain BFT consensus engine) across `5` historical security advisories (`H1–H5`, `2024–2026`), `3` targeted light-client/Merkle/evidence mutants (`M1–M3`), and weighted BFT quorum laws (`Q1`, `L1`, `K1`, `E1`). Dogfoods vendored **`ConstellationCore v4.0.0`** (`Pillar 47 UniversalSixPillarBridge` + `CryptoPrim`), backed by **`168/168`** live Pure-Go (`CGO_ENABLED=0`) parity vectors (`Pearson r = 1.0`), **`8/8`** isolated `TemporaryDirectory()` CVE-reintroduction catches, and **`7/7`** Palomar multi-kernel replay (`KERNEL_PARANOID` + Kernel #6 `#trusted_closure` + Kernel #7 `QED_LEAF`).

## Verified Security & BFT Consensus Surface (`H1–H5`, `M1–M3`, `Q1/L1/K1/E1`)

| ID | Advisory / Type | Domain Module | `CometBFT v0.38.27` Anchor | Lean Disproof / Law | TempDir Go Reintro |
| :--- | :--- | :--- | :--- | :--- | :---: |
| `H1` | `GHSA-xhmq-g59g-c4cv` (`2026-12-05`) | BFT Time (`WeightedMedian`) | `types/time/time.go` | `h1_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H2` | `CSA-2026-001` (`GHSA-c32p-wcqj-j677`, Tachyon) | Commit Addr Binding | `types/validation.go` | `h2_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H3` | `ASA-2025-003` (`GHSA-hrhf-2vcr-ghch`) | `BitArray` Bounds | `libs/bits/bit_array.go` | `h3_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H4` | `ASA-2025-002` (`GHSA-r3r4-g7hq-pq4f`) | Block `PartSet` Index | `types/part_set.go` | `h4_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H5` | `ASA-2024-001` (`GHSA-qr8r-m495-7hc4`) | ABCI2 Vote Extensions | `types/params.go` | `h5_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `M1` | Mutant: Light Header Expiry | Light Client (`M1`/`L1`) | `light/verifier.go` | `m1_mutated_violates_spec` | `PASS_BUG_CAUGHT` |
| `M2` | Mutant: RFC 6962 `0x00`/`0x01` Collapse | Merkle `SimpleProof` (`M2`/`K1`) | `crypto/merkle/hash.go` | `m2_mutated_violates_spec` | `PASS_BUG_CAUGHT` |
| `M3` | Mutant: Same-`BlockID` Self-Duplicate | Evidence Slashing (`M3`/`E1`) | `evidence/verify.go` | `m3_mutated_violates_spec` | `PASS_BUG_CAUGHT` |

Offline defensive audit of pinned `v0.38.27` reports **`CLEAR_PUBLIC_PATCHED_UPSTREAM`** (`8/8` guards verified, `0` unpatched defects, `0` crash/DoS payloads, `0` Go `"unsafe"`/`"C"`/`//go:linkname`).

## Anti-Goodhart Dual-TCB & Proof Footprint

The `<= 5.0%` Tier-1 human-audit budget is strictly enforced over the **4-strata project-owned denominator (`5,788` LOC)**, excluding vendored `ConstellationCoreSingle.lean` (`v4.0.0`, `30,100` stripped / `36,896` raw LOC):

| Stratum | Scope | Stripped LOC | Owned % | Repo % |
| :--- | :--- | :---: | :---: | :---: |
| **1. Tier-1 Security Spec** | `Spec/SecuritySpec.lean` (human-audited) | `40` | **`0.6911%`** | `0.1115%` |
| **2. Tier-2 Models** | `Spec/{BftQuorum,LightClient,Merkle,Evidence,PartSet}Spec.lean` | `356` | `6.1507%` | `0.9920%` |
| **3. Disjoint Lean Proofs** | `Proofs/`, `BugInjection/`, `Challenge`, `VerifyAxioms`, `EmitGoldenVectors`, `CometBftCodeCert` | `1,899` | `32.8093%` | `5.2915%` |
| **4. Safe Host Harness** | Pure-Go `harness/` (`1,205` LOC, `0 unsafe`) + Python (`2,288` LOC) | `3,493` | `60.3490%` | `9.7331%` |
| **Project-Owned Total** | **4-Strata Tier-1 Denominator (Vendor Excluded)** | **`5,788`** | **`100.00%`** | `16.1280%` |
| **5. Vendored Canon** | `Vendor/ConstellationCoreSingle.lean` (`v4.0.0`, verbatim) | `30,100` | *(excluded)* | `83.8720%` |
| **Full-Repo Total** | **5-Strata Sum (`rc` bridge: `34,650 + 33 + 1,205 = 35,888`)** | **`35,888`** | — | **`100.00%`** |

All **`78/78`** public project-owned theorems (`44` zero-axiom `[]` + `34` `[propext]`, `97` owned total with `19` private helpers, `2,411` repo-wide declarations with vendored `ConstellationCore v4.0.0`) depend on `0 Classical.choice`, `0 Quot.sound`, `0 sorryAx`, and `0 native_decide`. See [TRUSTED_BASE.md](docs/TRUSTED_BASE.md) and [REPORT.md](docs/REPORT.md) for full details.

## Quickstart Reproduction

```bash
# Run from the repository root (cometbft-codecert/)
sha256sum -c SHA256SUMS.txt

# 1. Build Pure-Init Lean 4.37.0 proof tower, verify 168 golden vectors & 8/8 neg controls
(cd lean && lake build && lake env lean -D warningAsError=true -D warn.sorry=true --run EmitGoldenVectors.lean --stdout | diff -u ../artifacts/golden_vectors.json -)
(cd lean && for f in neg/neg_*.lean; do ! lake env lean -D warningAsError=true -D warn.sorry=true "$f"; done)

# 2. Shallow-clone read-only CometBFT v0.38.27 pin (gitignored) and warm Go cache
git clone --depth 1 --branch v0.38.27 https://github.com/cometbft/cometbft.git third_party/cometbft
python3 scripts/pin_upstream.py --verify --pretty
(cd third_party/cometbft && GOWORK=off go mod download)

# 3. Run Pure-Go 168-vector parity & 8/8 witnesses, then isolated TempDir CVE-reintro
(cd harness && CGO_ENABLED=0 GOTOOLCHAIN=local GOWORK=off GOPROXY=off go test -mod=readonly -v -count=1 .)
python3 -m scripts.run_cve_reintro . --spec artifacts/cve_reintro_spec.json --pretty

# 4. Run Dual-TCB self-test (13/13), boundary audit, live audit, pytest, and ruff
python3 -m scripts.trust_audit self-test --pretty
python3 -m scripts.trust_audit boundary . --pretty
python3 -m scripts.audit_live_cometbft . --pretty
uv run --no-project --with pytest --with pyyaml pytest tests/ -v -p no:cacheprovider
uv run --no-project --with ruff ruff check --no-cache scripts/ tests/
```

<!-- fleet:constellation:start -->
Part of the [Jordan D. Endres](https://jordanendres.com) Formal Verification Constellation (`ConstellationCore v4.0.0` Pillar 47 `UniversalSixPillarBridge` · Palomar 7-kernel certified · Pure-Go suite alongside `etcd-codecert`, `coredns-codecert`, `traefik-codecert`, `argocd-codecert`, and `nats-codecert`).
<!-- fleet:constellation:end -->

## Attribution & Non-Affiliation

Authored by **Jordan D. Endres** (`Independent Researcher`, Madison, WI; `jdendres93@gmail.com`; ORCID [`0009-0007-1081-324X`](https://orcid.org/0009-0007-1081-324X); [`https://jordanendres.com`](https://jordanendres.com)) with AI assistance from Gemini 4 Neon xHigh. Independent personal research; not affiliated with, endorsed by, or sponsored by Google LLC, Google DeepMind, Alphabet Inc., Springer Nature / Nature Portfolio, Interchain Foundation, or the CometBFT Project. Released under the [MIT License](LICENSE).
