/-
  BugInjection.Historical.H1.Disproof — Machine-checked disproof that reverted pre-v0.38.27
  `WeightedMedian` (`<=`) violates Tier-1 `BftMedianStrictMajoritySafe`.
-/
import CometBftCodeCert.BugInjection.Historical.H1.Witness
import CometBftCodeCert.BugInjection.Historical.H1.NonVacuity

namespace CometBftCodeCert.BugInjection.Historical.H1

open CometBftCodeCert.Spec

theorem h1_reverted_violates_spec :
    weightedMedianReverted witnessEntries witnessTotalPower = 10 ∧
    ¬ BftMedianStrictMajoritySafe witnessTotalPower witnessByzWeight witnessHonestMinTime
        (weightedMedianReverted witnessEntries witnessTotalPower) := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  have hle : witnessHonestMinTime ≤ 10 := hsafe (by decide)
  exact (by decide : ¬ (1000 ≤ 10)) hle

end CometBftCodeCert.BugInjection.Historical.H1
