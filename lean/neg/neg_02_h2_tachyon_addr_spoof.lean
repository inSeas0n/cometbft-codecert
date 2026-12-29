/-
  neg_02_h2_tachyon_addr_spoof.lean — Negative control: clean VerifyCommit
  MUST NOT accept a CommitSig with spoofed ValidatorAddress.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Historical.H2

theorem neg_02_false_commit_spoof :
    verifyCommitFixed witnessVals witnessSigsSpoofed = true := by
  decide
