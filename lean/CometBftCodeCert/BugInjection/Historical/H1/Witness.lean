/-
  BugInjection.Historical.H1.Witness — GHSA-xhmq-g59g-c4cv (2026-12-05, patched v0.38.27).
  Pre-v0.38.27 `types/time/time.go:WeightedMedian` used non-strict `median <= wt.Weight`,
  letting a sub-1/3 Byzantine validator of power `k` at `T = 3k + 1` (minimum quorum
  `S = 2k + 1`) force selection of an arbitrarily old timestamp `t_byz < t_honest`.
-/
import CometBftCodeCert.Spec.BftQuorumSpec

namespace CometBftCodeCert.BugInjection.Historical.H1

open CometBftCodeCert.Spec

/-- Reverted pre-v0.38.27 `WeightedMedian` loop using non-strict `≤`. -/
def weightedMedianLoopReverted (median : Nat) : List WeightedTimeEntry → Nat
  | [] => 0
  | x :: xs =>
      if decide (median ≤ x.weight) then x.time
      else weightedMedianLoopReverted (median - x.weight) xs

def weightedMedianReverted (entries : List WeightedTimeEntry) (totalPower : Nat) : Nat :=
  weightedMedianLoopReverted (totalPower / 2) (sortWeightedTimes entries)

/-- Boundary witness at `k = 10` (`T = 31`, minimum commit quorum `S = 21`, `S/2 = 10`):
    Byzantine validator holds power `10 < 31/3` with stale timestamp `10`, while honest
    validators hold power `11` with current timestamp `1000`. -/
def witnessEntries : List WeightedTimeEntry := [⟨10, 10⟩, ⟨1000, 11⟩]
def witnessTotalPower : Nat := 21
def witnessByzWeight : Nat := 10
def witnessHonestMinTime : Nat := 1000

end CometBftCodeCert.BugInjection.Historical.H1
