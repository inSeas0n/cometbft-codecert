/-
  neg_08_m3_evidence_same_block_slash.lean — Negative control: clean VerifyDuplicateVote
  MUST NOT accept two copies of the same BlockID vote as slashable equivocation.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Mutants.M3

theorem neg_08_false_evidence_same_block :
    verifyDuplicateVoteFixed witnessSelfDuplicate = true := by
  decide
