/-
  BugInjection.Mutants.M1.Witness — Targeted Light Client Mutant (`light/verifier.go`).
  Bypassing `HeaderExpired` (`return false`) allows a light client to accept an untrusted
  header anchored on a trusted header whose trusting/unbonding period has already expired,
  enabling long-range nothing-at-stake forgery.
-/
import CometBftCodeCert.Spec.LightClientSpec

namespace CometBftCodeCert.BugInjection.Mutants.M1

open CometBftCodeCert.Spec

def headerExpiredMutated (_trustedTime _trustingPeriod _now : Nat) : Bool :=
  false

def lightVerifyNonAdjacentMutated (inp : LightVerifyInput) : Bool :=
  decide (inp.trustedHeight + 1 < inp.untrustedHeight) &&
  (!headerExpiredMutated inp.trustedTime inp.trustingPeriod inp.now) &&
  validateTrustLevelFixed inp.trustNum inp.trustDen &&
  verifyNewHeaderAndValsFixed inp &&
  decide (inp.trustedTotalPower * inp.trustNum / inp.trustDen < inp.trustedOverlapPower) &&
  decide (inp.untrustedTotalPower * 2 / 3 < inp.untrustedCommitPower)

/-- Expired witness: trusted header at `t = 1000` with `trustingPeriod = 600` (expires at
    `1600`), evaluated at `now = 2000` (`2000 ≥ 1600`, expired!). All other checks pass. -/
def witnessExpiredLight : LightVerifyInput := {
  trustedHeight := 10
  untrustedHeight := 15
  trustedTime := 1000
  trustingPeriod := 600
  now := 2000
  maxClockDrift := 100
  untrustedTime := 1900
  valHashMatchesSupplied := true
  nextValHashMatches := false
  trustNum := 1
  trustDen := 3
  trustedTotalPower := 30
  trustedOverlapPower := 15
  untrustedTotalPower := 30
  untrustedCommitPower := 25
}

def positiveFreshLight : LightVerifyInput := {
  trustedHeight := 10
  untrustedHeight := 15
  trustedTime := 1000
  trustingPeriod := 600
  now := 1500
  maxClockDrift := 100
  untrustedTime := 1450
  valHashMatchesSupplied := true
  nextValHashMatches := false
  trustNum := 1
  trustDen := 3
  trustedTotalPower := 30
  trustedOverlapPower := 15
  untrustedTotalPower := 30
  untrustedCommitPower := 25
}

end CometBftCodeCert.BugInjection.Mutants.M1
