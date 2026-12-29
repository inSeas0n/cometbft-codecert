/-
  BugInjection.Mutants.M3.Disproof — Machine-checked disproof that mutated
  `VerifyDuplicateVote` accepts identical-BlockID votes and violates `DuplicateVoteEvidenceSafe`.
-/
import CometBftCodeCert.BugInjection.Mutants.M3.Witness
import CometBftCodeCert.BugInjection.Mutants.M3.NonVacuity

namespace CometBftCodeCert.BugInjection.Mutants.M3

open CometBftCodeCert.Spec

theorem m3_mutated_violates_spec :
    verifyDuplicateVoteMutated witnessSelfDuplicate = true ∧
    ¬ DuplicateVoteEvidenceSafe
        witnessSelfDuplicate.heightA witnessSelfDuplicate.heightB
        witnessSelfDuplicate.roundA witnessSelfDuplicate.roundB
        witnessSelfDuplicate.typeA witnessSelfDuplicate.typeB
        witnessSelfDuplicate.addrA witnessSelfDuplicate.addrB
        witnessSelfDuplicate.blockIdA witnessSelfDuplicate.blockIdB := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  exact hsafe.2.2.2.2 rfl

end CometBftCodeCert.BugInjection.Mutants.M3
