/-
  BugInjection.Mutants.M2.Disproof — Machine-checked disproof that collapsing `innerPrefix`
  to `0x00` yields an exact leaf-to-internal preimage collision and violates Tier-1
  `MerkleDomainAndBoundsSafe`.
-/
import CometBftCodeCert.BugInjection.Mutants.M2.Witness
import CometBftCodeCert.BugInjection.Mutants.M2.NonVacuity

namespace CometBftCodeCert.BugInjection.Mutants.M2

open CometBftCodeCert.Spec

theorem m2_mutated_violates_spec :
    leafPreimage witnessForgedLeaf = innerPreimageMutated witnessLeftChild witnessRightChild ∧
    ¬ MerkleDomainAndBoundsSafe leafDomainPrefix innerDomainPrefixMutated 1 0 32 0 := by
  refine ⟨rfl, ?_⟩
  intro hsafe
  exact hsafe.1 rfl

end CometBftCodeCert.BugInjection.Mutants.M2
