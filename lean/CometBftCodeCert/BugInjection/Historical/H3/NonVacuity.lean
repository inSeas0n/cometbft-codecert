/-
  BugInjection.Historical.H3.NonVacuity — Clean v0.38.27 rejects malformed BitArray
  in both `ValidateBasic` and `SetIndex`, and admits properly sized 2-word array.
-/
import CometBftCodeCert.BugInjection.Historical.H3.Witness
import CometBftCodeCert.Proofs.PartSetProofs

namespace CometBftCodeCert.BugInjection.Historical.H3

open CometBftCodeCert.Spec

theorem h3_clean_rejects_validate_witness :
    bitArrayValidateBasicFixed false witnessBits witnessElemsLen = false := rfl

theorem h3_clean_rejects_setindex_witness :
    bitArraySetIndexSafeFixed witnessBits witnessElemsLen witnessIdx = false := rfl

theorem h3_clean_admits_positive :
    bitArrayValidateBasicFixed false witnessBits positiveElemsLen = true ∧
    bitArraySetIndexSafeFixed witnessBits positiveElemsLen witnessIdx = true := ⟨rfl, rfl⟩

end CometBftCodeCert.BugInjection.Historical.H3
