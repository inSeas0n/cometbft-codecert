/-
  neg_05_h5_vote_ext_modify_after_enabled.lean — Negative control: clean ValidateUpdate
  MUST NOT accept modifying VoteExtensionsEnableHeight once already enabled.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Historical.H5

theorem neg_05_false_vote_ext_modify :
    voteExtValidateUpdateFixed false witnessCurEnabled witnessUpdModify witnessChainH = true := by
  decide
