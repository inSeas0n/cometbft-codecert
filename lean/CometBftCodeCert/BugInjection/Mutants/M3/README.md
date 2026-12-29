# M3: MUTANT-EVIDENCE-SELF-DUP (MUTANT-M3)

- **Title:** DuplicateVoteEvidence Same-BlockID Self-Duplicate Slashing Bypass
- **Target File(s):** `evidence/verify.go`
- **Revert/Mutant Patch:** `patches/M3_evidence_duplicate_vote_same_block.diff`
- **Witness Token:** `WITNESS_M3_EVIDENCE_SAME_BLOCK_SLASH`
- **Disproof Theorem:** `CometBftCodeCert.BugInjection.Mutants.M3.m3_mutated_violates_spec`
