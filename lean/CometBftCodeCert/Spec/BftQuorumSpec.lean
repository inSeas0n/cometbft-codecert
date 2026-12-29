/-
  CometBftCodeCert.Spec.BftQuorumSpec — Tier-2 Executable Models for CometBFT BFT Quorum
  (Buchman, Kwon, & Milosevic, arXiv:1807.04938), Voting Power, BFT WeightedMedian
  (GHSA-xhmq-g59g-c4cv), Commit Address Binding (GHSA-c32p-wcqj-j677 / CSA-2026-001
  Tachyon), and VoteExtensionsEnableHeight (GHSA-qr8r-m495-7hc4 / ASA-2024-001).
  Zero `deriving Repr`/`BEq`, zero `partial`, 100% Pure-Init Lean 4.37.0.
-/
import CometBftCodeCert.Spec.SecuritySpec

namespace CometBftCodeCert.Spec

/-- Exact `types.MaxTotalVotingPower = math.MaxInt64 / 8` from `types/validator_set.go:27`. -/
def maxTotalVotingPower : Nat := 1152921504606846975

/-- Exact `types.MaxVotesCount = 10000` from `types/vote_set.go:19`. -/
def maxVotesCount : Nat := 10000

-- =========================================================================
-- H1: BFT WeightedMedian (`types/time/time.go`, GHSA-xhmq-g59g-c4cv)
-- =========================================================================

structure WeightedTimeEntry where
  time : Nat
  weight : Nat

/-- Total insertion into ascending-time sorted list (matches Go `sort.Slice` on distinct times). -/
def insertWeightedTime (x : WeightedTimeEntry) : List WeightedTimeEntry → List WeightedTimeEntry
  | [] => [x]
  | y :: ys =>
      if decide (x.time < y.time) then x :: y :: ys
      else y :: insertWeightedTime x ys

def sortWeightedTimes : List WeightedTimeEntry → List WeightedTimeEntry
  | [] => []
  | x :: xs => insertWeightedTime x (sortWeightedTimes xs)

def sumWeightedTimePower : List WeightedTimeEntry → Nat
  | [] => 0
  | x :: xs => x.weight + sumWeightedTimePower xs

/-- Core scan loop matching `types/time/time.go:49-57` (strict `median < wt.Weight`). -/
def weightedMedianLoopFixed (median : Nat) : List WeightedTimeEntry → Nat
  | [] => 0
  | x :: xs =>
      if decide (median < x.weight) then x.time
      else weightedMedianLoopFixed (median - x.weight) xs

/-- Clean v0.38.27 `WeightedMedian` (`types/time/time.go:37`). -/
def weightedMedianFixed (entries : List WeightedTimeEntry) (totalPower : Nat) : Nat :=
  weightedMedianLoopFixed (totalPower / 2) (sortWeightedTimes entries)

/-- Helper predicate for H1 golden vectors: does `WeightedMedian` select a timestamp `≥ minHonest`? -/
def weightedMedianRespectsHonestBound
    (entries : List WeightedTimeEntry) (totalPower minHonest : Nat) : Bool :=
  decide (minHonest ≤ weightedMedianFixed entries totalPower)

/-- Helper: every entry in a sorted list has `time ≥ lb`. -/
def allTimesGe (lb : Nat) : List WeightedTimeEntry → Prop
  | [] => True
  | x :: xs => lb ≤ x.time ∧ allTimesGe lb xs

-- =========================================================================
-- H2: Commit Address Binding (`types/validation.go`, CSA-2026-001 Tachyon)
-- =========================================================================

/-- Commit signature flag matching `types.BlockIDFlag` (`1 = Absent`, `2 = Commit`, `3 = Nil`). -/
inductive BlockIdFlag where
  | absent
  | commit
  | nilVote

structure ValSlot where
  addr : Nat
  power : Nat

structure CommitSigSlot where
  flag : BlockIdFlag
  addr : Nat
  sigValid : Bool

/-- Clean v0.38.27 index-lookup commit verification matching `types/validation.go`
    (`verifyCommitBatch` lines 250-253 and `verifyCommitSingle` lines 362-365). -/
def verifyCommitEntriesFixed : List ValSlot → List CommitSigSlot → Nat → Option Nat
  | [], [], tallied => some tallied
  | _ :: _, [], _ => none
  | [], _ :: _, _ => none
  | v :: vs, s :: ss, tallied =>
      match s.flag with
      | .absent => verifyCommitEntriesFixed vs ss tallied
      | .commit =>
          if decide (v.addr = s.addr) && s.sigValid then
            verifyCommitEntriesFixed vs ss (tallied + v.power)
          else
            none
      | .nilVote =>
          if decide (v.addr = s.addr) && s.sigValid then
            verifyCommitEntriesFixed vs ss tallied
          else
            none

