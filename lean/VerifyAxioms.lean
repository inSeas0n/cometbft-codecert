/-
  VerifyAxioms.lean — Exhaustive Pure-Init #guard_msgs Axiom Audit Across All Public Project Theorems.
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
/-- info: 'CometBftCodeCert.Proofs.h5_voteExtValidateUpdateFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h5_voteExtValidateUpdateFixed_sound
/-- info: 'CometBftCodeCert.Proofs.h5_rejects_modify_after_enabled' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h5_rejects_modify_after_enabled
/-- info: 'CometBftCodeCert.Proofs.h5_rejects_negative_update' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h5_rejects_negative_update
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
/-- info: 'CometBftCodeCert.Proofs.m1_headerNotExpired_implies_within_period' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m1_headerNotExpired_implies_within_period
/-- info: 'CometBftCodeCert.Proofs.m1_expired_header_rejected_adjacent' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m1_expired_header_rejected_adjacent
/-- info: 'CometBftCodeCert.Proofs.m1_expired_header_rejected_nonAdjacent' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m1_expired_header_rejected_nonAdjacent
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
/-- info: 'CometBftCodeCert.Proofs.m2_clean_domain_prefixes_distinct' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m2_clean_domain_prefixes_distinct
/-- info: 'CometBftCodeCert.Proofs.k1_merkleProofVerifyFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.k1_merkleProofVerifyFixed_sound
/-- info: 'CometBftCodeCert.Proofs.k1_rejects_negative_total' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.k1_rejects_negative_total
/-- info: 'CometBftCodeCert.Proofs.k1_rejects_negative_index' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.k1_rejects_negative_index
/-- info: 'CometBftCodeCert.Proofs.k1_rejects_oob_index' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.k1_rejects_oob_index
/-- info: 'CometBftCodeCert.Proofs.k1_rejects_excess_aunts' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.k1_rejects_excess_aunts
/-- info: 'CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_sound
/-- info: 'CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_rejects_same_block' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.m3_verifyDuplicateVoteFixed_rejects_same_block
/-- info: 'CometBftCodeCert.Proofs.e1_isEvidenceExpiredFixed_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.e1_isEvidenceExpiredFixed_sound
/-- info: 'CometBftCodeCert.Proofs.e1_evidenceFresh_when_blockAge_within_bound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.e1_evidenceFresh_when_blockAge_within_bound
/-- info: 'CometBftCodeCert.Proofs.e1_evidenceFresh_when_duration_within_bound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.e1_evidenceFresh_when_duration_within_bound
/-- info: 'CometBftCodeCert.Proofs.e1_dupVoteValidateBasic_implies_strict_order' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.e1_dupVoteValidateBasic_implies_strict_order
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
/-- info: 'CometBftCodeCert.Proofs.h4_partValidateBasic_rejects_oversized' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h4_partValidateBasic_rejects_oversized
/-- info: 'CometBftCodeCert.Proofs.h4_maxBlockPartsCount_exact' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.h4_maxBlockPartsCount_exact
/-- info: 'CometBftCodeCert.Proofs.master_bft_quorum_and_time_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.master_bft_quorum_and_time_safe
/-- info: 'CometBftCodeCert.Proofs.master_light_merkle_evidence_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.master_light_merkle_evidence_safe
/-- info: 'CometBftCodeCert.Proofs.master_partset_and_bitarray_safe' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.Proofs.master_partset_and_bitarray_safe
/-- info: 'CometBftCodeCert.BugInjection.Historical.H1.h1_clean_selects_honest_time' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H1.h1_clean_selects_honest_time
/-- info: 'CometBftCodeCert.BugInjection.Historical.H1.h1_clean_respects_honest_bound' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H1.h1_clean_respects_honest_bound
/-- info: 'CometBftCodeCert.BugInjection.Historical.H1.h1_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H1.h1_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H2.h2_clean_rejects_batch_spoof' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H2.h2_clean_rejects_batch_spoof
/-- info: 'CometBftCodeCert.BugInjection.Historical.H2.h2_clean_rejects_single_spoof' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H2.h2_clean_rejects_single_spoof
/-- info: 'CometBftCodeCert.BugInjection.Historical.H2.h2_clean_admits_positive' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H2.h2_clean_admits_positive
/-- info: 'CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_single_clause' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H2.h2_reverted_violates_single_clause
/-- info: 'CometBftCodeCert.BugInjection.Historical.H3.h3_clean_rejects_validate_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H3.h3_clean_rejects_validate_witness
/-- info: 'CometBftCodeCert.BugInjection.Historical.H3.h3_clean_rejects_setindex_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H3.h3_clean_rejects_setindex_witness
/-- info: 'CometBftCodeCert.BugInjection.Historical.H3.h3_clean_admits_positive' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H3.h3_clean_admits_positive
/-- info: 'CometBftCodeCert.BugInjection.Historical.H3.h3_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H3.h3_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H4.h4_clean_rejects_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H4.h4_clean_rejects_witness
/-- info: 'CometBftCodeCert.BugInjection.Historical.H4.h4_clean_admits_positive' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H4.h4_clean_admits_positive
/-- info: 'CometBftCodeCert.BugInjection.Historical.H4.h4_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H4.h4_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H5.h5_clean_rejects_modify_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H5.h5_clean_rejects_modify_witness
/-- info: 'CometBftCodeCert.BugInjection.Historical.H5.h5_clean_rejects_negative_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H5.h5_clean_rejects_negative_witness
/-- info: 'CometBftCodeCert.BugInjection.Historical.H5.h5_clean_admits_positive' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H5.h5_clean_admits_positive
/-- info: 'CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_negative_clause' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Historical.H5.h5_reverted_violates_negative_clause
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M1.m1_clean_rejects_expired_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M1.m1_clean_rejects_expired_witness
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M1.m1_clean_admits_positive' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M1.m1_clean_admits_positive
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M1.m1_mutated_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M1.m1_mutated_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M2.m2_clean_rejects_second_preimage_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M2.m2_clean_rejects_second_preimage_witness
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M2.m2_clean_domain_gate_true' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M2.m2_clean_domain_gate_true
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M2.m2_mutated_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M2.m2_mutated_violates_spec
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M3.m3_clean_rejects_same_block_witness' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M3.m3_clean_rejects_same_block_witness
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M3.m3_clean_admits_positive' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M3.m3_clean_admits_positive
/-- info: 'CometBftCodeCert.BugInjection.Mutants.M3.m3_mutated_violates_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in #print axioms CometBftCodeCert.BugInjection.Mutants.M3.m3_mutated_violates_spec
