/-
  BugInjection.Historical.H4.NonVacuity — Clean v0.38.27 rejects mismatched part/proof
  index and admits aligned final part.
-/
import CometBftCodeCert.BugInjection.Historical.H4.Witness
import CometBftCodeCert.Proofs.PartSetProofs

namespace CometBftCodeCert.BugInjection.Historical.H4

open CometBftCodeCert.Spec

theorem h4_clean_rejects_witness :
    partSetAddAdmitFixed witnessPartMismatch = false := rfl

theorem h4_clean_admits_positive :
    partSetAddAdmitFixed positivePartAligned = true := rfl

end CometBftCodeCert.BugInjection.Historical.H4
