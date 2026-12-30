# CometBftCodeCert: Pure-Init Lean 4.37.0 Real-Code Formal Verification Report (`cometbft/cometbft v0.38.27`)

## 1. Executive Summary

`CometBftCodeCert` (`v1.0.0`) delivers a machine-checked, Pure-`Init` Lean `4.37.0` [4] real-code formal verification campaign targeting **`cometbft/cometbft v0.38.27`** (commit `5c01e19cd89342a8f9687000be177786f1014b2a`, Apache-2.0), the production Byzantine fault-tolerant (BFT) state-machine replication engine [1, 2] powering Cosmos and Interchain networks. The campaign dogfoods vendored **`ConstellationCore v4.0.0`** (`Pillar 47 UniversalSixPillarBridge` + `CryptoPrim`, exact SHA-256 `5fc450f2ff026aad7317fd4086b1601c3d3eca12dd79d5ec28502b3cf2de8bf6`, `1,593,724` bytes, verbatim unmodified) while strictly excluding vendored canon from the Tier-1 Trusted Computing Base (TCB) denominator.

- **Five Verified Consensus & Cryptographic Domains:** (1) BFT quorum intersection, voting-power safety, BFT `WeightedMedian` time, commit address binding, and `VoteExtensionsEnableHeight` governance updates; (2) Light Client skipping/bisection and trusting-period non-expiry; (3) RFC 6962 [3] Merkle `SimpleProof` `0x00`/`0x01` domain separation and structural bounds; (4) `DuplicateVoteEvidence` equivocation validation and dual-condition expiration; and (5) Block `PartSet` index/size integrity and `BitArray` word-length bounds.
- **Zero-Choice Lean `4.37.0` Proof Tower:** **`78` public project-owned theorems** (`44` literally zero-axiom `[]` + `34` `[propext]`, `97` owned total with `19` private helpers, `2,411` repo-wide declarations including vendored `ConstellationCore v4.0.0`), **`45`** Palomar `Challenge.lean` pins (`19 [] + 26 [propext]`), **`8/8`** genuinely failing lowercase negative controls (`lean/neg/neg_01..08_*.lean`), **`0 Classical.choice`**, **`0 Quot.sound`**, **`0 sorryAx`**, **`0 native_decide`**, **`0 partial`**.
- **Palomar 7-Kernel Certification (`C3/A`):** Passes all `5/5` external Palomar checkers (`KERNEL_PARANOID`), Kernel #6 `#trusted_closure` (`PASS_TRUSTED_CLOSURE`, `0` smuggled constants outside `Spec/`), and Kernel #7 `ESC-14 QED_LEAF` (`passed`, `0` findings across `ESC-01..ESC-14`).
- **Live Unmodified Pure-Go Parity (`CGO_ENABLED=0`):** **`168/168`** golden vectors across `12` suites (`14` vectors per suite: `7` accept + `7` reject) agree identically against unmodified `cometbft v0.38.27` (`agreement_rate = 1.0`, `Pearson r = 1.0`, `0` inline re-implementations, `0` Go `"unsafe"`/`"C"`/`//go:linkname`), with a live Diffo mutation control proving `FAIL_PARITY_MISMATCH` on tampered inputs.
- **Isolated `TemporaryDirectory()` CVE-Reintroduction:** **`8/8 PASS_BUG_CAUGHT`** across `5` real historical CometBFT security advisories (`H1`–`H5`) and `3` targeted consensus/cryptographic mutants (`M1`–`M3`), `0` silent-pass mirages, `0` compile-error mirages, and `live_repo_unchanged = true` across all `1,409` snapshotted upstream files.
- **Anti-Goodhart Dual-TCB & Offline Audit:** Tier-1 `Spec/SecuritySpec.lean` is **`40 / 5,788`** project-owned LOC (**`0.6911% <= 5.0%`**, excluding `30,100` stripped / `36,896` raw LOC vendored canon; `35,888` full-repo LOC; `0`-residual `rc` bridge `34,650 + 33 + 1,205 = 35,888`). Offline defensive audit reports **`CLEAR_PUBLIC_PATCHED_UPSTREAM`** (`8/8` guards verified, `0` unpatched defects, `0` crash/DoS payloads).

