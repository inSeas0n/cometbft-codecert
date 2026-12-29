# Trusted Computing Base & Modeling Boundaries (`CometBftCodeCert v1.0.0`)

This document specifies the exact Trusted Computing Base (TCB), Anti-Goodhart Dual-TCB accounting, zero-residual `rc trust-audit boundary` reconciliation, static scanner falsification controls, and explicit modeling assumptions for `CometBftCodeCert` targeting **`cometbft/cometbft v0.38.27`** (`5c01e19cd89342a8f9687000be177786f1014b2a`).

---

## 1. Anti-Goodhart Dual-TCB Accounting (Frozen Post-Build Ground Truth)

To prevent vendored proof libraries from artificially diluting the human-audited specification ratio, `scripts/trust_audit.py` enforces the `<= 5.0%` Tier-1 specification ceiling strictly over the **4-strata project-owned denominator (`5,743` LOC)**, completely excluding Stratum 5 (`lean/Vendor/ConstellationCoreSingle.lean`). Both partitions are reported verbatim from `artifacts/trust_boundary_report.json`:

| Stratum | Scope | Files | Stripped LOC | Owned % | Full-Repo % |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **1. Tier-1 Security Spec** | `lean/CometBftCodeCert/Spec/SecuritySpec.lean` | `1` | `40` | **`0.6965%`** | `0.1116%` |
| **2. Tier-2 Models** | `lean/CometBftCodeCert/Spec/{BftQuorum,LightClient,Merkle,Evidence,PartSet}Spec.lean` | `5` | `356` | `6.1989%` | `0.9932%` |
| **3. Disjoint Lean Proofs** | `Proofs/` (`861`), `BugInjection/` (`473`), `Challenge` (`46`), `VerifyAxioms` (`79`), `EmitGoldenVectors` (`426`), `CometBftCodeCert` (`14`) | `35` | `1,899` | `33.0663%` | `5.2981%` |
| **4. Safe Host Harness** | Pure-Go `harness/` (`1,205`, `0 unsafe`/`C`) + Python `scripts/` & `tests/` (`2,243`, `0 eval`/`exec`/`ctypes`) | `11` | `3,448` | `60.0383%` | `9.6197%` |
| **Project-Owned Total** | **4-Strata Anti-Goodhart Denominator (`partition_sum_exact: true`)** | **`52`** | **`5,743`** | **`100.0000%`** | `16.0227%` |
| **5. Vendored Canon** | `lean/Vendor/ConstellationCoreSingle.lean` (`v4.0.0`, `36,896` raw lines, verbatim) | `1` | `30,100` | *(excluded)* | `83.9773%` |
| **Full-Repo Total** | **5-Strata Complete Repository Sum** | **`53`** | **`35,843`** | — | **`100.0000%`** |

### Per-Module Tier-1 & Tier-2 Breakdown (`artifacts/trust_boundary_report.json["per_file"]`)

| Module Path | Stratum | Stripped LOC | Raw Lines | Public Thms | Private Thms |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `lean/CometBftCodeCert/Spec/SecuritySpec.lean` | Tier-1 Spec | `40` | `87` | `0` | `0` |
| `lean/CometBftCodeCert/Spec/BftQuorumSpec.lean` | Tier-2 Model | `164` | `234` | `0` | `0` |
| `lean/CometBftCodeCert/Spec/LightClientSpec.lean` | Tier-2 Model | `41` | `62` | `0` | `0` |
| `lean/CometBftCodeCert/Spec/MerkleSpec.lean` | Tier-2 Model | `66` | `98` | `0` | `0` |
| `lean/CometBftCodeCert/Spec/EvidenceSpec.lean` | Tier-2 Model | `48` | `66` | `0` | `0` |
| `lean/CometBftCodeCert/Spec/PartSetSpec.lean` | Tier-2 Model | `37` | `69` | `0` | `0` |
| `lean/CometBftCodeCert/Proofs/BftQuorumProofs.lean` | Disjoint Proof | `427` | `492` | `13` | `13` |
| `lean/CometBftCodeCert/Proofs/LightClientProofs.lean` | Disjoint Proof | `164` | `204` | `9` | `6` |
| `lean/CometBftCodeCert/Proofs/MerkleProofs.lean` | Disjoint Proof | `69` | `105` | `11` | `0` |
| `lean/CometBftCodeCert/Proofs/EvidenceProofs.lean` | Disjoint Proof | `69` | `94` | `6` | `0` |
| `lean/CometBftCodeCert/Proofs/PartSetProofs.lean` | Disjoint Proof | `79` | `107` | `7` | `0` |
| `lean/CometBftCodeCert/Proofs/CompositionProofs.lean` | Disjoint Proof | `53` | `70` | `3` | `0` |
| `lean/CometBftCodeCert/BugInjection/**` (`25` files) | Disjoint Proof | `473` | `741` | `29` | `0` |
| `lean/Vendor/ConstellationCoreSingle.lean` | Vendored Canon | `30,100` | `36,896` | `1,586` | `728` |

