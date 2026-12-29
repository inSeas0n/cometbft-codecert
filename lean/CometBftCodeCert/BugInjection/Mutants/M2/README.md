# M2: MUTANT-MERKLE-DOMAIN-SEP (MUTANT-M2)

- **Title:** RFC 6962 Merkle Inner/Leaf Prefix Domain Separation Collapse (Second-Preimage Forgery)
- **Target File(s):** `crypto/merkle/hash.go`
- **Revert/Mutant Patch:** `patches/M2_merkle_domain_separation_collapse.diff`
- **Witness Token:** `WITNESS_M2_MERKLE_SECOND_PREIMAGE_FORGED`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Mutants.M2.m2_mutated_violates_spec`
