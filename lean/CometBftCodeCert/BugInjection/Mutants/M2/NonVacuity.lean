/-
  BugInjection.Mutants.M2.NonVacuity — Clean v0.38.27 keeps `0x00 ≠ 0x01` preimages disjoint
  even on the exact `left ++ right` second-preimage payload.
-/
import CometBftCodeCert.BugInjection.Mutants.M2.Witness
import CometBftCodeCert.Proofs.MerkleProofs

namespace CometBftCodeCert.BugInjection.Mutants.M2

open CometBftCodeCert.Spec

theorem m2_clean_rejects_second_preimage_witness :
    leafPreimage witnessForgedLeaf ≠ innerPreimage witnessLeftChild witnessRightChild :=
  CometBftCodeCert.Proofs.m2_merkle_domain_separation_disjoint
    witnessForgedLeaf witnessLeftChild witnessRightChild

theorem m2_clean_domain_gate_true :
    merkleSecondPreimageRejected leafDomainPrefix innerDomainPrefix = true := rfl

end CometBftCodeCert.BugInjection.Mutants.M2
