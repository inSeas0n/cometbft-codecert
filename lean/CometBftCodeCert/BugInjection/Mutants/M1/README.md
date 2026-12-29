# M1: MUTANT-LIGHT-HEADER-EXPIRY (MUTANT-M1)

- **Title:** Light Client Trusting Period HeaderExpired Bypass
- **Target File(s):** `light/verifier.go`
- **Revert/Mutant Patch:** `patches/M1_light_header_expiry_bypass.diff`
- **Witness Token:** `WITNESS_M1_LIGHT_EXPIRED_HEADER_ADMITTED`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Mutants.M1.m1_mutated_violates_spec`
