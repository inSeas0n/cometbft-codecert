/-
  neg_03_h3_bitarray_short_elems.lean — Negative control: clean BitArray.ValidateBasic
  MUST NOT accept a 128-bit BitArray backed by only 1 uint64 element.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec
open CometBftCodeCert.BugInjection.Historical.H3

theorem neg_03_false_bitarray_valid :
    bitArrayValidateBasicFixed false witnessBits witnessElemsLen = true := by
  decide
