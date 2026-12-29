/-
  neg_01_h1_weighted_median_byz_tie.lean — Negative control: clean WeightedMedian
  MUST NOT pick stale Byzantine timestamp 10 at T = 3k+1 / S = 2k+1 boundary.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Historical.H1

theorem neg_01_false_byz_median :
    weightedMedianFixed witnessEntries witnessTotalPower = 10 := by
  decide
