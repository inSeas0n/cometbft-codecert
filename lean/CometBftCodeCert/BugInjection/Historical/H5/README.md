# H5: ASA-2024-001 (GHSA-qr8r-m495-7hc4)

- **Title:** ASA-2024-001: VoteExtensionsEnableHeight Governance Parameter Validation Bypass
- **Target File(s):** `types/params.go`
- **Revert/Mutant Patch:** `patches/H5_ghsa_qr8r_vote_ext_enable_height.diff`
- **Witness Token:** `WITNESS_H5_VOTE_EXT_HEIGHT_BYPASS`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_spec`
