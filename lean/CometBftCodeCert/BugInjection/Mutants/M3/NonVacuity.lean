/-
  BugInjection.Mutants.M3.NonVacuity — Clean v0.38.27 rejects same-BlockID self-duplicate
  evidence and admits genuine distinct-BlockID equivocation.
-/
import CometBftCodeCert.BugInjection.Mutants.M3.Witness
import CometBftCodeCert.Proofs.EvidenceProofs

namespace CometBftCodeCert.BugInjection.Mutants.M3

open CometBftCodeCert.Spec

theorem m3_clean_rejects_same_block_witness :
    verifyDuplicateVoteFixed witnessSelfDuplicate = false := rfl

theorem m3_clean_admits_positive :
    verifyDuplicateVoteFixed positiveEquivocation = true := rfl

end CometBftCodeCert.BugInjection.Mutants.M3
