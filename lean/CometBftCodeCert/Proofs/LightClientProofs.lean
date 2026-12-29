/-
  CometBftCodeCert.Proofs.LightClientProofs — Machine-checked Pure-Init proofs for
  M1/L1 CometBFT Light Client Verification (`light/verifier.go`).
  Strictly definition-free (theorems only, 100% Palomar Kernel #6 compliant).
-/
import Vendor.ConstellationCoreSingle
import CometBftCodeCert.Spec.LightClientSpec

namespace CometBftCodeCert.Proofs

open CometBftCodeCert.Spec
open ConstellationCore.UniversalSixPillarBridge

private theorem of_not_eq_true_lc : ∀ {b : Bool}, (!b) = true → b = false
  | false, _ => rfl
  | true, h => Bool.noConfusion h

private theorem mul_lt_mul_of_pos_right_pure {a b d : Nat} (hlt : a < b) (hd : 0 < d) :
    a * d < b * d := by
  have h1 : a * d + 1 ≤ a * d + d := Nat.add_le_add_left hd (a * d)
  have h2 : a * d + d = (a + 1) * d := by rw [Nat.add_mul, Nat.one_mul]
  have h3 : (a + 1) * d ≤ b * d := Nat.mul_le_mul_right d hlt
  exact Nat.le_trans h1 (by rw [h2]; exact h3)

private theorem mul_lt_mul_of_pos_left_pure {a b k : Nat} (hlt : a < b) (hk : 0 < k) :
    k * a < k * b := by
  rw [Nat.mul_comm k a, Nat.mul_comm k b]
  exact mul_lt_mul_of_pos_right_pure hlt hk

private theorem lt_of_mul_lt_mul_left_pure {k a b : Nat} (h : k * a < k * b) : a < b :=
  match Nat.decLt a b with
  | isTrue hlt => hlt
  | isFalse hnot =>
      False.elim (Nat.not_lt_of_ge (Nat.mul_le_mul_left k (Nat.le_of_not_lt hnot)) h)

private theorem lt_of_mul_lt_mul_right_pure {k a b : Nat} (h : a * k < b * k) : a < b :=
  match Nat.decLt a b with
  | isTrue hlt => hlt
  | isFalse hnot =>
      False.elim (Nat.not_lt_of_ge (Nat.mul_le_mul_right k (Nat.le_of_not_lt hnot)) h)

private theorem div_lt_implies_mul_lt_lc (a d b : Nat) (hd : 0 < d) (h : a / d < b) :
    a < b * d := by
  have h1 : a / d + 1 ≤ b := h
  have h2 : (a / d + 1) * d ≤ b * d := Nat.mul_le_mul_right d h1
  have h3 : d * (a / d) + d ≤ b * d := by
    rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm (a / d) d] at h2
    exact h2
  have hmod : a % d < d := Nat.mod_lt a hd
  have h4 : d * (a / d) + a % d < d * (a / d) + d := Nat.add_lt_add_left hmod (d * (a / d))
  have h5 : a = d * (a / d) + a % d := (Nat.div_add_mod a d).symm
  rw [h5]
  exact Nat.lt_of_lt_of_le h4 h3

/-- M1: Non-expired header implies `now < trustedTime + trustingPeriod`. -/
theorem m1_headerNotExpired_implies_within_period
    (trustedTime trustingPeriod now : Nat)
    (h : headerExpiredFixed trustedTime trustingPeriod now = false) :
    now < trustedTime + trustingPeriod := by
  unfold headerExpiredFixed at h
  exact Nat.lt_of_not_le (of_decide_eq_false h)

/-- M1: Expired header (`trustedTime + trustingPeriod ≤ now`) is always rejected by
    both `lightVerifyAdjacentFixed` and `lightVerifyNonAdjacentFixed`. -/
theorem m1_expired_header_rejected_adjacent (inp : LightVerifyInput)
    (hexp : inp.trustedTime + inp.trustingPeriod ≤ inp.now) :
    lightVerifyAdjacentFixed inp = false := by
  unfold lightVerifyAdjacentFixed headerExpiredFixed
  have hdec : decide (inp.trustedTime + inp.trustingPeriod ≤ inp.now) = true := decide_eq_true hexp
  rw [hdec]
  simp

theorem m1_expired_header_rejected_nonAdjacent (inp : LightVerifyInput)
    (hexp : inp.trustedTime + inp.trustingPeriod ≤ inp.now) :
    lightVerifyNonAdjacentFixed inp = false := by
  unfold lightVerifyNonAdjacentFixed headerExpiredFixed
  have hdec : decide (inp.trustedTime + inp.trustingPeriod ≤ inp.now) = true := decide_eq_true hexp
  rw [hdec]
  simp

