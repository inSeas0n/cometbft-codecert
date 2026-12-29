/-
  CometBftCodeCert.Spec.PartSetSpec — Tier-2 Executable Models for CometBFT Block PartSet,
  Header Bounds (`types/part_set.go`, `types/params.go`, GHSA-r3r4-g7hq-pq4f / ASA-2025-002),
  and BitArray Length/Index Safety (`libs/bits/bit_array.go`, GHSA-hrhf-2vcr-ghch / ASA-2025-003).
  Zero `deriving Repr`/`BEq`, zero `partial`, 100% Pure-Init Lean 4.37.0.
-/
import CometBftCodeCert.Spec.SecuritySpec

namespace CometBftCodeCert.Spec

/-- Exact CometBFT block/part size constants (`types/params.go:16-23`). -/
def blockPartSizeBytes : Nat := 65536
def maxBlockSizeBytes : Nat := 104857600
def maxBlockPartsCount : Nat := 1601

-- =========================================================================
-- H3: BitArray Validation & Bounds (`libs/bits/bit_array.go`, ASA-2025-003)
-- =========================================================================

/-- Exact `numElements(bits) = (bits + 63) / 64` (`libs/bits/bit_array.go:518-520`). -/
def bitArrayNumElements (bits : Nat) : Nat :=
  (bits + 63) / 64

/-- Exact `BitArray.ValidateBasic` (`libs/bits/bit_array.go:507-516`). -/
def bitArrayValidateBasicFixed (isNil : Bool) (bits elemsLen : Nat) : Bool :=
  if isNil then true else decide (bitArrayNumElements bits = elemsLen)

/-- Exact `BitArray.setIndex` bounds guard (`libs/bits/bit_array.go:92-95`). -/
def bitArraySetIndexSafeFixed (bits elemsLen idx : Nat) : Bool :=
  decide (idx < bits) && decide (idx / 64 < elemsLen)

-- =========================================================================
-- H4: Block Part & PartSet Validation (`types/part_set.go`, ASA-2025-002)
-- =========================================================================

structure PartInput where
  partIndex : Nat
  bytesLen : Nat
  proofTotal : Nat
  proofIndex : Nat
  proofBasicValid : Bool
  psTotal : Nat
  alreadyPresent : Bool
  proofVerifiesRoot : Bool

/-- Exact `Part.ValidateBasic` (`types/part_set.go:45-59`) including
    GHSA-r3r4-g7hq-pq4f `int64(part.Index) != part.Proof.Index`. -/
def partValidateBasicFixed (p : PartInput) : Bool :=
  decide (p.bytesLen ≤ blockPartSizeBytes) &&
  (if decide (p.partIndex + 1 < p.proofTotal) then
     decide (p.bytesLen = blockPartSizeBytes)
   else
     true) &&
  decide (p.partIndex = p.proofIndex) &&
  p.proofBasicValid

/-- Exact `PartSet.AddPart` under its `ValidateBasic` contract (`types/part_set.go:296-326`). -/
def partSetAddAdmitFixed (p : PartInput) : Bool :=
  partValidateBasicFixed p &&
  decide (p.partIndex < p.psTotal) &&
  (!p.alreadyPresent) &&
  decide (p.proofTotal = p.psTotal) &&
  p.proofVerifiesRoot

/-- Upper bound check for `PartSetHeader.Total ≤ MaxBlockPartsCount` (`types/params.go:23`). -/
def partSetHeaderCountBounded (total : Nat) : Bool :=
  decide (0 < total) && decide (total ≤ maxBlockPartsCount)

end CometBftCodeCert.Spec
