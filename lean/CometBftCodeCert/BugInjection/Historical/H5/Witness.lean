/-
  BugInjection.Historical.H5.Witness — GHSA-qr8r-m495-7hc4 (ASA-2024-001, HIGH).
  Pre-v0.38.3 `types/params.go:ConsensusParams.ValidateUpdate` omitted Rule 2
  (`updated < 0`) and Rule 9 (forbidding modification of `VoteExtensionsEnableHeight`
  once already enabled at `0 < cur ≤ h`), causing ABCI2 chain halts.
-/
import CometBftCodeCert.Spec.BftQuorumSpec

namespace CometBftCodeCert.BugInjection.Historical.H5

open CometBftCodeCert.Spec

/-- Reverted `ValidateUpdate` omitting Rule 2 (`< 0`) and Rule 9 (modify after enabled). -/
def voteExtValidateUpdateReverted
    (updAbciNil : Bool) (cur upd : SignedHeight) (chainH : Nat) : Bool :=
  if updAbciNil then
    true
  else
    match cur, upd with
    | .neg c, .neg u =>
        if decide (c = u) then true else false
    | .neg _, .nonneg updV =>
        if decide (updV = 0) then true else decide (chainH < updV)
    | .nonneg _, .neg _ => false
    | .nonneg curV, .nonneg updV =>
        if decide (curV = 0) && decide (updV = 0) then
          true
        else if decide (curV = updV) then
          true
        else if decide (0 < curV) && decide (updV = 0) then
          if decide (curV ≤ chainH) then false else true
        else if decide (updV ≤ chainH) then
          false
        else
          true

/-- Clause 1 witness (Rule 9): vote extensions already enabled at height 5 (`h = 10`),
    governance updates `VoteExtensionsEnableHeight` to `20`. -/
def witnessCurEnabled : SignedHeight := .nonneg 5
def witnessUpdModify : SignedHeight := .nonneg 20
def witnessChainH : Nat := 10

/-- Clause 2 witness (Rule 2): negative `VoteExtensionsEnableHeight = -1` matched by `cur = -1`. -/
def witnessNegHeight : SignedHeight := .neg 0

/-- Positive control: vote extensions disabled (`0`), enabling at future height `20 > 10`. -/
def positiveCurDisabled : SignedHeight := .nonneg 0

end CometBftCodeCert.BugInjection.Historical.H5
