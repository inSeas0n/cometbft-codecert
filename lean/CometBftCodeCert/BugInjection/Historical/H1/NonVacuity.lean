/-
  BugInjection.Historical.H1.NonVacuity — Clean v0.38.27 rejects stale Byzantine median
  and selects honest timestamp `1000`.
-/
import CometBftCodeCert.BugInjection.Historical.H1.Witness
import CometBftCodeCert.Proofs.BftQuorumProofs

namespace CometBftCodeCert.BugInjection.Historical.H1

open CometBftCodeCert.Spec

theorem h1_clean_selects_honest_time :
    weightedMedianFixed witnessEntries witnessTotalPower = 1000 := rfl

theorem h1_clean_respects_honest_bound :
    weightedMedianRespectsHonestBound witnessEntries witnessTotalPower witnessHonestMinTime = true := rfl

end CometBftCodeCert.BugInjection.Historical.H1
