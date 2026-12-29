/-
  BugInjection.Historical.H4.Witness — GHSA-r3r4-g7hq-pq4f (ASA-2025-002, HIGH).
  Pre-v0.38.17 `types/part_set.go:Part.ValidateBasic` did not check
  `int64(part.Index) == part.Proof.Index`, allowing a peer to install Part 0's payload
  and Merkle proof into PartSet slot 1, corrupting the block and stalling consensus.
-/
import CometBftCodeCert.Spec.PartSetSpec

namespace CometBftCodeCert.BugInjection.Historical.H4

open CometBftCodeCert.Spec

/-- Reverted pre-v0.38.17 `Part.ValidateBasic` omitting `partIndex = proofIndex`. -/
def partValidateBasicReverted (p : PartInput) : Bool :=
  decide (p.bytesLen ≤ blockPartSizeBytes) &&
  (if decide (p.partIndex + 1 < p.proofTotal) then
     decide (p.bytesLen = blockPartSizeBytes)
   else
     true) &&
  p.proofBasicValid

def partSetAddAdmitReverted (p : PartInput) : Bool :=
  partValidateBasicReverted p &&
  decide (p.partIndex < p.psTotal) &&
  (!p.alreadyPresent) &&
  decide (p.proofTotal = p.psTotal) &&
  p.proofVerifiesRoot

/-- Witness: 2-part block where part carries `partIndex = 1` but valid Merkle proof for
    `proofIndex = 0` (`bytesLen = 65536`, verifies against PartSet root). -/
def witnessPartMismatch : PartInput := {
  partIndex := 1
  bytesLen := 65536
  proofTotal := 2
  proofIndex := 0
  proofBasicValid := true
  psTotal := 2
  alreadyPresent := false
  proofVerifiesRoot := true
}

def positivePartAligned : PartInput := {
  partIndex := 1
  bytesLen := 1024
  proofTotal := 2
  proofIndex := 1
  proofBasicValid := true
  psTotal := 2
  alreadyPresent := false
  proofVerifiesRoot := true
}

end CometBftCodeCert.BugInjection.Historical.H4
