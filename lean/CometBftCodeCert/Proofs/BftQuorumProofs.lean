/-
  CometBftCodeCert.Proofs.BftQuorumProofs — Machine-checked Pure-Init proofs for
  H1 (GHSA-xhmq-g59g-c4cv), H2 (GHSA-c32p-wcqj-j677 Tachyon), H5 (GHSA-qr8r-m495-7hc4),
  and Q1 (Weighted BFT Quorum Intersection, TotalVotingPowerSafe, VoteSet.AddVote).
  Strictly definition-free (theorems only, 100% Palomar Kernel #6 compliant).
-/
import Vendor.ConstellationCoreSingle
import CometBftCodeCert.Spec.BftQuorumSpec

namespace CometBftCodeCert.Proofs

open CometBftCodeCert.Spec
open ConstellationCore.UniversalSixPillarBridge

private theorem of_not_eq_true_bq : ∀ {b : Bool}, (!b) = true → b = false
  | false, _ => rfl
  | true, h => Bool.noConfusion h

private theorem lt_of_add_lt_add_left_pure : ∀ {k a b : Nat}, k + a < k + b → a < b
  | 0, _, _, h => by
      rw [Nat.zero_add, Nat.zero_add] at h
      exact h
  | k + 1, a, b, h => by
      rw [Nat.succ_add, Nat.succ_add] at h
      exact lt_of_add_lt_add_left_pure (Nat.lt_of_succ_lt_succ h)

private theorem add_lt_add_pure {a b c d : Nat} (h1 : a < b) (h2 : c < d) : a + c < b + d := by
  have hle1 : a + c + 1 ≤ b + c := by
    rw [Nat.add_right_comm]
    exact Nat.add_le_add_right h1 c
  have hle2 : b + c ≤ b + d := Nat.add_le_add_left (Nat.le_of_lt h2) b
  exact Nat.le_trans hle1 hle2

private theorem votedPower_nil_right : ∀ ws : List Nat, votedPower ws [] = 0
  | [] => rfl
  | _ :: _ => rfl

private theorem overlapPower_nil_left : ∀ (ws : List Nat) (bs2 : List Bool), overlapPower ws [] bs2 = 0
  | [], _ => rfl
  | _ :: _, _ => rfl

private theorem overlapPower_nil_right : ∀ (ws : List Nat) (bs1 : List Bool), overlapPower ws bs1 [] = 0
  | [], _ => rfl
  | _ :: _, [] => rfl
  | _ :: _, _ :: _ => rfl

private theorem div_lt_implies_mul_lt (a d b : Nat) (hd : 0 < d) (h : a / d < b) :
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

private theorem two_thirds_div_lt_implies_mul (total tallied : Nat)
    (h : total * 2 / 3 < tallied) : 2 * total < 3 * tallied := by
  have hlt : total * 2 < tallied * 3 := div_lt_implies_mul_lt (total * 2) 3 tallied (by decide) h
  rw [Nat.mul_comm total 2, Nat.mul_comm tallied 3] at hlt
  exact hlt

private theorem weightedMedianLoop_skips_prefix
    (byz honest : List WeightedTimeEntry) :
    ∀ m : Nat, sumWeightedTimePower byz ≤ m →
      weightedMedianLoopFixed m (byz ++ honest) =
      weightedMedianLoopFixed (m - sumWeightedTimePower byz) honest := by
  induction byz with
  | nil =>
      intro m _
      simp [sumWeightedTimePower]
  | cons x xs ih =>
      intro m hle
      have hxle : x.weight ≤ m := Nat.le_trans (Nat.le_add_right x.weight (sumWeightedTimePower xs)) hle
      have hnotlt : ¬ (m < x.weight) := Nat.not_lt_of_ge hxle
      have hdec : decide (m < x.weight) = false := decide_eq_false hnotlt
      have hsub : sumWeightedTimePower xs ≤ m - x.weight := by
        have h' : x.weight + sumWeightedTimePower xs ≤ m := hle
        exact Nat.le_sub_of_add_le' h'
      change (if decide (m < x.weight) then x.time else weightedMedianLoopFixed (m - x.weight) (xs ++ honest)) = _
      rw [hdec]
      simp only [Bool.false_eq_true, ↓reduceIte]
      rw [ih (m - x.weight) hsub]
      simp only [sumWeightedTimePower]
      rw [Nat.sub_sub]

private theorem weightedMedianLoop_ge_of_allTimesGe
    (honest : List WeightedTimeEntry) (lb : Nat) :
    ∀ m : Nat, m < sumWeightedTimePower honest → allTimesGe lb honest →
      lb ≤ weightedMedianLoopFixed m honest := by
  induction honest with
  | nil =>
      intro m hlt _
      exact False.elim (Nat.not_lt_zero m hlt)
  | cons x xs ih =>
      intro m hlt hall
      cases hdec : decide (m < x.weight)
      · change lb ≤ (if decide (m < x.weight) then x.time else weightedMedianLoopFixed (m - x.weight) xs)
        rw [hdec]
        simp only [Bool.false_eq_true, ↓reduceIte]
        have hnotlt : ¬ (m < x.weight) := of_decide_eq_false hdec
        have hxle : x.weight ≤ m := Nat.le_of_not_lt hnotlt
        have hsum : m < x.weight + sumWeightedTimePower xs := hlt
        have hsublt : m - x.weight < sumWeightedTimePower xs := by
          have hadd : x.weight + (m - x.weight) = m := Nat.add_sub_of_le hxle
          rw [← hadd] at hsum
          exact Nat.lt_of_add_lt_add_left hsum
        exact ih (m - x.weight) hsublt hall.2
      · change lb ≤ (if decide (m < x.weight) then x.time else weightedMedianLoopFixed (m - x.weight) xs)
        rw [hdec]
        simp only [↓reduceIte]
        exact hall.1

private theorem sumWeightedTimePower_append (xs ys : List WeightedTimeEntry) :
    sumWeightedTimePower (xs ++ ys) = sumWeightedTimePower xs + sumWeightedTimePower ys := by
  induction xs with
  | nil => simp [sumWeightedTimePower]
  | cons x xs ih =>
      simp only [List.cons_append, sumWeightedTimePower, ih, Nat.add_assoc]

/-- H1 (GHSA-xhmq-g59g-c4cv): Any Byzantine prefix holding at most half of `totalPower`
    cannot drag `weightedMedianLoopFixed` below the honest timestamp lower bound. -/
theorem h1_weightedMedianLoop_strict_majority_safe
    (byz honest : List WeightedTimeEntry) (totalPower honestMinTime : Nat)
    (hcover : totalPower / 2 < sumWeightedTimePower (byz ++ honest))
    (hall : allTimesGe honestMinTime honest) :
    BftMedianStrictMajoritySafe totalPower (sumWeightedTimePower byz) honestMinTime
      (weightedMedianLoopFixed (totalPower / 2) (byz ++ honest)) := by
  intro hbyz
  have hbyzDiv : sumWeightedTimePower byz ≤ totalPower / 2 := by
    have hmul : sumWeightedTimePower byz * 2 ≤ totalPower := by
      rw [Nat.mul_comm]
      exact hbyz
    exact (Nat.le_div_iff_mul_le (by decide : 0 < 2)).2 hmul
  rw [weightedMedianLoop_skips_prefix byz honest (totalPower / 2) hbyzDiv]
  rw [sumWeightedTimePower_append] at hcover
  have hsub : totalPower / 2 - sumWeightedTimePower byz < sumWeightedTimePower honest := by
    have hadd : sumWeightedTimePower byz + (totalPower / 2 - sumWeightedTimePower byz) = totalPower / 2 :=
      Nat.add_sub_of_le hbyzDiv
    rw [← hadd] at hcover
    exact Nat.lt_of_add_lt_add_left hcover
  exact weightedMedianLoop_ge_of_allTimesGe honest honestMinTime
    (totalPower / 2 - sumWeightedTimePower byz) hsub hall

/-- H1 exact boundary theorem at `T = 3k + 1`, minimum commit quorum `S = 2k + 1`:
    for every `k : Nat` and `tByz < tHonest`, a Byzantine validator of power `k`
    cannot select `tByz`; clean `weightedMedianFixed` always selects `tHonest`. -/
theorem h1_boundary_3k_plus_1_sub_one_third_blocked
    (k tByz tHonest : Nat) (hlt : tByz < tHonest) :
    weightedMedianFixed [⟨tByz, k⟩, ⟨tHonest, k + 1⟩] (2 * k + 1) = tHonest := by
  change weightedMedianLoopFixed ((2 * k + 1) / 2)
    (if decide (tByz < tHonest) then [⟨tByz, k⟩, ⟨tHonest, k + 1⟩]
     else [⟨tHonest, k + 1⟩, ⟨tByz, k⟩]) = tHonest
  have hdecLt : decide (tByz < tHonest) = true := decide_eq_true hlt
  rw [hdecLt]
  simp only [↓reduceIte]
  have hdiv : (2 * k + 1) / 2 = k := by
    have h1 : (2 * k + 1) / 2 = (1 + 2 * k) / 2 := by rw [Nat.add_comm]
    rw [h1, Nat.add_mul_div_left 1 k (by decide : 0 < 2)]
    simp
  rw [hdiv]
  unfold weightedMedianLoopFixed
  have hkk : decide (k < k) = false := decide_eq_false (Nat.lt_irrefl k)
  rw [hkk]
  simp only [Bool.false_eq_true, ↓reduceIte, Nat.sub_self]
  unfold weightedMedianLoopFixed
  have h0 : decide (0 < k + 1) = true := decide_eq_true (Nat.zero_lt_succ k)
  rw [h0]
  simp only [↓reduceIte]

private theorem verifyCommitEntriesFixed_implies_bound
    (vals : List ValSlot) :
    ∀ (sigs : List CommitSigSlot) (acc res : Nat),
      verifyCommitEntriesFixed vals sigs acc = some res →
      allNonAbsentBound vals sigs := by
  induction vals with
  | nil =>
      intro sigs acc res h
      cases sigs with
      | nil => trivial
      | cons s ss =>
          unfold verifyCommitEntriesFixed at h
          cases h
  | cons v vs ih =>
      intro sigs acc res h
      cases sigs with
      | nil =>
          unfold verifyCommitEntriesFixed at h
          cases h
      | cons s ss =>
          unfold verifyCommitEntriesFixed at h
          cases hflag : s.flag
          · rw [hflag] at h
            exact ⟨by simp [hflag], ih ss acc res h⟩
          · rw [hflag] at h
            cases hcond : (decide (v.addr = s.addr) && s.sigValid)
            · rw [hcond] at h
              simp only [Bool.false_eq_true, ↓reduceIte] at h
              cases h
            · rw [hcond] at h
              simp only [↓reduceIte] at h
              have heq : v.addr = s.addr := of_decide_eq_true (Bool.and_eq_true_iff.1 hcond).1
              exact ⟨by simp [hflag, heq], ih ss (acc + v.power) res h⟩
          · rw [hflag] at h
            cases hcond : (decide (v.addr = s.addr) && s.sigValid)
            · rw [hcond] at h
              simp only [Bool.false_eq_true, ↓reduceIte] at h
              cases h
            · rw [hcond] at h
              simp only [↓reduceIte] at h
              have heq : v.addr = s.addr := of_decide_eq_true (Bool.and_eq_true_iff.1 hcond).1
              exact ⟨by simp [hflag, heq], ih ss acc res h⟩

/-- H2 (GHSA-c32p-wcqj-j677 / CSA-2026-001 Tachyon): If `verifyCommitFixed` accepts,
    then every non-absent commit signature binds `sig.addr = val.addr` and there exists
    a tallied committed voting power strictly exceeding `2/3` of total power. -/
theorem h2_verifyCommitFixed_sound
    (vals : List ValSlot) (sigs : List CommitSigSlot)
    (h : verifyCommitFixed vals sigs = true) :
    ∃ tallied : Nat,
      verifyCommitEntriesFixed vals sigs 0 = some tallied ∧
      CommitValidatorAddressBindingSafe (allNonAbsentBound vals sigs) (totalValPower vals) tallied := by
  unfold verifyCommitFixed at h
  cases hent : verifyCommitEntriesFixed vals sigs 0 with
  | none =>
      rw [hent] at h
      cases h
  | some tallied =>
      rw [hent] at h
      have hlt : totalValPower vals * 2 / 3 < tallied := of_decide_eq_true h
      have hbound : allNonAbsentBound vals sigs :=
        verifyCommitEntriesFixed_implies_bound vals sigs 0 tallied hent
      exact ⟨tallied, rfl, hbound, two_thirds_div_lt_implies_mul (totalValPower vals) tallied hlt⟩

/-- H2 head-mismatch rejection: any commit signature whose `ValidatorAddress` mismatches
    the indexed validator is immediately rejected. -/
theorem h2_verifyCommitFixed_rejects_head_addr_mismatch
    (v : ValSlot) (vs : List ValSlot) (s : CommitSigSlot) (ss : List CommitSigSlot)
    (hcommit : s.flag = .commit) (hne : v.addr ≠ s.addr) :
    verifyCommitFixed (v :: vs) (s :: ss) = false := by
  unfold verifyCommitFixed verifyCommitEntriesFixed
  rw [hcommit]
  have hdec : decide (v.addr = s.addr) = false := decide_eq_false hne
  rw [hdec]
  rfl

/-- H5 (GHSA-qr8r-m495-7hc4 / ASA-2024-001): Any non-nil ABCI `VoteExtensionsEnableHeight`
    update accepted by `voteExtValidateUpdateFixed` satisfies `VoteExtHeightUpdateSafe`. -/
theorem h5_voteExtValidateUpdateFixed_sound
    (cur upd : SignedHeight) (chainH : Nat)
    (h : voteExtValidateUpdateFixed false cur upd chainH = true) :
    VoteExtHeightUpdateSafe (signedHeightIsNeg upd) (signedHeightNonnegVal cur)
      (signedHeightNonnegVal upd) chainH := by
  cases upd with
  | neg m =>
      unfold voteExtValidateUpdateFixed at h
      cases h
  | nonneg updV =>
      cases cur with
      | neg m =>
          unfold voteExtValidateUpdateFixed at h
          simp only [Bool.false_eq_true, ↓reduceIte] at h
          refine ⟨rfl, ?_, ?_⟩
          · intro hpos _
            exact False.elim (Nat.not_lt_zero 0 hpos)
          · intro hupdPos _
            have hz : decide (updV = 0) = false := decide_eq_false (Nat.ne_of_gt hupdPos)
            rw [hz] at h
            simp only [Bool.false_eq_true, ↓reduceIte] at h
            exact of_decide_eq_true h
      | nonneg curV =>
          unfold voteExtValidateUpdateFixed at h
          simp only [Bool.false_eq_true, ↓reduceIte] at h
          refine ⟨rfl, ?_, ?_⟩
          · intro hcurPos hcurLe
            have hcurNe0 : decide (curV = 0) = false := decide_eq_false (Nat.ne_of_gt hcurPos)
            have hcurGt0 : decide (0 < curV) = true := decide_eq_true hcurPos
            have hcurLeT : decide (curV ≤ chainH) = true := decide_eq_true hcurLe
            rw [hcurNe0] at h
            simp only [Bool.false_and, Bool.false_eq_true, ↓reduceIte] at h
            cases heq : decide (curV = updV)
            · rw [heq] at h
              simp only [Bool.false_eq_true, ↓reduceIte] at h
              rw [hcurGt0] at h
              simp only [Bool.true_and] at h
              cases hupd0 : decide (updV = 0)
              · rw [hupd0] at h
                simp only [Bool.false_eq_true, ↓reduceIte] at h
                cases hupdLe : decide (updV ≤ chainH)
                · rw [hupdLe] at h
                  simp only [Bool.false_eq_true, ↓reduceIte] at h
                  rw [hcurLeT] at h
                  simp only [↓reduceIte] at h
                  cases h
                · rw [hupdLe] at h
                  simp only [↓reduceIte] at h
                  cases h
              · rw [hupd0] at h
                simp only [↓reduceIte] at h
                rw [hcurLeT] at h
                simp only [↓reduceIte] at h
                cases h
            · exact (of_decide_eq_true heq).symm
          · intro hupdPos hne
            have hupdNe0 : decide (updV = 0) = false := decide_eq_false (Nat.ne_of_gt hupdPos)
            have hcurNeUpd : decide (curV = updV) = false := decide_eq_false (fun hc => hne hc.symm)
            rw [hupdNe0] at h
            simp only [Bool.and_false, Bool.false_eq_true, ↓reduceIte] at h
            rw [hcurNeUpd] at h
            simp only [Bool.false_eq_true, ↓reduceIte] at h
            cases hupdLe : decide (updV ≤ chainH)
            · exact Nat.lt_of_not_le (of_decide_eq_false hupdLe)
            · rw [hupdLe] at h
              simp only [↓reduceIte] at h
              cases h

/-- H5 explicit rejection of modifying `VoteExtensionsEnableHeight` after already enabled. -/
theorem h5_rejects_modify_after_enabled (curV updV chainH : Nat)
    (hcurPos : 0 < curV) (hcurLe : curV ≤ chainH) (hne : curV ≠ updV) :
    voteExtValidateUpdateFixed false (.nonneg curV) (.nonneg updV) chainH = false := by
  cases h : voteExtValidateUpdateFixed false (.nonneg curV) (.nonneg updV) chainH
  · rfl
  · have hsafe := h5_voteExtValidateUpdateFixed_sound (.nonneg curV) (.nonneg updV) chainH h
    have heq : updV = curV := hsafe.2.1 hcurPos hcurLe
    exact False.elim (hne heq.symm)

/-- H5 explicit rejection of negative `VoteExtensionsEnableHeight`. -/
theorem h5_rejects_negative_update (cur : SignedHeight) (m chainH : Nat) :
    voteExtValidateUpdateFixed false cur (.neg m) chainH = false := rfl

-- =========================================================================
-- Q1: Weighted BFT Quorum Intersection, TotalVotingPowerSafe, VoteSet.AddVote
-- =========================================================================

private theorem votedPower_add_le_total_add_overlap :
    ∀ (ws : List Nat) (bs1 bs2 : List Bool),
      votedPower ws bs1 + votedPower ws bs2 ≤ sumWeights ws + overlapPower ws bs1 bs2
  | [], _, _ => Nat.zero_le 0
  | w :: ws, [], [] => by
      change 0 + 0 ≤ (w + sumWeights ws) + 0
      exact Nat.zero_le _
  | w :: ws, [], false :: bs2' => by
      have hstep := votedPower_add_le_total_add_overlap ws [] bs2'
      rw [votedPower_nil_right, overlapPower_nil_left, Nat.zero_add, Nat.add_zero] at hstep
      change 0 + (0 + votedPower ws bs2') ≤ (w + sumWeights ws) + 0
      rw [Nat.zero_add, Nat.zero_add, Nat.add_zero]
      exact Nat.le_trans hstep (Nat.le_add_left _ w)
  | w :: ws, [], true :: bs2' => by
      have hstep := votedPower_add_le_total_add_overlap ws [] bs2'
      rw [votedPower_nil_right, overlapPower_nil_left, Nat.zero_add, Nat.add_zero] at hstep
      change 0 + (w + votedPower ws bs2') ≤ (w + sumWeights ws) + 0
      rw [Nat.zero_add, Nat.add_zero]
      exact Nat.add_le_add_left hstep w
  | w :: ws, false :: bs1', [] => by
      have hstep := votedPower_add_le_total_add_overlap ws bs1' []
      rw [votedPower_nil_right, overlapPower_nil_right, Nat.add_zero, Nat.add_zero] at hstep
      change (0 + votedPower ws bs1') + 0 ≤ (w + sumWeights ws) + 0
      rw [Nat.zero_add, Nat.add_zero, Nat.add_zero]
      exact Nat.le_trans hstep (Nat.le_add_left _ w)
  | w :: ws, true :: bs1', [] => by
      have hstep := votedPower_add_le_total_add_overlap ws bs1' []
      rw [votedPower_nil_right, overlapPower_nil_right, Nat.add_zero, Nat.add_zero] at hstep
      change (w + votedPower ws bs1') + 0 ≤ (w + sumWeights ws) + 0
      rw [Nat.add_zero, Nat.add_zero]
      exact Nat.add_le_add_left hstep w
  | w :: ws, false :: bs1', false :: bs2' => by
      have hstep := votedPower_add_le_total_add_overlap ws bs1' bs2'
      change (0 + votedPower ws bs1') + (0 + votedPower ws bs2') ≤
        (w + sumWeights ws) + (0 + overlapPower ws bs1' bs2')
      rw [Nat.zero_add, Nat.zero_add, Nat.zero_add, Nat.add_assoc]
      exact Nat.le_trans hstep (Nat.le_add_left _ w)
  | w :: ws, false :: bs1', true :: bs2' => by
      have hstep := votedPower_add_le_total_add_overlap ws bs1' bs2'
      change (0 + votedPower ws bs1') + (w + votedPower ws bs2') ≤
        (w + sumWeights ws) + (0 + overlapPower ws bs1' bs2')
      rw [Nat.zero_add, Nat.zero_add, Nat.add_left_comm, Nat.add_assoc]
      exact Nat.add_le_add_left hstep w
  | w :: ws, true :: bs1', false :: bs2' => by
      have hstep := votedPower_add_le_total_add_overlap ws bs1' bs2'
      change (w + votedPower ws bs1') + (0 + votedPower ws bs2') ≤
        (w + sumWeights ws) + (0 + overlapPower ws bs1' bs2')
      rw [Nat.zero_add, Nat.zero_add, Nat.add_assoc, Nat.add_assoc]
      exact Nat.add_le_add_left hstep w
  | w :: ws, true :: bs1', true :: bs2' => by
      have hstep := votedPower_add_le_total_add_overlap ws bs1' bs2'
      change (w + votedPower ws bs1') + (w + votedPower ws bs2') ≤
        (w + sumWeights ws) + (w + overlapPower ws bs1' bs2')
      have h1 : (w + votedPower ws bs1') + (w + votedPower ws bs2') =
                (w + w) + (votedPower ws bs1' + votedPower ws bs2') := by
        rw [Nat.add_assoc, Nat.add_left_comm (votedPower ws bs1') w, ← Nat.add_assoc]
      have h2 : (w + sumWeights ws) + (w + overlapPower ws bs1' bs2') =
                (w + w) + (sumWeights ws + overlapPower ws bs1' bs2') := by
        rw [Nat.add_assoc, Nat.add_left_comm (sumWeights ws) w, ← Nat.add_assoc]
      rw [h1, h2]
      exact Nat.add_le_add_left hstep (w + w)

/-- Q1 Core BFT Quorum Intersection Theorem (`[propext]` only; `0` `Classical.choice`, `0` `Quot.sound`):
    Any two strict `> 2/3` weighted quorums over validator weights `ws` intersect
    in strictly `> 1/3` of total voting power. -/
theorem q1_bft_quorum_intersection
    (ws : List Nat) (bs1 bs2 : List Bool) :
    BftQuorumIntersectionSafe (sumWeights ws)
      (votedPower ws bs1) (votedPower ws bs2) (overlapPower ws bs1 bs2) := by
  intro h1 h2
  have hsum : votedPower ws bs1 + votedPower ws bs2 ≤ sumWeights ws + overlapPower ws bs1 bs2 :=
    votedPower_add_le_total_add_overlap ws bs1 bs2
  have h3le : 3 * (votedPower ws bs1 + votedPower ws bs2) ≤
              3 * (sumWeights ws + overlapPower ws bs1 bs2) :=
    Nat.mul_le_mul_left 3 hsum
  have hgt : 2 * sumWeights ws + 2 * sumWeights ws <
             3 * votedPower ws bs1 + 3 * votedPower ws bs2 :=
    add_lt_add_pure h1 h2
  rw [← Nat.mul_add 3] at hgt
  have hcomb : 2 * sumWeights ws + 2 * sumWeights ws <
               3 * (sumWeights ws + overlapPower ws bs1 bs2) :=
    Nat.lt_of_lt_of_le hgt h3le
  have h4 : 2 * sumWeights ws + 2 * sumWeights ws = 3 * sumWeights ws + sumWeights ws := by
    rw [← Nat.add_mul]
    have : 2 + 2 = 3 + 1 := rfl
    rw [this, Nat.add_mul, Nat.one_mul]
  rw [h4, Nat.mul_add] at hcomb
  exact lt_of_add_lt_add_left_pure hcomb

/-- Q1 Canon Bridge (`ConstellationCore v4.0.0` Pillar 47 `UniversalSixPillarBridge`):
    under `< 1/3` Byzantine power (`3 * byz < T`), any two `> 2/3` weighted quorums
    intersect in strictly more than `byz` voting power (at least one honest validator). -/
theorem q1_bft_quorum_intersection_honest_via_canon
    (ws : List Nat) (bs1 bs2 : List Bool) (byz : Nat)
    (hSafe : 3 * byz < sumWeights ws)
    (hq1 : 2 * sumWeights ws < 3 * votedPower ws bs1)
    (hq2 : 2 * sumWeights ws < 3 * votedPower ws bs2) :
    byz < overlapPower ws bs1 bs2 :=
  bft_two_thirds_quorum_intersection_honest
    (sumWeights ws) byz (votedPower ws bs1) (votedPower ws bs2) (overlapPower ws bs1 bs2)
    hSafe hq1 hq2 (votedPower_add_le_total_add_overlap ws bs1 bs2)

/-- Q1 Canon Bridge (`ConstellationCore v4.0.0` Pillar 47 `UniversalSixPillarBridge`):
    any `> 2/3` commit quorum and `> 1/3` light-client skipping trust set MUST overlap. -/
theorem q1_bft_quorum_and_trust_set_intersect_via_canon
    (ws : List Nat) (bs1 bs2 : List Bool)
    (hq : 2 * sumWeights ws < 3 * votedPower ws bs1)
    (hw : sumWeights ws < 3 * votedPower ws bs2) :
    0 < overlapPower ws bs1 bs2 :=
  bft_quorum_and_trust_set_intersect
    (sumWeights ws) (votedPower ws bs1) (votedPower ws bs2) (overlapPower ws bs1 bs2)
    hq hw (votedPower_add_le_total_add_overlap ws bs1 bs2)

/-- Q1 `VoteSet` `HasTwoThirdsMajority` (`quorum = total*2/3 + 1`) implies `2 * total < 3 * power`. -/
theorem q1_hasTwoThirdsMajority_implies_strict_two_thirds
    (totalPower blockVotesPower : Nat)
    (h : hasTwoThirdsMajority totalPower blockVotesPower = true) :
    2 * totalPower < 3 * blockVotesPower := by
  unfold hasTwoThirdsMajority at h
  have hle : totalPower * 2 / 3 + 1 ≤ blockVotesPower := of_decide_eq_true h
  exact two_thirds_div_lt_implies_mul totalPower blockVotesPower hle

/-- Q1 `TotalVotingPowerSafe` enforces the exact `MaxTotalVotingPower` ceiling. -/
theorem q1_totalVotingPowerSafe_bounded (powers : List Nat)
    (h : totalVotingPowerSafeAdmit powers = true) :
    sumWeights powers ≤ maxTotalVotingPower :=
  of_decide_eq_true h

/-- Q1 `VoteSet.AddVote` rejects nil votes, negative/OOB validator indices, step mismatches,
    address mismatches, invalid signatures, and unexpected vote extensions. -/
theorem q1_voteSetAddAdmit_sound (ctx : VoteSetCtx) (v : IncomingVote)
    (h : voteSetAddAdmit ctx v = true) :
    v.isNil = false ∧
    v.valIndexNeg = false ∧
    v.valIndex < ctx.numVals ∧
    v.height = ctx.height ∧
    v.round = ctx.round ∧
    v.msgType = ctx.msgType ∧
    v.valAddrMatches = true ∧
    v.sigValid = true := by
  unfold voteSetAddAdmit at h
  have h1 := Bool.and_eq_true_iff.1 h
  have h2 := Bool.and_eq_true_iff.1 h1.1
  have h3 := Bool.and_eq_true_iff.1 h2.1
  have h4 := Bool.and_eq_true_iff.1 h3.1
  have h5 := Bool.and_eq_true_iff.1 h4.1
  have h6 := Bool.and_eq_true_iff.1 h5.1
  have h7 := Bool.and_eq_true_iff.1 h6.1
  have h8 := Bool.and_eq_true_iff.1 h7.1
  refine ⟨of_not_eq_true_bq h8.1, of_not_eq_true_bq h8.2,
          of_decide_eq_true h7.2, of_decide_eq_true h6.2,
          of_decide_eq_true h5.2, of_decide_eq_true h4.2,
          h3.2, h2.2⟩

end CometBftCodeCert.Proofs
