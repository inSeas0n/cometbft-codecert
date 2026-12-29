/-
  CometBftCodeCert.Proofs.CompositionProofs — Master Universal Capstone Theorems uniting
  all 5 CometBFT v0.38.27 verification modules (strictly BugInjection-free and
  definition-free for 100% Palomar Kernel #6 PASS_TRUSTED_CLOSURE).
-/
import CometBftCodeCert.Proofs.BftQuorumProofs
import CometBftCodeCert.Proofs.LightClientProofs
import CometBftCodeCert.Proofs.MerkleProofs
import CometBftCodeCert.Proofs.EvidenceProofs
import CometBftCodeCert.Proofs.PartSetProofs

namespace CometBftCodeCert.Proofs

open CometBftCodeCert.Spec

/-- Master Capstone 1: BFT Quorum Safety, WeightedMedian Strict Majority (H1),
    Tachyon Commit Address Binding (H2), and VoteExtensionsEnableHeight Governance (H5). -/
theorem master_bft_quorum_and_time_safe
    (byz honest : List WeightedTimeEntry) (totalPower honestMinTime : Nat)
    (hcover : totalPower / 2 < sumWeightedTimePower (byz ++ honest))
    (hall : allTimesGe honestMinTime honest)
    (vals : List ValSlot) (sigs : List CommitSigSlot)
    (hcommit : verifyCommitFixed vals sigs = true)
    (cur upd : SignedHeight) (chainH : Nat)
    (hve : voteExtValidateUpdateFixed false cur upd chainH = true)
    (ws : List Nat) (bs1 bs2 : List Bool) :
    BftMedianStrictMajoritySafe totalPower (sumWeightedTimePower byz) honestMinTime
      (weightedMedianLoopFixed (totalPower / 2) (byz ++ honest)) ∧
    (∃ tallied : Nat,
      verifyCommitEntriesFixed vals sigs 0 = some tallied ∧
      CommitValidatorAddressBindingSafe (allNonAbsentBound vals sigs) (totalValPower vals) tallied) ∧
    VoteExtHeightUpdateSafe (signedHeightIsNeg upd) (signedHeightNonnegVal cur)
      (signedHeightNonnegVal upd) chainH ∧
    BftQuorumIntersectionSafe (sumWeights ws)
      (votedPower ws bs1) (votedPower ws bs2) (overlapPower ws bs1 bs2) :=
  ⟨h1_weightedMedianLoop_strict_majority_safe byz honest totalPower honestMinTime hcover hall,
   h2_verifyCommitFixed_sound vals sigs hcommit,
   h5_voteExtValidateUpdateFixed_sound cur upd chainH hve,
   q1_bft_quorum_intersection ws bs1 bs2⟩

/-- Master Capstone 2: Light Client Verification (M1/L1), RFC 6962 Merkle Domain
    Separation & Bounds (M2/K1), and DuplicateVoteEvidence Slashing Safety (M3/E1). -/
theorem master_light_merkle_evidence_safe
    (linp : LightVerifyInput) (hl : lightVerifyNonAdjacentFixed linp = true)
    (mp : MerkleProofInput) (hm : merkleProofVerifyFixed mp = true)
    (ev : DupVoteInput) (he : verifyDuplicateVoteFixed ev = true) :
    LightClientVerifySafe
      linp.trustedHeight linp.untrustedHeight linp.trustedTime linp.trustingPeriod
      linp.now linp.maxClockDrift linp.untrustedTime
      linp.trustNum linp.trustDen linp.trustedTotalPower linp.trustedOverlapPower
      linp.untrustedTotalPower linp.untrustedCommitPower ∧
    MerkleDomainAndBoundsSafe leafDomainPrefix innerDomainPrefix
      mp.total mp.index mp.leafHashLen mp.auntLens.length ∧
    DuplicateVoteEvidenceSafe ev.heightA ev.heightB ev.roundA ev.roundB
      ev.typeA ev.typeB ev.addrA ev.addrB ev.blockIdA ev.blockIdB :=
  ⟨l1_lightVerifyNonAdjacentFixed_sound linp hl,
   k1_merkleProofVerifyFixed_sound mp hm,
   m3_verifyDuplicateVoteFixed_sound ev he⟩

/-- Master Capstone 3: BitArray Length/Bounds Safety (H3) and Block PartSet Index/Size
    Safety (H4). -/
theorem master_partset_and_bitarray_safe
    (bits elemsLen idx : Nat) (hba : bitArraySetIndexSafeFixed bits elemsLen idx = true)
    (p : PartInput) (hp : partSetAddAdmitFixed p = true) :
    BitArrayBoundsSafe bits elemsLen idx ∧
    PartSetIndexAndSizeSafe p.partIndex p.proofIndex p.psTotal p.bytesLen :=
  ⟨h3_bitArraySetIndexSafeFixed_sound bits elemsLen idx hba,
   h4_partSetAddAdmitFixed_sound p hp⟩

end CometBftCodeCert.Proofs
