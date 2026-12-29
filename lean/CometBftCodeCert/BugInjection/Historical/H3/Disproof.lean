/-
  BugInjection.Historical.H3.Disproof — Machine-checked disproof that reverted pre-v0.38.19
  `BitArray` validation & `setIndex` violate Tier-1 `BitArrayBoundsSafe`.
-/
import CometBftCodeCert.BugInjection.Historical.H3.Witness
import CometBftCodeCert.BugInjection.Historical.H3.NonVacuity

namespace CometBftCodeCert.BugInjection.Historical.H3

open CometBftCodeCert.Spec

theorem h3_reverted_violates_spec :
    bitArrayValidateBasicReverted false witnessBits witnessElemsLen = true ∧
    bitArraySetIndexReverted witnessBits witnessElemsLen witnessIdx = true ∧
    ¬ BitArrayBoundsSafe witnessBits witnessElemsLen witnessIdx := by
  refine ⟨rfl, rfl, ?_⟩
  intro hsafe
  exact (by decide : ¬ (64 / 64 < 1)) hsafe.2

end CometBftCodeCert.BugInjection.Historical.H3
