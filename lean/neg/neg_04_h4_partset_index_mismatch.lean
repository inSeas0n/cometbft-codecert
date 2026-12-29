/-
  neg_04_h4_partset_index_mismatch.lean — Negative control: clean Part.ValidateBasic
  MUST NOT accept a block part where Part.Index ≠ Proof.Index.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Historical.H4

theorem neg_04_false_part_mismatch :
    partSetAddAdmitFixed witnessPartMismatch = true := by
  decide