def totalValPower : List ValSlot → Nat
  | [] => 0
  | v :: vs => v.power + totalValPower vs

def verifyCommitFixed (vals : List ValSlot) (sigs : List CommitSigSlot) : Bool :=
  let total := totalValPower vals
  let needed := total * 2 / 3
  match verifyCommitEntriesFixed vals sigs 0 with
  | none => false
  | some tallied => decide (needed < tallied)

/-- Spec-level address-binding predicate across paired validator & commit-signature lists. -/
def allNonAbsentBound : List ValSlot → List CommitSigSlot → Prop
  | [], [] => True
  | _ :: _, [] => False
  | [], _ :: _ => False
  | v :: vs, s :: ss =>
      (match s.flag with
       | .absent => True
       | .commit => v.addr = s.addr
       | .nilVote => v.addr = s.addr) ∧
      allNonAbsentBound vs ss

-- =========================================================================
-- H5: VoteExtensionsEnableHeight Update (`types/params.go:224`, ASA-2024-001)
-- =========================================================================

/-- Exact signed `int64` height model without `Int` decidability axioms. -/
inductive SignedHeight where
  | neg (magMinusOne : Nat)
  | nonneg (val : Nat)

def signedHeightIsNeg : SignedHeight → Bool
  | .neg _ => true
  | .nonneg _ => false

def signedHeightNonnegVal : SignedHeight → Nat
  | .neg _ => 0
  | .nonneg v => v

/-- Exact 10-rule truth table matching `ConsensusParams.ValidateUpdate` (`types/params.go:224-269`). -/
def voteExtValidateUpdateFixed
    (updAbciNil : Bool) (cur upd : SignedHeight) (chainH : Nat) : Bool :=
  if updAbciNil then
    true
  else
    match upd with
    | .neg _ => false
    | .nonneg updV =>
        match cur with
        | .neg _ =>
            if decide (updV = 0) then true
            else decide (chainH < updV)
        | .nonneg curV =>
            if decide (curV = 0) && decide (updV = 0) then
              true
            else if decide (curV = updV) then
              true
            else if decide (0 < curV) && decide (updV = 0) then
              if decide (curV ≤ chainH) then false else true
            else if decide (updV ≤ chainH) then
              false
            else if decide (curV = 0) then
              true
            else if decide (curV ≤ chainH) then
              false
            else
              true

-- =========================================================================
-- Q1: BFT Quorum Intersection, TotalVotingPowerSafe & VoteSet.AddVote
-- =========================================================================

def sumWeights : List Nat → Nat
  | [] => 0
  | w :: ws => w + sumWeights ws

def votedPower : List Nat → List Bool → Nat
  | [], _ => 0
  | w :: ws, bs =>
      match bs with
      | [] => 0
      | b :: bs' => (if b then w else 0) + votedPower ws bs'

def overlapPower : List Nat → List Bool → List Bool → Nat
  | [], _, _ => 0
  | w :: ws, bs1, bs2 =>
      match bs1 with
      | [] => 0
      | b1 :: bs1' =>
          match bs2 with
          | [] => 0
          | b2 :: bs2' => (if b1 && b2 then w else 0) + overlapPower ws bs1' bs2'

/-- Matches `ValidatorSet.TotalVotingPowerSafe` (`types/validator_set.go:316-336`). -/
def totalVotingPowerSafeAdmit (powers : List Nat) : Bool :=
  decide (sumWeights powers ≤ maxTotalVotingPower)

/-- Matches `VoteSet.addVote` (`types/vote_set.go:167-237`) and `HasTwoThirdsMajority`. -/
structure VoteSetCtx where
  height : Nat
  round : Nat
  msgType : Nat
  numVals : Nat
  totalPower : Nat

structure IncomingVote where
  isNil : Bool
  valIndexNeg : Bool
  valIndex : Nat
  valAddrMatches : Bool
  height : Nat
  round : Nat
  msgType : Nat
  sigValid : Bool
  extAllowed : Bool
  hasExt : Bool

def voteSetAddAdmit (ctx : VoteSetCtx) (v : IncomingVote) : Bool :=
  (!v.isNil) &&
  (!v.valIndexNeg) &&
  decide (v.valIndex < ctx.numVals) &&
  decide (v.height = ctx.height) &&
  decide (v.round = ctx.round) &&
  decide (v.msgType = ctx.msgType) &&
  v.valAddrMatches &&
  v.sigValid &&
  (if ctx.numVals = 0 then false else (!v.hasExt || v.extAllowed))

/-- Matches `VoteSet` quorum rule (`quorum = total*2/3 + 1`, `types/vote_set.go:303`). -/
def hasTwoThirdsMajority (totalPower blockVotesPower : Nat) : Bool :=
  decide (totalPower * 2 / 3 + 1 ≤ blockVotesPower)

end CometBftCodeCert.Spec
