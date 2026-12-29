/-
  Challenge.lean — Palomar 5-Kernel Axiom-Pinned Headline Verification Surface
  for CometBftCodeCert (cometbft/cometbft v0.38.27).
-/
import CometBftCodeCert

/-- info: 'CometBftCodeCert.Proofs.h1_weightedMedianLoop_strict_majority_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h1_weightedMedianLoop_strict_majority_safe
/-- info: 'CometBftCodeCert.Proofs.h1_boundary_3k_plus_1_sub_one_third_blocked' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h1_boundary_3k_plus_1_sub_one_third_blocked
/-- info: 'CometBftCodeCert.Proofs.h2_verifyCommitFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h2_verifyCommitFixed_sound
/-- info: 'CometBftCodeCert.Proofs.h2_verifyCommitFixed_rejects_head_addr_mismatch' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h2_verifyCommitFixed_rejects_head_addr_mismatch
/-- info: 'CometBftCodeCert.Proofs.h3_valid_bitArray_index_in_bounds' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h3_valid_bitArray_index_in_bounds
/-- info: 'CometBftCodeCert.Proofs.h3_bitArraySetIndexSafeFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h3_bitArraySetIndexSafeFixed_sound
/-- info: 'CometBftCodeCert.Proofs.h3_bitArrayValidateBasic_implies_setIndex_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h3_bitArrayValidateBasic_implies_setIndex_safe
/-- info: 'CometBftCodeCert.Proofs.h4_partSetAddAdmitFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h4_partSetAddAdmitFixed_sound
/-- info: 'CometBftCodeCert.Proofs.h4_partValidateBasic_rejects_index_mismatch' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h4_partValidateBasic_rejects_index_mismatch
/-- info: 'CometBftCodeCert.Proofs.h5_voteExtValidateUpdateFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h5_voteExtValidateUpdateFixed_sound
/-- info: 'CometBftCodeCert.Proofs.h5_rejects_modify_after_enabled' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h5_rejects_modify_after_enabled
/-- info: 'CometBftCodeCert.Proofs.q1_bft_quorum_intersection' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.q1_bft_quorum_intersection
/-- info: 'CometBftCodeCert.Proofs.m2_sha256_pad_leaf_inner_distinct_via_canon' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m2_sha256_pad_leaf_inner_distinct_via_canon
/-- info: 'CometBftCodeCert.Proofs.m2_inner_preimage_injective_via_canon' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m2_inner_preimage_injective_via_canon
/-- info: 'CometBftCodeCert.Proofs.m2_leaf_preimage_injective_via_canon' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m2_leaf_preimage_injective_via_canon
/-- info: 'CometBftCodeCert.Proofs.m1_trustPeriodValid_implies_not_expired_via_canon' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m1_trustPeriodValid_implies_not_expired_via_canon
/-- info: 'CometBftCodeCert.Proofs.l1_skipping_unforgeable_via_canon' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.l1_skipping_unforgeable_via_canon
/-- info: 'CometBftCodeCert.Proofs.q1_bft_quorum_and_trust_set_intersect_via_canon' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.q1_bft_quorum_and_trust_set_intersect_via_canon
/-- info: 'CometBftCodeCert.Proofs.q1_bft_quorum_intersection_honest_via_canon' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.q1_bft_quorum_intersection_honest_via_canon
/-- info: 'CometBftCodeCert.Proofs.q1_hasTwoThirdsMajority_implies_strict_two_thirds' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.q1_hasTwoThirdsMajority_implies_strict_two_thirds
/-- info: 'CometBftCodeCert.Proofs.q1_totalVotingPowerSafe_bounded' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.q1_totalVotingPowerSafe_bounded
/-- info: 'CometBftCodeCert.Proofs.q1_voteSetAddAdmit_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.q1_voteSetAddAdmit_sound
/-- info: 'CometBftCodeCert.Proofs.l1_validateTrustLevel_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.l1_validateTrustLevel_sound
/-- info: 'CometBftCodeCert.Proofs.l1_lightVerifyNonAdjacentFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.l1_lightVerifyNonAdjacentFixed_sound
/-- info: 'CometBftCodeCert.Proofs.l1_lightVerifyAdjacentFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.l1_lightVerifyAdjacentFixed_sound
/-- info: 'CometBftCodeCert.Proofs.l1_skipping_overlap_contains_honest' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.l1_skipping_overlap_contains_honest
/-- info: 'CometBftCodeCert.Proofs.m2_merkle_domain_separation_disjoint' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m2_merkle_domain_separation_disjoint
/-- info: 'CometBftCodeCert.Proofs.m2_no_second_preimage_under_crhf' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m2_no_second_preimage_under_crhf
/-- info: 'CometBftCodeCert.Proofs.k1_merkleProofVerifyFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.k1_merkleProofVerifyFixed_sound
/-- info: 'CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_sound
/-- info: 'CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_rejects_same_block' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_rejects_same_block
/-- info: 'CometBftCodeCert.Proofs.e1_isEvidenceExpiredFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.e1_isEvidenceExpiredFixed_sound
/-- info: 'CometBftCodeCert.Proofs.master_bft_quorum_and_time_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.master_bft_quorum_and_time_safe
/-- info: 'CometBftCodeCert.Proofs.master_light_merkle_evidence_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.master_light_merkle_evidence_safe
/-- info: 'CometBftCodeCert.Proofs.master_partset_and_bitarray_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.master_partset_and_bitarray_safe
/-- info: 'CometBftCodeCert.BugInjection.Historical.H1.h1_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H1.h1_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_single_clause' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_single_clause
/-- info: 'CometBftCodeCert.BugInjection.Historical.H3.h3_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H3.h3_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H4.h4_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H4.h4_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_negative_clause' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_negative_clause
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M1.m1_mutated_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M1.m1_mutated_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M2.m2_mutated_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M2.m2_mutated_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M3.m3_mutated_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M3.m3_mutated_violates_spec
