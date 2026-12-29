# H4: ASA-2025-002 (GHSA-r3r4-g7hq-pq4f)

- **Title:** ASA-2025-002: Block Part Index vs Merkle Proof Index Mismatch Stalling Consensus
- **Target File(s):** `types/part_set.go`
- **Revert/Mutant Patch:** `patches/H4_ghsa_r3r4_partset_index_mismatch.diff`
- **Witness Token:** `WITNESS_H4_PARTSET_INDEX_MISMATCH`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Historical.H4.h4_reverted_violates_spec`
