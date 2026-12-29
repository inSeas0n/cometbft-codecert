/-
  CometBftCodeCert.Proofs.PartSetProofs — Machine-checked Pure-Init proofs for
  H3 (GHSA-hrhf-2vcr-ghch / ASA-2025-003 BitArray) and
  H4 (GHSA-r3r4-g7hq-pq4f / ASA-2025-002 Block PartSet).
  Strictly definition-free (theorems only, 100% Palomar Kernel #6 compliant).
-/
import CometBftCodeCert.Spec.PartSetSpec

namespace CometBftCodeCert.Proofs

open CometBftCodeCert.Spec

/-- H3 Arithmetic Invariant: whenever `idx < bits`, word index `idx / 64` is strictly
    less than `bitArrayNumElements bits = (bits + 63) / 64`. -/
theorem h3_valid_bitArray_index_in_bounds (bits idx : Nat) (hlt : idx < bits) :
    idx / 64 < bitArrayNumElements bits := by
  unfold bitArrayNumElements
  have h1 : 64 * (idx / 64) ≤ idx := by
    have hle : 64 * (idx / 64) ≤ 64 * (idx / 64) + idx % 64 := Nat.le_add_right _ _
    rw [Nat.div_add_mod idx 64] at hle
    exact hle
  have h2 : idx + 1 ≤ bits := hlt
  have h3 : (idx / 64 + 1) * 64 ≤ bits + 63 := by
    rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm (idx / 64) 64]
    have hstep1 : 64 * (idx / 64) + 64 ≤ idx + 64 := Nat.add_le_add_right h1 64
    have hstep2 : idx + 64 = (idx + 1) + 63 := by rw [Nat.add_assoc]
    rw [hstep2] at hstep1
    exact Nat.le_trans hstep1 (Nat.add_le_add_right h2 63)
  exact (Nat.le_div_iff_mul_le (by decide : 0 < 64)).2 h3

/-- H3 (GHSA-hrhf-2vcr-ghch / ASA-2025-003): `bitArraySetIndexSafeFixed` guarantees
    Tier-1 `BitArrayBoundsSafe` (zero OOB slice panic even on malformed arrays). -/
theorem h3_bitArraySetIndexSafeFixed_sound (bits elemsLen idx : Nat)
    (h : bitArraySetIndexSafeFixed bits elemsLen idx = true) :
    BitArrayBoundsSafe bits elemsLen idx := by
  unfold bitArraySetIndexSafeFixed at h
  have h1 := Bool.and_eq_true_iff.1 h
  exact ⟨of_decide_eq_true h1.1, of_decide_eq_true h1.2⟩

/-- H3 Validation-to-Access Bridge: a `ValidateBasic`-passing non-nil `BitArray` admits
    every in-range bit index `idx < bits` safely without OOB access. -/
theorem h3_bitArrayValidateBasic_implies_setIndex_safe (bits elemsLen idx : Nat)
    (hval : bitArrayValidateBasicFixed false bits elemsLen = true)
    (hlt : idx < bits) :
    bitArraySetIndexSafeFixed bits elemsLen idx = true := by
  unfold bitArrayValidateBasicFixed at hval
  simp only [Bool.false_eq_true, ↓reduceIte] at hval
  have heq : bitArrayNumElements bits = elemsLen := of_decide_eq_true hval
  have hword : idx / 64 < elemsLen := by
    rw [← heq]
    exact h3_valid_bitArray_index_in_bounds bits idx hlt
  unfold bitArraySetIndexSafeFixed
  rw [decide_eq_true hlt, decide_eq_true hword]
  rfl

/-- H4 (GHSA-r3r4-g7hq-pq4f / ASA-2025-002): `partSetAddAdmitFixed` guarantees Tier-1
    `PartSetIndexAndSizeSafe` (`partIndex = proofIndex`, `partIndex < psTotal`,
    `bytesLen ≤ 65536`, and full `65536`-byte inner parts). -/
theorem h4_partSetAddAdmitFixed_sound (p : PartInput)
    (h : partSetAddAdmitFixed p = true) :
    PartSetIndexAndSizeSafe p.partIndex p.proofIndex p.psTotal p.bytesLen := by
  unfold partSetAddAdmitFixed at h
  have h1 := Bool.and_eq_true_iff.1 h
  have h2 := Bool.and_eq_true_iff.1 h1.1
  have h3 := Bool.and_eq_true_iff.1 h2.1
  have h4 := Bool.and_eq_true_iff.1 h3.1
  have hptEq : p.proofTotal = p.psTotal := of_decide_eq_true h2.2
  have hidxLt : p.partIndex < p.psTotal := of_decide_eq_true h4.2
  unfold partValidateBasicFixed at h4
  have hv1 := Bool.and_eq_true_iff.1 h4.1
  have hv2 := Bool.and_eq_true_iff.1 hv1.1
  have hv3 := Bool.and_eq_true_iff.1 hv2.1
  have hlenLe : p.bytesLen ≤ blockPartSizeBytes := of_decide_eq_true hv3.1
  have hidxEq : p.partIndex = p.proofIndex := of_decide_eq_true hv2.2
  refine ⟨hidxEq, hidxLt, hlenLe, ?_⟩
  intro hinner
  rw [← hptEq] at hinner
  have hdec : decide (p.partIndex + 1 < p.proofTotal) = true := decide_eq_true hinner
  have hsz := hv3.2
  rw [hdec] at hsz
  simp only [↓reduceIte] at hsz
  exact of_decide_eq_true hsz

/-- H4 Explicit rejection of `part.Index ≠ part.Proof.Index` (ASA-2025-002). -/
theorem h4_partValidateBasic_rejects_index_mismatch (p : PartInput)
    (hne : p.partIndex ≠ p.proofIndex) :
    partValidateBasicFixed p = false := by
  unfold partValidateBasicFixed
  have hdec : decide (p.partIndex = p.proofIndex) = false := decide_eq_false hne
  rw [hdec]
  simp

/-- H4 Explicit rejection of oversized block parts (`bytesLen > 65536`). -/
theorem h4_partValidateBasic_rejects_oversized (p : PartInput)
    (hgt : blockPartSizeBytes < p.bytesLen) :
    partValidateBasicFixed p = false := by
  unfold partValidateBasicFixed
  have hdec : decide (p.bytesLen ≤ blockPartSizeBytes) = false :=
    decide_eq_false (Nat.not_le_of_gt hgt)
  rw [hdec]
  rfl

/-- H4 Exact constant identity matching `types/params.go:23`. -/
theorem h4_maxBlockPartsCount_exact :
    maxBlockSizeBytes / blockPartSizeBytes + 1 = maxBlockPartsCount := rfl

end CometBftCodeCert.Proofs
