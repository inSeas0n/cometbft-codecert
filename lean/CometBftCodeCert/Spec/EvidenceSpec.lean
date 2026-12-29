/-
  CometBftCodeCert.Spec.EvidenceSpec — Tier-2 Executable Models for CometBFT Evidence /
  Equivocation Verification (`evidence/verify.go`, `types/evidence.go`).
  Zero `deriving Repr`/`BEq`, zero `partial`, 100% Pure-Init Lean 4.37.0.
-/
import CometBftCodeCert.Spec.SecuritySpec

namespace CometBftCodeCert.Spec

structure DupVoteInput where
  validatorInSet : Bool
  heightA : Nat
  heightB : Nat
  roundA : Nat
  roundB : Nat
  typeA : Nat
  typeB : Nat
  addrA : Nat
  addrB : Nat
  blockIdA : Nat
  blockIdB : Nat
  pubkeyMatchesAddr : Bool
  evValPower : Nat
  valPower : Nat
  evTotalPower : Nat
  valSetTotalPower : Nat
  sigAValid : Bool
  sigBValid : Bool

/-- Exact match to `evidence.VerifyDuplicateVote` (`evidence/verify.go:167-229`). -/
def verifyDuplicateVoteFixed (e : DupVoteInput) : Bool :=
  e.validatorInSet &&
  decide (e.heightA = e.heightB) &&
  decide (e.roundA = e.roundB) &&
  decide (e.typeA = e.typeB) &&
  decide (e.addrA = e.addrB) &&
  decide (e.blockIdA ≠ e.blockIdB) &&
  e.pubkeyMatchesAddr &&
  decide (e.evValPower = e.valPower) &&
  decide (e.evTotalPower = e.valSetTotalPower) &&
  e.sigAValid &&
  e.sigBValid

/-- Exact match to `DuplicateVoteEvidence.ValidateBasic` (`types/evidence.go:122-141`):
    non-nil valid votes with strictly increasing canonical `BlockID.Key()` ordering. -/
def dupVoteValidateBasicFixed
    (votesNonNil votesValid : Bool) (blockKeyA blockKeyB : Nat) : Bool :=
  votesNonNil && votesValid && decide (blockKeyA < blockKeyB)

/-- Exact match to `evidence.IsEvidenceExpired` (`evidence/verify.go:303-310`):
    expires iff BOTH `ageDuration > MaxAgeDuration` AND `ageNumBlocks > MaxAgeNumBlocks`. -/
def isEvidenceExpiredFixed
    (heightNow timeNow heightEv timeEv maxAgeBlocks maxAgeDur : Nat) : Bool :=
  decide (heightEv ≤ heightNow) &&
  decide (timeEv ≤ timeNow) &&
  decide (maxAgeDur < timeNow - timeEv) &&
  decide (maxAgeBlocks < heightNow - heightEv)

/-- Evidence freshness acceptance (`!isEvidenceExpiredFixed`). -/
def evidenceFreshAdmitFixed
    (heightNow timeNow heightEv timeEv maxAgeBlocks maxAgeDur : Nat) : Bool :=
  decide (heightEv ≤ heightNow) &&
  decide (timeEv ≤ timeNow) &&
  (!isEvidenceExpiredFixed heightNow timeNow heightEv timeEv maxAgeBlocks maxAgeDur)

end CometBftCodeCert.Spec
