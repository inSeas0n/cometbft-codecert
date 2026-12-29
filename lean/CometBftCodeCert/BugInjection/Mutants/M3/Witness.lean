/-
  BugInjection.Mutants.M3.Witness — Targeted Evidence Slashing Mutant (`evidence/verify.go`).
  Removing `if e.VoteA.BlockID.Equals(e.VoteB.BlockID)` in `VerifyDuplicateVote` lets an
  adversary slash an honest validator by submitting two copies of the exact same signed vote.
-/
import CometBftCodeCert.Spec.EvidenceSpec

namespace CometBftCodeCert.BugInjection.Mutants.M3

open CometBftCodeCert.Spec

def verifyDuplicateVoteMutated (e : DupVoteInput) : Bool :=
  e.validatorInSet &&
  decide (e.heightA = e.heightB) &&
  decide (e.roundA = e.roundB) &&
  decide (e.typeA = e.typeB) &&
  decide (e.addrA = e.addrB) &&
  e.pubkeyMatchesAddr &&
  decide (e.evValPower = e.valPower) &&
  decide (e.evTotalPower = e.valSetTotalPower) &&
  e.sigAValid &&
  e.sigBValid

/-- Same-block self-duplicate witness: valid honest vote cloned into both `VoteA` and `VoteB`. -/
def witnessSelfDuplicate : DupVoteInput := {
  validatorInSet := true
  heightA := 42
  heightB := 42
  roundA := 0
  roundB := 0
  typeA := 1
  typeB := 1
  addrA := 701
  addrB := 701
  blockIdA := 5001
  blockIdB := 5001
  pubkeyMatchesAddr := true
  evValPower := 10
  valPower := 10
  evTotalPower := 40
  valSetTotalPower := 40
  sigAValid := true
  sigBValid := true
}

def positiveEquivocation : DupVoteInput := {
  validatorInSet := true
  heightA := 42
  heightB := 42
  roundA := 0
  roundB := 0
  typeA := 1
  typeB := 1
  addrA := 701
  addrB := 701
  blockIdA := 5001
  blockIdB := 5002
  pubkeyMatchesAddr := true
  evValPower := 10
  valPower := 10
  evTotalPower := 40
  valSetTotalPower := 40
  sigAValid := true
  sigBValid := true
}

end CometBftCodeCert.BugInjection.Mutants.M3
