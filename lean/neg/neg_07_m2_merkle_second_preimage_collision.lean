/-
  neg_07_m2_merkle_second_preimage_collision.lean — Negative control: clean RFC 6962
  leaf (0x00) and inner (0x01) preimages MUST NOT collide on `left ++ right`.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Mutants.M2

theorem neg_07_false_merkle_preimage_eq :
    leafPreimage witnessForgedLeaf = innerPreimage witnessLeftChild witnessRightChild := by
  decide