---

## 2. Verified Security Advisories, Mutants & Core Laws

| Slot | Advisory / ID | Severity | Upstream File (`v0.38.27`) | Clean Soundness Theorem | Non-Vacuity Disproof Theorem | TempDir Reintro |
| :--- | :--- | :---: | :--- | :--- | :--- | :---: |
| `H1` | `GHSA-xhmq-g59g-c4cv` | Medium | `types/time/time.go` | `Proofs.h1_weightedMedianLoop_strict_majority_safe` | `BugInjection.Historical.H1.h1_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H2` | `CSA-2026-001` (`GHSA-c32p-wcqj-j677`, Tachyon) | Critical | `types/validation.go` | `Proofs.h2_verifyCommitFixed_sound` | `BugInjection.Historical.H2.h2_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H3` | `ASA-2025-003` (`GHSA-hrhf-2vcr-ghch`) | High | `libs/bits/bit_array.go` | `Proofs.h3_bitArraySetIndexSafeFixed_sound` | `BugInjection.Historical.H3.h3_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H4` | `ASA-2025-002` (`GHSA-r3r4-g7hq-pq4f`) | High | `types/part_set.go` | `Proofs.h4_partSetAddAdmitFixed_sound` | `BugInjection.Historical.H4.h4_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `H5` | `ASA-2024-001` (`GHSA-qr8r-m495-7hc4`) | High | `types/params.go` | `Proofs.h5_voteExtValidateUpdateFixed_sound` | `BugInjection.Historical.H5.h5_reverted_violates_spec` | `PASS_BUG_CAUGHT` |
| `M1` | `MUTANT-LIGHT-HEADER-EXPIRY` | Mutant | `light/verifier.go` | `Proofs.l1_lightVerifyNonAdjacentFixed_sound` | `BugInjection.Mutants.M1.m1_mutated_violates_spec` | `PASS_BUG_CAUGHT` |
| `M2` | `MUTANT-MERKLE-DOMAIN-SEP` | Mutant | `crypto/merkle/hash.go` | `Proofs.m2_merkle_domain_separation_disjoint` | `BugInjection.Mutants.M2.m2_mutated_violates_spec` | `PASS_BUG_CAUGHT` |
| `M3` | `MUTANT-EVIDENCE-SELF-DUP` | Mutant | `evidence/verify.go` | `Proofs.m3_verifyDuplicateVoteFixed_sound` | `BugInjection.Mutants.M3.m3_mutated_violates_spec` | `PASS_BUG_CAUGHT` |

### 2.1 BFT Quorum, BFT Time & Governance Updates (`H1`, `H2`, `H5`, `Q1`)

- **`H1` (`GHSA-xhmq-g59g-c4cv`, `types/time/time.go`):** Prior to `v0.38.27`, `WeightedMedian` used non-strict `median <= wt.Weight`. At total power $`T = 3k + 1`$ with minimum commit quorum $`S = 2k + 1`$, $`\lfloor S/2 \rfloor = k`$, letting a sub-one-third Byzantine validator of power $`k`$ force selection of an arbitrarily stale timestamp and halt block production permanently. `Proofs.h1_boundary_3k_plus_1_sub_one_third_blocked` proves universally over every $`k`$ and $`t_{\text{byz}} < t_{\text{honest}}`$ that the strict `<` guard selects $`t_{\text{honest}}`$.
- **`H2` (`CSA-2026-001` Tachyon, `types/validation.go`):** Prior to `v0.38.21`, both `verifyCommitBatch` and `verifyCommitSingle` omitted `bytes.Equal(val.Address, commitSig.ValidatorAddress)` under index-lookup verification, letting a proposer spoof `ValidatorAddress` to inflate timestamp weight inside `MedianTime`. Both `BugInjection.Historical.H2.h2_reverted_violates_spec` (batch) and `BugInjection.Historical.H2.h2_reverted_violates_single_clause` (single) disprove the reverted predicates, and live Go witness `TestWitnessH2_TachyonCommitAddrSpoof` verifies `2/2` clauses across Ed25519 batch and Secp256k1 single paths.
- **`H5` (`ASA-2024-001`, `types/params.go`):** `Proofs.h5_voteExtValidateUpdateFixed_sound` certifies the 10-rule `ConsensusParams.ValidateUpdate` truth table, rejecting negative `VoteExtensionsEnableHeight` (Rule 2) and post-activation modifications (Rule 9). Both clauses are independently disproved (`BugInjection.Historical.H5.h5_reverted_violates_spec`, `BugInjection.Historical.H5.h5_reverted_violates_negative_clause`) and caught live (`2/2` clauses).
- **`Q1` Weighted BFT Quorum Intersection & Canon Dogfood:** `Proofs.q1_bft_quorum_intersection` proves that any two strict `> 2/3` quorums overlap by `> 1/3`, while `Proofs.q1_bft_quorum_intersection_honest_via_canon` and `Proofs.q1_bft_quorum_and_trust_set_intersect_via_canon` dogfood `ConstellationCore v4.0.0` Pillar 47 (`UniversalSixPillarBridge`). `Proofs.q1_totalVotingPowerSafe_bounded` and `Proofs.q1_voteSetAddAdmit_sound` lock `MaxTotalVotingPower` and `VoteSet.AddVote`.

### 2.2 Light Client Skipping & Trusting Period (`M1`, `L1`)

`Proofs.l1_lightVerifyNonAdjacentFixed_sound` and `Proofs.l1_lightVerifyAdjacentFixed_sound` certify `light/verifier.go` (`VerifyNonAdjacent`, `VerifyAdjacent`, `ValidateTrustLevel`, `HeaderExpired`). `Proofs.l1_skipping_overlap_contains_honest`, `Proofs.l1_skipping_unforgeable_via_canon`, and `Proofs.m1_trustPeriodValid_implies_not_expired_via_canon` prove unforgeability under `< 1/3` Byzantine power and dogfood Pillar 47. Reverted mutant `M1` disables `HeaderExpired` and is caught live (`WITNESS_M1_LIGHT_EXPIRED_HEADER_ADMITTED`).

### 2.3 RFC 6962 Merkle Domain Separation & Proof Bounds (`M2`, `K1`)

CometBFT implements RFC 6962 [3] Merkle trees using `0x00` for leaves (`leafHash`) and `0x01` for internal nodes (`innerHash`). `Proofs.m2_merkle_domain_separation_disjoint`, `Proofs.m2_no_second_preimage_under_crhf`, `Proofs.m2_leaf_preimage_injective_via_canon`, `Proofs.m2_inner_preimage_injective_via_canon`, and `Proofs.m2_sha256_pad_leaf_inner_distinct_via_canon` dogfood `ConstellationCore v4.0.0` Pillar 47 + `CryptoPrim` to eliminate leaf-vs-node confusion. Under mutant `M2` (`innerPrefix = 0x00`), presenting `leftHash || rightHash` as a forged 1-leaf proof verifies live against a 2-leaf SHA-256 Merkle root (`WITNESS_M2_MERKLE_SECOND_PREIMAGE_FORGED`). `Proofs.k1_merkleProofVerifyFixed_sound` certifies `MaxAunts = 100`, 32-byte hashes, and positive index/total bounds.

### 2.4 Evidence Equivocation & Expiration (`M3`, `E1`)

`Proofs.m3_verifyDuplicateVoteFixed_sound` and `Proofs.m3_verifyDuplicateVoteFixed_rejects_same_block` prove that `evidence.VerifyDuplicateVote` strictly requires distinct `BlockID`s alongside matching `(height, round, type, validator)` and voting power. Mutant `M3` removes the distinct-`BlockID` guard, enabling honest-validator slashing from duplicated votes (`WITNESS_M3_EVIDENCE_SAME_BLOCK_SLASH`). `Proofs.e1_isEvidenceExpiredFixed_sound` and `Proofs.e1_dupVoteValidateBasic_implies_strict_order` verify the exact `MaxAgeDuration && MaxAgeNumBlocks` conjunction and strict lexicographic `BlockID` ordering.

### 2.5 Block `PartSet` & `BitArray` Bounds (`H3`, `H4`)

- **`H3` (`ASA-2025-003`, `libs/bits/bit_array.go`):** `Proofs.h3_valid_bitArray_index_in_bounds` proves `idx < bits → idx / 64 < (bits + 63) / 64`, and `Proofs.h3_bitArrayValidateBasic_implies_setIndex_safe` bridges `BitArray.ValidateBasic` to OOB-free `SetIndex`. Live witness `TestWitnessH3_BitArrayElemsMismatch` catches both the reverted `ValidateBasic` bypass and the `setIndex` OOB slice panic (`2/2` clauses).
- **`H4` (`ASA-2025-002`, `types/part_set.go`):** `Proofs.h4_partSetAddAdmitFixed_sound` and `Proofs.h4_partValidateBasic_rejects_index_mismatch` certify `part.Index = part.Proof.Index`, `bytesLen <= 65536`, and full 64 KiB inner parts. Reverted `H4` allows installing Part 0's payload and proof into PartSet slot 1 (`WITNESS_H4_PARTSET_INDEX_MISMATCH`).
- **Master Capstones (`Proofs/CompositionProofs.lean`):** `Proofs.master_bft_quorum_and_time_safe`, `Proofs.master_light_merkle_evidence_safe`, and `Proofs.master_partset_and_bitarray_safe` compose all five modules with `0` `BugInjection` imports.

---

## 3. Per-Module Axiom Breakdown & Live Parity Matrix

| Lean Scope | Public Theorems | Zero-Axiom `[]` | `[propext]` Only | `Classical.choice` / `Quot.sound` / `sorryAx` |
| :--- | :---: | :---: | :---: | :---: |
| `CometBftCodeCert.Proofs` (`6` modules) | `49` | `15` | `34` | `0` |
| `CometBftCodeCert.BugInjection.Historical` (`H1`–`H5`) | `20` | `20` | `0` | `0` |
| `CometBftCodeCert.BugInjection.Mutants` (`M1`–`M3`) | `9` | `9` | `0` | `0` |
| **Total Public Project (`VerifyAxioms.lean`)** | **`78`** | **`44`** | **`34`** | **`0`** |

All `12` golden-vector suites (`H1`, `H2`, `H3`, `H4`, `H5`, `Q1`, `M1`, `L1`, `M2`, `K1`, `M3`, `E1`) emit `14` vectors each (`7` accept + `7` reject = **`168` total vectors**), achieving **`168/168`** exact agreement (`Pearson r = 1.0`, `20 * agr >= 17 * tot` satisfied) against unmodified `cometbft v0.38.27` Go APIs. See [TRUSTED_BASE.md](TRUSTED_BASE.md) for the complete 4-strata / 5-strata Anti-Goodhart Dual-TCB tables and zero-residual `rc` reconciliation.

---

## References

1. L. Lamport, R. Shostak, and M. Pease, "The Byzantine Generals Problem," *ACM Transactions on Programming Languages and Systems (TOPLAS)*, vol. 4, no. 3, pp. 382–401, July 1982. DOI: `10.1145/357172.357176`.
2. E. Buchman, J. Kwon, and Z. Milosevic, "The latest gossip on BFT consensus," *arXiv preprint arXiv:1807.04938*, July 2018. https://arxiv.org/abs/1807.04938.
3. B. Laurie, A. Langley, and E. Kasper, "Certificate Transparency," *Internet Engineering Task Force (IETF) RFC 6962*, June 2013. DOI: `10.17487/RFC6962`.
4. L. de Moura and S. Ullrich, "The Lean 4 Theorem Prover and Programming Language," in *Automated Deduction – CADE 28*, Lecture Notes in Computer Science, vol. 12699, pp. 625–635, Springer, 2021. DOI: `10.1007/978-3-030-79876-5_37`.
