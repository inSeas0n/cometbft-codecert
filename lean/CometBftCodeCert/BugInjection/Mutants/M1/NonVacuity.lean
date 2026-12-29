/-
  BugInjection.Mutants.M1.NonVacuity — Clean v0.38.27 rejects expired trusted header
  and admits fresh trusted header within trustingPeriod.
-/
import CometBftCodeCert.BugInjection.Mutants.M1.Witness
import CometBftCodeCert.Proofs.LightClientProofs

namespace CometBftCodeCert.BugInjection.Mutants.M1

open CometBftCodeCert.Spec

theorem m1_clean_rejects_expired_witness :
    lightVerifyNonAdjacentFixed witnessExpiredLight = false := rfl

theorem m1_clean_admits_positive :
    lightVerifyNonAdjacentFixed positiveFreshLight = true := rfl

end CometBftCodeCert.BugInjection.Mutants.M1
