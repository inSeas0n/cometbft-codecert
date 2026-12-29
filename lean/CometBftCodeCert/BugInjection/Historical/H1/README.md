# H1: GHSA-xhmq-g59g-c4cv

- **Title:** Weighted Median Non-Strict Equality Bug in BFT Time Allows Sub-1/3 Chain Halt
- **Target File(s):** `types/time/time.go`
- **Revert/Mutant Patch:** `patches/H1_ghsa_xhmq_weighted_median_strict_majority.diff`
- **Witness Token:** `WITNESS_H1_WEIGHTED_MEDIAN_BYZ_TIE`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Historical.H1.h1_reverted_violates_spec`
