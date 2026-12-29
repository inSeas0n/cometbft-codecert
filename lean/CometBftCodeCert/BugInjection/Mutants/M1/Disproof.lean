/-
  BugInjection.Mutants.M1.Disproof — Machine-checked disproof that mutated `HeaderExpired`
  accepts an expired trusted header and violates Tier-1 `LightClientVerifySafe`.
-/
import CometBftCodeCert.BugInjection.Mutants.M1.Witness
import CometBftCodeCert.BugInjection.Mutants.M1.NonVacuity

namespace CometBftCodeCert.BugInjection.Mutants.M1

open CometBftCodeCert.Spec

theorem m1_mutated_violates_spec :
    lightVerifyNonAdjacentMutated witnessExpiredLight = true ∧
    ¬ LightClientVerifySafe
        witnessExpiredLight.trustedHeight witnessExpiredLight.untrustedHeight
        witnessExpiredLight.trustedTime witnessExpiredLight.trustingPeriod
        witnessExpiredLight.now witnessExpiredLight.maxClockDrift
        witnessExpiredLight.untrustedTime witnessExpiredLight.trustNum
        witnessExpiredLight.trustDen witnessExpiredLight.trustedTotalPower
        witnessExpiredLight.trustedOverlapPower witnessExpiredLight.untrustedTotalPower
        witnessExpiredLight.untrustedCommitPower := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  exact (by decide : ¬ (2000 < 1000 + 600)) hsafe.1

end CometBftCodeCert.BugInjection.Mutants.M1