/-- L1: `validateTrustLevelFixed` guarantees `trustLevel ∈ [1/3, 1]` with positive denominator. -/
theorem l1_validateTrustLevel_sound (num den : Nat)
    (h : validateTrustLevelFixed num den = true) :
    0 < den ∧ den ≤ 3 * num ∧ num ≤ den := by
  unfold validateTrustLevelFixed at h
  have h1 := Bool.and_eq_true_iff.1 h
  have h2 := Bool.and_eq_true_iff.1 h1.1
  have hden : 0 < den := of_decide_eq_true h2.1
  have hlo : den ≤ num * 3 := of_decide_eq_true h2.2
  rw [Nat.mul_comm] at hlo
  exact ⟨hden, hlo, of_decide_eq_true h1.2⟩

/-- L1/M1 Main Soundness Theorem: `lightVerifyNonAdjacentFixed` enforces the full
    Tier-1 `LightClientVerifySafe` security specification. -/
theorem l1_lightVerifyNonAdjacentFixed_sound (inp : LightVerifyInput)
    (h : lightVerifyNonAdjacentFixed inp = true) :
    LightClientVerifySafe
      inp.trustedHeight inp.untrustedHeight inp.trustedTime inp.trustingPeriod
      inp.now inp.maxClockDrift inp.untrustedTime
      inp.trustNum inp.trustDen inp.trustedTotalPower inp.trustedOverlapPower
      inp.untrustedTotalPower inp.untrustedCommitPower := by
  unfold lightVerifyNonAdjacentFixed at h
  have h1 := Bool.and_eq_true_iff.1 h
  have h2 := Bool.and_eq_true_iff.1 h1.1
  have h3 := Bool.and_eq_true_iff.1 h2.1
  have h4 := Bool.and_eq_true_iff.1 h3.1
  have h5 := Bool.and_eq_true_iff.1 h4.1
  have hnotExp : headerExpiredFixed inp.trustedTime inp.trustingPeriod inp.now = false :=
    of_not_eq_true_lc h5.2
  have hwithin : inp.now < inp.trustedTime + inp.trustingPeriod :=
    m1_headerNotExpired_implies_within_period inp.trustedTime inp.trustingPeriod inp.now hnotExp
  have htl := l1_validateTrustLevel_sound inp.trustNum inp.trustDen h4.2
  unfold verifyNewHeaderAndValsFixed at h3
  have hv1 := Bool.and_eq_true_iff.1 h3.2
  have hv2 := Bool.and_eq_true_iff.1 hv1.1
  have hv3 := Bool.and_eq_true_iff.1 hv2.1
  have hHlt : inp.trustedHeight < inp.untrustedHeight := of_decide_eq_true hv3.1
  have hTlt : inp.trustedTime < inp.untrustedTime := of_decide_eq_true hv3.2
  have hDrift : inp.untrustedTime < inp.now + inp.maxClockDrift := of_decide_eq_true hv2.2
  have hOverlap : inp.trustedTotalPower * inp.trustNum < inp.trustedOverlapPower * inp.trustDen :=
    div_lt_implies_mul_lt_lc (inp.trustedTotalPower * inp.trustNum) inp.trustDen
      inp.trustedOverlapPower htl.1 (of_decide_eq_true h2.2)
  have hCommitRaw : inp.untrustedTotalPower * 2 < inp.untrustedCommitPower * 3 :=
    div_lt_implies_mul_lt_lc (inp.untrustedTotalPower * 2) 3
      inp.untrustedCommitPower (by decide) (of_decide_eq_true h1.2)
  rw [Nat.mul_comm inp.untrustedTotalPower 2, Nat.mul_comm inp.untrustedCommitPower 3] at hCommitRaw
  exact ⟨hwithin, hHlt, hTlt, hDrift, htl.1, htl.2.1, htl.2.2, hOverlap, hCommitRaw⟩

/-- L1 Adjacent verification soundness: enforces non-expiry, exact height `+1`,
    monotonic time, drift bound, next-validator-hash equality, and `> 2/3` commit power. -/
