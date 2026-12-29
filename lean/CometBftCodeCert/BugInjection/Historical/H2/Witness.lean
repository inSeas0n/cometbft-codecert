/-
  BugInjection.Historical.H2.Witness — GHSA-c32p-wcqj-j677 (CSA-2026-001: Tachyon, CRITICAL).
  Pre-v0.38.21 `types/validation.go` (`verifyCommitBatch` & `verifyCommitSingle`) omitted
  `bytes.Equal(val.Address, commitSig.ValidatorAddress)` under index-lookup verification.
-/
import CometBftCodeCert.Spec.BftQuorumSpec

namespace CometBftCodeCert.BugInjection.Historical.H2

open CometBftCodeCert.Spec

/-- Reverted pre-v0.38.21 index-lookup verification omitting `v.addr = s.addr`. -/
def verifyCommitEntriesReverted : List ValSlot → List CommitSigSlot → Nat → Option Nat
  | [], [], tallied => some tallied
  | _ :: _, [], _ => none
  | [], _ :: _, _ => none
  | v :: vs, s :: ss, tallied =>
      match s.flag with
      | .absent => verifyCommitEntriesReverted vs ss tallied
      | .commit =>
          if s.sigValid then verifyCommitEntriesReverted vs ss (tallied + v.power)
          else none
      | .nilVote =>
          if s.sigValid then verifyCommitEntriesReverted vs ss tallied
          else none

def verifyCommitReverted (vals : List ValSlot) (sigs : List CommitSigSlot) : Bool :=
  let total := totalValPower vals
  let needed := total * 2 / 3
  match verifyCommitEntriesReverted vals sigs 0 with
  | none => false
  | some tallied => decide (needed < tallied)

/-- Batch-mode witness (4 validators): slot 0 has valid sig from val 101 but spoofed
    `ValidatorAddress = 999` (matching a high-power validator in `MedianTime`). -/
def witnessVals : List ValSlot := [⟨101, 10⟩, ⟨102, 10⟩, ⟨103, 10⟩, ⟨104, 10⟩]
def witnessSigsSpoofed : List CommitSigSlot :=
  [⟨.commit, 999, true⟩, ⟨.commit, 102, true⟩, ⟨.commit, 103, true⟩, ⟨.absent, 0, false⟩]
def positiveSigsBound : List CommitSigSlot :=
  [⟨.commit, 101, true⟩, ⟨.commit, 102, true⟩, ⟨.commit, 103, true⟩, ⟨.absent, 0, false⟩]

/-- Single-verify mode witness (1 validator, bypassing batch threshold `>= 2`). -/
def witnessSingleVal : List ValSlot := [⟨201, 10⟩]
def witnessSingleSigSpoofed : List CommitSigSlot := [⟨.commit, 999, true⟩]

end CometBftCodeCert.BugInjection.Historical.H2
