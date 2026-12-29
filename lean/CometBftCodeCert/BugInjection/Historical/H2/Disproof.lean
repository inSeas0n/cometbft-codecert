/-
  BugInjection.Historical.H2.Disproof — Machine-checked disproof that reverted pre-v0.38.21
  `verifyCommitBatch` and `verifyCommitSingle` accept address-spoofed commits and violate
  Tier-1 `CommitValidatorAddressBindingSafe`.
-/
import CometBftCodeCert.BugInjection.Historical.H2.Witness
import CometBftCodeCert.BugInjection.Historical.H2.NonVacuity

namespace CometBftCodeCert.BugInjection.Historical.H2

open CometBftCodeCert.Spec

theorem h2_reverted_violates_spec :
    verifyCommitReverted witnessVals witnessSigsSpoofed = true ∧
    ¬ CommitValidatorAddressBindingSafe
        (allNonAbsentBound witnessVals witnessSigsSpoofed) (totalValPower witnessVals) 30 := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  have hhead : (101 : Nat) = 999 := hsafe.1.1
  exact (by decide : (101 : Nat) ≠ 999) hhead

theorem h2_reverted_violates_single_clause :
    verifyCommitReverted witnessSingleVal witnessSingleSigSpoofed = true ∧
    ¬ CommitValidatorAddressBindingSafe
        (allNonAbsentBound witnessSingleVal witnessSingleSigSpoofed)
        (totalValPower witnessSingleVal) 10 := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  have hhead : (201 : Nat) = 999 := hsafe.1.1
  exact (by decide : (201 : Nat) ≠ 999) hhead

end CometBftCodeCert.BugInjection.Historical.H2
