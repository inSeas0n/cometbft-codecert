/-
  BugInjection.Mutants.M2.Witness — Targeted Cryptographic Mutant (`crypto/merkle/hash.go`).
  Collapsing RFC 6962 `innerPrefix = 0x01` to `0x00` destroys leaf/internal domain separation,
  making `leafPreimage (left ++ right) = innerPreimageMutated left right` identically and
  allowing a forged 1-leaf inclusion proof against a 2-leaf Merkle root.
-/
import CometBftCodeCert.Spec.MerkleSpec

namespace CometBftCodeCert.BugInjection.Mutants.M2

open CometBftCodeCert.Spec

def innerDomainPrefixMutated : Nat := 0

def innerPreimageMutated (left right : List Nat) : List Nat :=
  innerDomainPrefixMutated :: (left ++ right)

def witnessLeftChild : List Nat := [10, 20, 30, 40]
def witnessRightChild : List Nat := [50, 60, 70, 80]
def witnessForgedLeaf : List Nat := witnessLeftChild ++ witnessRightChild

end CometBftCodeCert.BugInjection.Mutants.M2