theorem l1_lightVerifyAdjacentFixed_sound (inp : LightVerifyInput)
    (h : lightVerifyAdjacentFixed inp = true) :
    inp.now < inp.trustedTime + inp.trustingPeriod ∧
    inp.untrustedHeight = inp.trustedHeight + 1 ∧
    inp.trustedTime < inp.untrustedTime ∧
    inp.untrustedTime < inp.now + inp.maxClockDrift ∧
    inp.valHashMatchesSupplied = true ∧
    inp.nextValHashMatches = true ∧
    2 * inp.untrustedTotalPower < 3 * inp.untrustedCommitPower := by
  unfold lightVerifyAdjacentFixed at h
  have h1 := Bool.and_eq_true_iff.1 h
  have h2 := Bool.and_eq_true_iff.1 h1.1
  have h3 := Bool.and_eq_true_iff.1 h2.1
  have h4 := Bool.and_eq_true_iff.1 h3.1
  have hnotExp : headerExpiredFixed inp.trustedTime inp.trustingPeriod inp.now = false :=
    of_not_eq_true_lc h4.2
  have hwithin := m1_headerNotExpired_implies_within_period inp.trustedTime inp.trustingPeriod inp.now hnotExp
  unfold verifyNewHeaderAndValsFixed at h3
  have hv1 := Bool.and_eq_true_iff.1 h3.2
  have hv2 := Bool.and_eq_true_iff.1 hv1.1
  have hv3 := Bool.and_eq_true_iff.1 hv2.1
  have hCommitRaw : inp.untrustedTotalPower * 2 < inp.untrustedCommitPower * 3 :=
    div_lt_implies_mul_lt_lc (inp.untrustedTotalPower * 2) 3
      inp.untrustedCommitPower (by decide) (of_decide_eq_true h1.2)
  rw [Nat.mul_comm inp.untrustedTotalPower 2, Nat.mul_comm inp.untrustedCommitPower 3] at hCommitRaw
  exact ⟨hwithin, of_decide_eq_true h4.1, of_decide_eq_true hv3.2,
         of_decide_eq_true hv2.2, hv1.2, h2.2, hCommitRaw⟩

/-- L1 Skipping Honesty Witness Theorem (`[propext]` only; `0` `Classical.choice`, `0` `Quot.sound`):
    Under `< 1/3` Byzantine power (`3 * byz < T`) and valid trust level `num/den ≥ 1/3`,
    any skipping overlap `T * num < overlap * den` strictly exceeds `byz`, proving
    at least one honest trusted validator signed the skipped header. -/
theorem l1_skipping_overlap_contains_honest
    (total byz overlap num den : Nat)
    (hden : 0 < den)
    (hbyz : 3 * byz < total)
    (htl : den ≤ 3 * num)
    (hoverlap : total * num < overlap * den) :
    byz < overlap := by
  have h1 : (3 * byz) * den < total * den := mul_lt_mul_of_pos_right_pure hbyz hden
  have h2 : total * den ≤ total * (3 * num) := Nat.mul_le_mul_left total htl
  have h3 : total * (3 * num) = 3 * (total * num) := by
    rw [Nat.mul_left_comm]
  have h4 : 3 * (total * num) < 3 * (overlap * den) :=
    mul_lt_mul_of_pos_left_pure hoverlap (by decide : 0 < 3)
  have h5 : (3 * byz) * den < 3 * (overlap * den) :=
    Nat.lt_trans (Nat.lt_of_lt_of_le h1 h2) (by rw [h3]; exact h4)
  have h6 : 3 * (byz * den) < 3 * (overlap * den) := by
    rw [← Nat.mul_assoc]
    exact h5
  have h7 : byz * den < overlap * den := lt_of_mul_lt_mul_left_pure h6
  exact lt_of_mul_lt_mul_right_pure h7

/-- L1 Canon Bridge (`ConstellationCore v4.0.0` Pillar 47 `UniversalSixPillarBridge`):
    under `< 1/3` Byzantine power (`3 * f < n`) and default `> 1/3` skipping trust (`n < 3 * w`),
    no Byzantine coalition of power `byz ≤ f` can forge a skipped header. -/
theorem l1_skipping_unforgeable_via_canon
    (n f byz w : Nat)
    (hSafe : 3 * f < n) (hByz : byz ≤ f) (hTrust : n < 3 * w) :
    byz < w :=
  bft_light_client_skipping_unforgeable n f byz w hSafe hByz hTrust

/-- M1 Canon Bridge (`ConstellationCore v4.0.0` Pillar 47 `UniversalSixPillarBridge`):
    valid trusting period implies `headerExpiredFixed` is strictly `false`. -/
theorem m1_trustPeriodValid_implies_not_expired_via_canon
    (trustedTime now trustingPeriod : Nat)
    (hvalid : trustPeriodValid trustedTime now trustingPeriod = true) :
    headerExpiredFixed trustedTime trustingPeriod now = false := by
  have hlt : now < trustedTime + trustingPeriod :=
    (bft_trust_period_non_expiry_sound trustedTime now trustingPeriod hvalid).2
  unfold headerExpiredFixed
  exact decide_eq_false (Nat.not_le_of_gt hlt)

end CometBftCodeCert.Proofs