---

## 2. Exact Zero-Residual Reconciliation With `rc trust-audit boundary`

`rc trust-audit boundary . --exclude-dir third_party --exclude-dir neg` scans Lean (`42` files) and Python (`9` files), omitting Go (`2` files under `harness/`) and triple-quoted non-blank Python docstring lines:

- `rc trust-audit boundary` `machine_verified_loc` = **`32,395`** (`40 + 356 + 1,899 + 30,100 = 32,395`, **`0` Lean LOC delta**)
- `rc trust-audit boundary` `safe_host_loc` = **`2,211`** (`2,243` Python LOC − `32` non-blank docstring lines = `2,211`, **`0` Python LOC delta**)
- `rc trust-audit boundary` `total_loc` = **`34,606`** (`beta_audit = 0.0000%`, `sorry_count = 0`, `critical_lean_hole_count = 0`, `PASS_BOUNDARY_WITHIN_BUDGET`)
- **Exact Zero-Residual Bridge:** `34,606 (rc) + 32 (Python docstrings) + 1,205 (Pure-Go harness) = 35,843 == full_repo_total_loc` (`0` residual).

---

## 3. Literal-Aware Static Scanners & Hard-Negative Self-Tests (`13/13`)

`scripts/trust_audit.py` scans every tracked Lean, Go, and Python source file with zero file exemptions:

1. **Go Lexer (`strip_go_comments` / `tokenize_go_and_directives` / `scan_go_forbidden`):** Lexes interpreted double-quoted strings with full escape unquoting (`\xHH`, `\uHHHH`, `\UHHHHHHHH`, octal `\ooo`), raw backtick strings, rune literals, `//`, and `/* ... */` comments before detecting `"unsafe"`, `"C"` (cgo), compact/backtick imports, and `//go:linkname`.
2. **Lean Lexer (`strip_lean_comments_and_strings` / `scan_lean_forbidden`):** Strips `--`, nested `/- ... -/`, French-quoted identifiers, raw strings, Name literals, and non-primed char literals while keeping nested `<ident>!"...{...}..."` interpolation expressions live, flagging `sorry`, `sorryAx`, `admit`, `native_decide`, `grind`, `unsafe`, `partial`, `implemented_by`, `extern`, `debug.skipKernelTC`, and `axiom`.
3. **Zero-Exemption Python AST Scanner (`scan_python_forbidden`):** Uses stdlib `ast.parse` and `ast.walk` with fixed-point alias propagation across `Import`, `ImportFrom`, `Assign`, `AnnAssign`, tuple/list unpacking, `builtins.__dict__`, dynamic `getattr`, and non-`False` `shell=`/`**{"shell": True}` kwargs across all `.py` files (including `scripts/trust_audit.py` itself).
4. **Hard-Negative Self-Tests (`python -m scripts.trust_audit self-test`, `13/13` pass):** Covers `/*` string-literal bypasses, compact/backtick/escaped Go `"unsafe"`/`"C"` imports, `COMPILE_ERROR_NOT_WITNESS` scrubbing, Lean `--`/char/primed-ident/French-quote/interpolation evasions, Python AST fixed-point evasions, and `anti_goodhart_vendor_excluded`.

---

## 4. Palomar 7-Kernel & Axiom Footprint

