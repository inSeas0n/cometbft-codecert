/-
  BugInjection.Historical.H5.Disproof — Machine-checked disproof that reverted pre-v0.38.3
  `ValidateUpdate` violates Tier-1 `VoteExtHeightUpdateSafe` on both Rule 9 and Rule 2.
-/
import CometBftCodeCert.BugInjection.Historical.H5.Witness
import CometBftCodeCert.BugInjection.Historical.H5.NonVacuity

namespace CometBftCodeCert.BugInjection.Historical.H5

open CometBftCodeCert.Spec

theorem h5_reverted_violates_spec :
    voteExtValidateUpdateReverted false witnessCurEnabled witnessUpdModify witnessChainH = true ∧
    ¬ VoteExtHeightUpdateSafe
        (signedHeightIsNeg witnessUpdModify)
        (signedHeightNonnegVal witnessCurEnabled)
        (signedHeightNonnegVal witnessUpdModify)
        witnessChainH := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  have heq : (20 : Nat) = 5 := hsafe.2.1 (by decide) (by decide)
  exact (by decide : (20 : Nat) ≠ 5) heq

theorem h5_reverted_violates_negative_clause :
    voteExtValidateUpdateReverted false witnessNegHeight witnessNegHeight witnessChainH = true ∧
    ¬ VoteExtHeightUpdateSafe
        (signedHeightIsNeg witnessNegHeight)
        (signedHeightNonnegVal witnessNegHeight)
        (signedHeightNonnegVal witnessNegHeight)
        witnessChainH := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  have hfalse : true = false := hsafe.1
  cases hfalse

end CometBftCodeCert.BugInjection.Historical.H5
