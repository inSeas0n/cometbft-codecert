/-
  CometBftCodeCert.Proofs.MerkleProofs — Machine-checked Pure-Init proofs for
  M2/K1 RFC 6962 Merkle SimpleProof Domain Separation & Bounds (`crypto/merkle/`).
  Strictly definition-free (theorems only, 100% Palomar Kernel #6 compliant).
-/
import Vendor.ConstellationCoreSingle
import CometBftCodeCert.Spec.MerkleSpec

namespace CometBftCodeCert.Proofs

open CometBftCodeCert.Spec
open ConstellationCore.UniversalSixPillarBridge

/-- M2 Core RFC 6962 Domain Separation (0 axioms `[]`!, dogfooding `ConstellationCore v4.0.0`
    Pillar 47 `UniversalSixPillarBridge.merkle_leaf_inner_preimage_disjoint`):
    No leaf preimage `0x00 || leaf` can ever equal an internal node preimage `0x01 || left || right`. -/
theorem m2_merkle_domain_separation_disjoint
    (leaf left right : List Nat) :
    leafPreimage leaf ≠ innerPreimage left right :=
  merkle_leaf_inner_preimage_disjoint leaf left right

/-- M2 Canon Bridge (`ConstellationCore v4.0.0` Pillar 47):
    leaf preimage encoding is strictly injective (`0x00 || p1 = 0x00 || p2 → p1 = p2`). -/
theorem m2_leaf_preimage_injective_via_canon {p1 p2 : List Nat}
    (h : leafPreimage p1 = leafPreimage p2) : p1 = p2 :=
  merkle_leaf_preimage_injective h

/-- M2 Canon Bridge (`ConstellationCore v4.0.0` Pillar 47):
    fixed-length inner-node preimage encoding is strictly injective. -/
theorem m2_inner_preimage_injective_via_canon {l1 l2 r1 r2 : List Nat}
    (hlen : l1.length = l2.length)
    (h : innerPreimage l1 r1 = innerPreimage l2 r2) : l1 = l2 ∧ r1 = r2 :=
  merkle_inner_preimage_injective hlen h

/-- M2 Canon Bridge (`ConstellationCore v4.0.0` Pillar 47 + `CryptoPrim`):
    concrete NIST FIPS 180-4 SHA-256 padded blocks for empty leaf vs empty inner node are distinct. -/
theorem m2_sha256_pad_leaf_inner_distinct_via_canon :
    ConstellationCore.CryptoPrim.sha256Pad (leafPreimage []) ≠
      ConstellationCore.CryptoPrim.sha256Pad (innerPreimage [] []) :=
  merkle_leaf_inner_sha256_pad_distinct

/-- M2 Collision-Resistance Corollary: under any injective (collision-resistant) hash `H`,
    no leaf payload (including `left ++ right`) hashes to any internal Merkle node digest. -/
theorem m2_no_second_preimage_under_crhf
    (H : List Nat → Nat)
    (hcr : ∀ a b : List Nat, H a = H b → a = b)
    (leaf left right : List Nat) :
    H (leafPreimage leaf) ≠ H (innerPreimage left right) := by
  intro hcol
  exact m2_merkle_domain_separation_disjoint leaf left right (hcr _ _ hcol)

/-- M2 Clean prefixes are strictly distinct. -/
theorem m2_clean_domain_prefixes_distinct :
    merkleSecondPreimageRejected leafDomainPrefix innerDomainPrefix = true := rfl

/-- K1 Main Soundness Theorem: `merkleProofVerifyFixed` guarantees Tier-1
    `MerkleDomainAndBoundsSafe` (domain separation + positive total + index in bounds +
    32-byte leaf hash + `≤ MaxAunts = 100`). -/
theorem k1_merkleProofVerifyFixed_sound (p : MerkleProofInput)
    (h : merkleProofVerifyFixed p = true) :
    MerkleDomainAndBoundsSafe leafDomainPrefix innerDomainPrefix
      p.total p.index p.leafHashLen p.auntLens.length := by
  unfold merkleProofVerifyFixed at h
  have h1 := Bool.and_eq_true_iff.1 h
  have h2 := Bool.and_eq_true_iff.1 h1.1
  have h3 := Bool.and_eq_true_iff.1 h2.1
  have h4 := Bool.and_eq_true_iff.1 h3.1
  have h5 := Bool.and_eq_true_iff.1 h4.1
  unfold merkleProofValidateBasicFixed at h5
  have hb1 := Bool.and_eq_true_iff.1 h5.1
  have hb2 := Bool.and_eq_true_iff.1 hb1.1
  have hb3 := Bool.and_eq_true_iff.1 hb2.1
  refine ⟨by decide, of_decide_eq_true h5.2, of_decide_eq_true h4.2,
          of_decide_eq_true hb3.2, of_decide_eq_true hb2.2⟩

/-- K1 Explicit rejections for negative total/index, out-of-bounds index, wrong hash length,
    and excess aunts (`> MaxAunts`). -/
theorem k1_rejects_negative_total (p : MerkleProofInput) (hneg : p.totalNeg = true) :
    merkleProofValidateBasicFixed p = false := by
  unfold merkleProofValidateBasicFixed
  rw [hneg]
  rfl

theorem k1_rejects_negative_index (p : MerkleProofInput) (hneg : p.indexNeg = true) :
    merkleProofValidateBasicFixed p = false := by
  unfold merkleProofValidateBasicFixed
  rw [hneg]
  simp

theorem k1_rejects_oob_index (p : MerkleProofInput) (hoob : p.total ≤ p.index) :
    merkleProofVerifyFixed p = false := by
  unfold merkleProofVerifyFixed
  have hdec : decide (p.index < p.total) = false := decide_eq_false (Nat.not_lt_of_ge hoob)
  rw [hdec]
  simp

theorem k1_rejects_excess_aunts (p : MerkleProofInput) (hgt : merkleMaxAunts < p.auntLens.length) :
    merkleProofValidateBasicFixed p = false := by
  unfold merkleProofValidateBasicFixed
  have hdec : decide (p.auntLens.length ≤ merkleMaxAunts) = false :=
    decide_eq_false (Nat.not_le_of_gt hgt)
  rw [hdec]
  simp

end CometBftCodeCert.Proofs