- **Palomar 5/5 External Kernels (`KERNEL_PARANOID`) + Kernel #6 (`PASS_TRUSTED_CLOSURE`) + Kernel #7 (`ESC-14 QED_LEAF passed`):** `lean-kernel-challenge`, `leanchecker-paranoid`, `nanoda_bin`, `con-leche`, and `con-ron` (`lean4lean` skipped due to Lean `v4.37.0` `.olean` header version), plus `0` smuggled definitions outside `Spec/` (`Proofs/` strictly definition-free) and `0` `partial`/`unsafe`/`@[implemented_by]`/`@[extern]` declarations in compiled `.olean` environments (`trust_critical_count = 0`, `ESC-01..ESC-14 = 0`, profile `C3/A`).
- **Project-Owned Public Axiom Split (`78` theorems in `lean/VerifyAxioms.lean`):** **`44`** literally zero-axiom (`[]`) + **`34`** `[propext]` (`Proofs/`: `15 [] + 34 [propext]`; `BugInjection/Historical/`: `20 [] + 0 [propext]`; `BugInjection/Mutants/`: `9 [] + 0 [propext]`). **`0 Classical.choice`**, **`0 Quot.sound`**, **`0 sorryAx`**, **`0 native_decide`**.
- **Challenge Surface (`lean/Challenge.lean`):** `45` theorems pinned `1:1` with `comparator.json` (`19 [] + 26 [propext]`).
- **Negative Controls (`lean/neg/neg_01..neg_08.lean`):** `8/8` lowercase NTFS-safe controls fail closed (`rc = 1`) on ground `by decide` kernel refutation.

---

## 5. Modeling Boundaries & Explicit Assumptions

1. **Lean-to-Go Refinement Boundary:** Pure-`Init` Lean `4.37.0` proves security invariants over mathematical models of `CometBFT v0.38.27` (`BftQuorumSpec`, `LightClientSpec`, `MerkleSpec`, `EvidenceSpec`, `PartSetSpec`). Semantic fidelity against the compiled Go engine is empirically locked by **`168/168`** live Pure-Go (`CGO_ENABLED=0`) parity vectors (`12` suites × `14`, `Pearson r = 1.0`, `0` inline re-implementations) and **`8/8`** isolated `TemporaryDirectory()` CVE-reintroduction catches (`PASS_BUG_CAUGHT`, `live_repo_unchanged: true`), rather than a mechanized Go-to-Lean compiler extraction proof.
2. **Cryptographic Abstraction:** Ed25519/Secp256k1 signature unforgeability and SHA-256 collision resistance (`m2_no_second_preimage_under_crhf`) are assumed axiomatically as abstract properties in Lean while exercised with real cryptographic keys and live SHA-256 digests (`crypto/ed25519`, `crypto/secp256k1`, `crypto/merkle`) in `harness/`.
3. **Deterministic Timestamp & Key Encoding:** Lean models BFT timestamps, block heights, and validator addresses over `Nat` (and `SignedHeight` for `int64` governance heights). The Go parity harness embeds `Nat` timestamps as UTC integer-second offsets from a fixed Unix epoch and orders deterministic `BlockID` hashes lexicographically to preserve exact comparison order with `types/time.WeightedMedian`, `light.HeaderExpired`, `evidence.IsEvidenceExpired`, and `types.DuplicateVoteEvidence.ValidateBasic`.
4. **Windows-Safe LTS Upstream Pin (`v0.38.27`):** `CometBFT v0.38.27` (`5c01e19cd89342a8f9687000be177786f1014b2a`, released `2026-12-05`) is pinned in `artifacts/upstream_pin.json` (`22/22` LF-canonical SHA-256 digests). Upstream `v0.40.1` ships the same `GHSA-xhmq-g59g-c4cv` fix but contains a trailing-space path (`.github/workflows/e2e-nightly-38x.yml `) incompatible with Windows NTFS checkout; `v0.38.27` builds and checks out cleanly on both Windows and Linux.
5. **External Trusted Tools:** Lean `4.37.0` kernel, external Palomar checkers (`leanchecker`, `nanoda_bin`, `con-leche`, `con-ron`), Go `1.27.4` compiler (`CGO_ENABLED=0`), upstream Go crypto packages, and standard OS/Python runtime libraries form the external execution TCB.
