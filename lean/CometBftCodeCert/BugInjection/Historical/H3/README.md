# H3: ASA-2025-003 (GHSA-hrhf-2vcr-ghch)

- **Title:** ASA-2025-003: Invalid BitArray Elems-vs-Bits Length Mismatch and OOB Panic
- **Target File(s):** `libs/bits/bit_array.go`
- **Revert/Mutant Patch:** `patches/H3_ghsa_hrhf_bitarray_elems_mismatch.diff`
- **Witness Token:** `WITNESS_H3_BITARRAY_ELEMS_MISMATCH`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Historical.H3.h3_reverted_violates_spec`
