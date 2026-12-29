/-
  neg_06_m1_light_expired_header.lean — Negative control: clean VerifyNonAdjacent
  MUST NOT accept an untrusted header anchored on an expired trusted header.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Mutants.M1

theorem neg_06_false_light_expired :
    lightVerifyNonAdjacentFixed witnessExpiredLight = true := by
  decide
