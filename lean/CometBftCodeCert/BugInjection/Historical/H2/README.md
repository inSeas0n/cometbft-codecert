# H2: CSA-2026-001 (GHSA-c32p-wcqj-j677)

- **Title:** CSA-2026-001 (Tachyon): Commit Signature Index-to-ValidatorAddress Binding Bypass
- **Target File(s):** `types/validation.go`
- **Revert/Mutant Patch:** `patches/H2_ghsa_c32p_tachyon_commit_addr_binding.diff`
- **Witness Token:** `WITNESS_H2_TACHYON_COMMIT_ADDR_SPOOF`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_spec`
