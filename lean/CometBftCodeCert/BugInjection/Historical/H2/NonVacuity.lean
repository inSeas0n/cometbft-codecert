/-
  BugInjection.Historical.H2.NonVacuity — Clean v0.38.27 rejects address-spoofed commits
  in both batch and single verification paths while admitting properly bound commits.
-/
import CometBftCodeCert.BugInjection.Historical.H2.Witness
import CometBftCodeCert.Proofs.BftQuorumProofs

namespace CometBftCodeCert.BugInjection.Historical.H2

open CometBftCodeCert.Spec

theorem h2_clean_rejects_batch_spoof :
    verifyCommitFixed witnessVals witnessSigsSpoofed = false := rfl

theorem h2_clean_rejects_single_spoof :
    verifyCommitFixed witnessSingleVal witnessSingleSigSpoofed = false := rfl

theorem h2_clean_admits_positive :
    verifyCommitFixed witnessVals positiveSigsBound = true := rfl

end CometBftCodeCert.BugInjection.Historical.H2
