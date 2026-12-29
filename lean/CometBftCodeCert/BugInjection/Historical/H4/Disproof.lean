/-
  BugInjection.Historical.H4.Disproof — Machine-checked disproof that reverted pre-v0.38.17
  `Part.ValidateBasic` accepts mismatched part/proof index and violates `PartSetIndexAndSizeSafe`.
-/
import CometBftCodeCert.BugInjection.Historical.H4.Witness
import CometBftCodeCert.BugInjection.Historical.H4.NonVacuity

namespace CometBftCodeCert.BugInjection.Historical.H4

open CometBftCodeCert.Spec

theorem h4_reverted_violates_spec :
    partSetAddAdmitReverted witnessPartMismatch = true ∧
    ¬ PartSetIndexAndSizeSafe witnessPartMismatch.partIndex witnessPartMismatch.proofIndex
        witnessPartMismatch.psTotal witnessPartMismatch.bytesLen := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  exact (by decide : (1 : Nat) ≠ 0) hsafe.1

end CometBftCodeCert.BugInjection.Historical.H4
