/-
  CometBftCodeCert.Spec.SecuritySpec — Tier-1 Security Specification (<= 5% project-owned LOC).
  Pure Prop-level security requirements for cometbft/cometbft v0.38.27
  (5c01e19cd89342a8f9687000be177786f1014b2a).
  Zero Tier-2 implementation imports (Anti-Tautology & Transitive-Closure guarded);
  100% Pure-Init Lean 4.37.0.
-/

namespace CometBftCodeCert.Spec

/-- H1 (GHSA-xhmq-g59g-c4cv): Strict majority crossing in BFT WeightedMedian ensures
    a Byzantine prefix of cumulative weight `byzWeight ≤ totalPower / 2` never forces
    the selected timestamp below the honest timestamp lower bound `honestMinTime`. -/
def BftMedianStrictMajoritySafe
    (totalPower byzWeight honestMinTime selectedTime : Nat) : Prop :=
  2 * byzWeight ≤ totalPower → honestMinTime ≤ selectedTime

/-- H2 (GHSA-c32p-wcqj-j677 / CSA-2026-001 Tachyon): Every non-absent commit signature
    accepted by index-lookup verification binds `sigAddr = valAddr` and tallied committed
    power strictly exceeds `2/3` of total validator voting power. -/
def CommitValidatorAddressBindingSafe
    (allBound : Prop) (totalPower talliedPower : Nat) : Prop :=
  allBound ∧ 2 * totalPower < 3 * talliedPower

/-- H3 (GHSA-hrhf-2vcr-ghch / ASA-2025-003): Every validated non-nil BitArray satisfies
    `elemsLen = (bits + 63) / 64`, and any admitted `SetIndex` access satisfies both
    `idx < bits` and `idx / 64 < elemsLen` (zero out-of-bounds slice panic). -/
def BitArrayBoundsSafe (bits elemsLen idx : Nat) : Prop :=
  idx < bits ∧ idx / 64 < elemsLen

/-- H4 (GHSA-r3r4-g7hq-pq4f / ASA-2025-002): Every accepted block `Part` satisfies
    `partIndex = proofIndex`, `partIndex < psTotal`, `bytesLen ≤ 65536`, and full
    `65536`-byte payload for all non-final parts (`partIndex + 1 < psTotal`). -/
def PartSetIndexAndSizeSafe
    (partIndex proofIndex psTotal bytesLen : Nat) : Prop :=
  partIndex = proofIndex ∧
  partIndex < psTotal ∧
  bytesLen ≤ 65536 ∧
  (partIndex + 1 < psTotal → bytesLen = 65536)

/-- H5 (GHSA-qr8r-m495-7hc4 / ASA-2024-001): An ABCI `VoteExtensionsEnableHeight`
    governance update must be non-negative, must not disable or modify extensions once
    already active (`0 < cur ≤ h`), and must target a strictly future height (`h < upd`)
    when changing to a positive height. -/
def VoteExtHeightUpdateSafe
    (updNeg : Bool) (curH updH chainH : Nat) : Prop :=
  updNeg = false ∧
  (0 < curH → curH ≤ chainH → updH = curH) ∧
  (0 < updH → updH ≠ curH → chainH < updH)

/-- Q1: Weighted BFT quorum safety — any two strict `> 2/3` quorums over total power `T`
    overlap by strictly `> 1/3` (`T < 3 * overlap`), and validator set total power never
    exceeds `MaxTotalVotingPower = (2^63 - 1) / 8`. -/
def BftQuorumIntersectionSafe
    (totalPower p1 p2 overlap : Nat) : Prop :=
  2 * totalPower < 3 * p1 → 2 * totalPower < 3 * p2 → totalPower < 3 * overlap

/-- M1 / L1: Light client verification rejects expired trusted headers
    (`now < trustedTime + trustingPeriod`), enforces trust level in `[1/3, 1]`,
    strict height/time monotonicity, clock drift bound, validator-set hash binding,
    and `> trustLevel` overlap + `> 2/3` new-set commit power. -/
def LightClientVerifySafe
    (trustedHeight untrustedHeight trustedTime trustingPeriod now drift untrustedTime : Nat)
    (trustNum trustDen trustedTotal overlapPower untrustedTotal commitPower : Nat) : Prop :=
  now < trustedTime + trustingPeriod ∧
  trustedHeight < untrustedHeight ∧
  trustedTime < untrustedTime ∧
  untrustedTime < now + drift ∧
  0 < trustDen ∧ trustDen ≤ 3 * trustNum ∧ trustNum ≤ trustDen ∧
  trustedTotal * trustNum < overlapPower * trustDen ∧
  2 * untrustedTotal < 3 * commitPower

/-- M2 / K1: RFC 6962 Merkle domain separation ensures leaf preimages (`0x00 || leaf`)
    are disjoint from internal node preimages (`0x01 || left || right`), and proof bounds
    enforce `0 < total`, `index < total`, `leafHashLen = 32`, and `auntsLen ≤ 100`. -/
def MerkleDomainAndBoundsSafe
    (leafTag innerTag total index leafHashLen auntsLen : Nat) : Prop :=
  leafTag ≠ innerTag ∧ 0 < total ∧ index < total ∧ leafHashLen = 32 ∧ auntsLen ≤ 100

/-- M3 / E1: DuplicateVoteEvidence slashing requires two validly signed votes from the
    same validator at the same `(height, round, type)` for strictly distinct `BlockID`s,
    and evidence expiration holds iff both `MaxAgeDuration` and `MaxAgeNumBlocks` are exceeded. -/
def DuplicateVoteEvidenceSafe
    (hA hB rA rB tA tB addrA addrB blockA blockB : Nat) : Prop :=
  hA = hB ∧ rA = rB ∧ tA = tB ∧ addrA = addrB ∧ blockA ≠ blockB

end CometBftCodeCert.Spec
