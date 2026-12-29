/-
  CometBftCodeCert.Spec.LightClientSpec — Tier-2 Executable Models for CometBFT Light Client
  Verification (`light/verifier.go`: `ValidateTrustLevel`, `HeaderExpired`,
  `VerifyAdjacent`, `VerifyNonAdjacent`).
  Zero `deriving Repr`/`BEq`, zero `partial`, 100% Pure-Init Lean 4.37.0.
-/
import CometBftCodeCert.Spec.SecuritySpec

namespace CometBftCodeCert.Spec

/-- Matches `light.ValidateTrustLevel` (`light/verifier.go:196-203`):
    `trustLevel` must be within `[1/3, 1]` with `Denominator > 0`. -/
def validateTrustLevelFixed (num den : Nat) : Bool :=
  decide (0 < den) && decide (den ≤ num * 3) && decide (num ≤ den)

/-- Matches `light.HeaderExpired` (`light/verifier.go:206-210`):
    `expirationTime := h.Time.Add(trustingPeriod); return !expirationTime.After(now)`. -/
def headerExpiredFixed (trustedTime trustingPeriod now : Nat) : Bool :=
  decide (trustedTime + trustingPeriod ≤ now)

structure LightVerifyInput where
  trustedHeight : Nat
  untrustedHeight : Nat
  trustedTime : Nat
  trustingPeriod : Nat
  now : Nat
  maxClockDrift : Nat
  untrustedTime : Nat
  valHashMatchesSupplied : Bool
  nextValHashMatches : Bool
  trustNum : Nat
  trustDen : Nat
  trustedTotalPower : Nat
  trustedOverlapPower : Nat
  untrustedTotalPower : Nat
  untrustedCommitPower : Nat

/-- Matches `light.verifyNewHeaderAndVals` (`light/verifier.go:149-192`). -/
def verifyNewHeaderAndValsFixed (inp : LightVerifyInput) : Bool :=
  decide (inp.trustedHeight < inp.untrustedHeight) &&
  decide (inp.trustedTime < inp.untrustedTime) &&
  decide (inp.untrustedTime < inp.now + inp.maxClockDrift) &&
  inp.valHashMatchesSupplied

/-- Matches `light.VerifyAdjacent` (`light/verifier.go:92-127`). -/
def lightVerifyAdjacentFixed (inp : LightVerifyInput) : Bool :=
  decide (inp.untrustedHeight = inp.trustedHeight + 1) &&
  (!headerExpiredFixed inp.trustedTime inp.trustingPeriod inp.now) &&
  verifyNewHeaderAndValsFixed inp &&
  inp.nextValHashMatches &&
  decide (inp.untrustedTotalPower * 2 / 3 < inp.untrustedCommitPower)

/-- Matches `light.VerifyNonAdjacent` (`light/verifier.go:32-80`) + `ValidateTrustLevel`. -/
def lightVerifyNonAdjacentFixed (inp : LightVerifyInput) : Bool :=
  decide (inp.trustedHeight + 1 < inp.untrustedHeight) &&
  (!headerExpiredFixed inp.trustedTime inp.trustingPeriod inp.now) &&
  validateTrustLevelFixed inp.trustNum inp.trustDen &&
  verifyNewHeaderAndValsFixed inp &&
  decide (inp.trustedTotalPower * inp.trustNum / inp.trustDen < inp.trustedOverlapPower) &&
  decide (inp.untrustedTotalPower * 2 / 3 < inp.untrustedCommitPower)

end CometBftCodeCert.Spec
