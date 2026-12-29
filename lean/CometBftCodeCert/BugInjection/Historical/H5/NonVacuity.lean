/-
  BugInjection.Historical.H5.NonVacuity — Clean v0.38.27 rejects both Rule 9 modification
  after activation and Rule 2 negative enable height, while admitting future activation.
-/
import CometBftCodeCert.BugInjection.Historical.H5.Witness
import CometBftCodeCert.Proofs.BftQuorumProofs

namespace CometBftCodeCert.BugInjection.Historical.H5

open CometBftCodeCert.Spec

theorem h5_clean_rejects_modify_witness :
    voteExtValidateUpdateFixed false witnessCurEnabled witnessUpdModify witnessChainH = false := rfl

theorem h5_clean_rejects_negative_witness :
    voteExtValidateUpdateFixed false witnessNegHeight witnessNegHeight witnessChainH = false := rfl

theorem h5_clean_admits_positive :
    voteExtValidateUpdateFixed false positiveCurDisabled witnessUpdModify witnessChainH = true := rfl

end CometBftCodeCert.BugInjection.Historical.H5
