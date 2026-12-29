/-
  BugInjection.Historical.H3.Witness — GHSA-hrhf-2vcr-ghch (ASA-2025-003, HIGH).
  Pre-v0.38.19 `libs/bits/bit_array.go` omitted `ValidateBasic()` `Elems`-vs-`Bits`
  length checks and `i/64 >= len(bA.Elems)` bounds check in `setIndex`.
-/
import CometBftCodeCert.Spec.PartSetSpec

namespace CometBftCodeCert.BugInjection.Historical.H3

open CometBftCodeCert.Spec

/-- Reverted pre-v0.38.19 `ValidateBasic`: accepts mismatched `Bits` vs `len(Elems)`. -/
def bitArrayValidateBasicReverted (_isNil : Bool) (_bits _elemsLen : Nat) : Bool :=
  true

/-- Reverted pre-v0.38.19 `setIndex` guard: only checked `idx < bits`, risking OOB slice panic. -/
def bitArraySetIndexReverted (bits _elemsLen idx : Nat) : Bool :=
  decide (idx < bits)

/-- Malformed P2P BitArray: claims 128 bits (needs 2 uint64 words) but supplies only 1 word,
    followed by `SetIndex(64, true)` indexing `Elems[1]` out-of-bounds. -/
def witnessBits : Nat := 128
def witnessElemsLen : Nat := 1
def witnessIdx : Nat := 64

def positiveElemsLen : Nat := 2

end CometBftCodeCert.BugInjection.Historical.H3
