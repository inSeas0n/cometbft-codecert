/-
  CometBftCodeCert.Spec.MerkleSpec — Tier-2 Executable Models for CometBFT RFC 6962
  Merkle SimpleProof Domain Separation & Bounds (`crypto/merkle/hash.go`, `proof.go`, `tree.go`).
  Zero `deriving Repr`/`BEq`, zero `partial`, 100% Pure-Init Lean 4.37.0.
-/
import CometBftCodeCert.Spec.SecuritySpec

namespace CometBftCodeCert.Spec

/-- Exact RFC 6962 domain separation prefixes (`crypto/merkle/hash.go:11-12`). -/
def leafDomainPrefix : Nat := 0
def innerDomainPrefix : Nat := 1

/-- Exact `tmhash.Size = 32` (SHA-256) and `merkle.MaxAunts = 100` (`crypto/merkle/proof.go:16`). -/
def merkleHashSize : Nat := 32
def merkleMaxAunts : Nat := 100

/-- Domain-separated preimage for `leafHash(leaf) = SHA256(0x00 || leaf)`. -/
def leafPreimage (leaf : List Nat) : List Nat :=
  leafDomainPrefix :: leaf

/-- Domain-separated preimage for `innerHash(left, right) = SHA256(0x01 || left || right)`. -/
def innerPreimage (left right : List Nat) : List Nat :=
  innerDomainPrefix :: (left ++ right)

/-- Structural fuel-bounded largest power of 2 strictly less than `n`
    (matches `getSplitPoint` in `crypto/merkle/tree.go:100-112` for all `2 ≤ n`). -/
def largestPow2LtAux : Nat → Nat → Nat → Nat
  | 0, acc, _ => acc
  | fuel + 1, acc, n =>
      if decide (2 * acc < n) then largestPow2LtAux fuel (2 * acc) n
      else acc

def merkleSplitPoint (n : Nat) : Nat :=
  largestPow2LtAux n 1 n

/-- Expected aunt count matching `computeHashFromAunts` (`crypto/merkle/proof.go:167-196`). -/
def expectedAuntDepthAux : Nat → Nat → Nat → Option Nat
  | 0, _, _ => none
  | fuel + 1, index, total =>
      if decide (total = 0) || decide (total ≤ index) then
        none
      else if decide (total = 1) then
        some 0
      else
        let k := merkleSplitPoint total
        if decide (index < k) then
          match expectedAuntDepthAux fuel index k with
          | none => none
          | some d => some (d + 1)
        else
          match expectedAuntDepthAux fuel (index - k) (total - k) with
          | none => none
          | some d => some (d + 1)

def expectedAuntDepth (index total : Nat) : Option Nat :=
  expectedAuntDepthAux total index total

def allLensEq (target : Nat) : List Nat → Bool
  | [] => true
  | x :: xs => decide (x = target) && allLensEq target xs

structure MerkleProofInput where
  totalNeg : Bool
  indexNeg : Bool
  total : Nat
  index : Nat
  leafHashLen : Nat
  auntLens : List Nat
  leafHashMatches : Bool
  rootHashMatches : Bool

/-- Matches `Proof.ValidateBasic` (`crypto/merkle/proof.go:114-134`). -/
def merkleProofValidateBasicFixed (p : MerkleProofInput) : Bool :=
  (!p.totalNeg) &&
  (!p.indexNeg) &&
  decide (p.leafHashLen = merkleHashSize) &&
  decide (p.auntLens.length ≤ merkleMaxAunts) &&
  allLensEq merkleHashSize p.auntLens

/-- Matches `Proof.ValidateBasic` + `Proof.Verify` (`crypto/merkle/proof.go:53-76`, `167-196`). -/
def merkleProofVerifyFixed (p : MerkleProofInput) : Bool :=
  merkleProofValidateBasicFixed p &&
  decide (0 < p.total) &&
  decide (p.index < p.total) &&
  p.leafHashMatches &&
  (match expectedAuntDepth p.index p.total with
   | none => false
   | some d => decide (p.auntLens.length = d)) &&
  p.rootHashMatches

/-- Explicit domain-separation second-preimage check (M2):
    a 1-leaf forged proof presenting `left || right` against a 2-leaf internal root
    can only match if `leafTag = innerTag`. -/
def merkleSecondPreimageRejected (leafTag innerTag : Nat) : Bool :=
  decide (leafTag ≠ innerTag)

end CometBftCodeCert.Spec
