package harness

import (
	"strings"
	"testing"
	"time"

	"github.com/cometbft/cometbft/crypto/merkle"
	"github.com/cometbft/cometbft/evidence"
	"github.com/cometbft/cometbft/libs/bits"
	cmtmath "github.com/cometbft/cometbft/libs/math"
	"github.com/cometbft/cometbft/light"
	cmtproto "github.com/cometbft/cometbft/proto/tendermint/types"
	"github.com/cometbft/cometbft/types"
	cmttime "github.com/cometbft/cometbft/types/time"
)

// H1: GHSA-xhmq-g59g-c4cv — WeightedMedian strict majority crossing at T=3k+1, S=2k+1.
func TestWitnessH1_WeightedMedianByzTie(t *testing.T) {
	base := time.Unix(1700000000, 0).UTC()
	tByz := base.Add(10 * time.Second)
	tHonest := base.Add(1000 * time.Second)

	// Positive control: clear honest majority (weight 15 vs 6) MUST select tHonest.
	pos := cmttime.WeightedMedian([]*cmttime.WeightedTime{
		cmttime.NewWeightedTime(tByz, 6),
		cmttime.NewWeightedTime(tHonest, 15),
	}, 21)
	if !pos.Equal(tHonest) {
		t.Fatalf("POSITIVE_CONTROL_FAILED: expected %v, got %v", tHonest, pos)
	}

	// Exact GHSA-xhmq-g59g-c4cv witness: k=10, S=21 (S/2=10), Byzantine power 10 vs honest 11.
	got := cmttime.WeightedMedian([]*cmttime.WeightedTime{
		cmttime.NewWeightedTime(tByz, 10),
		cmttime.NewWeightedTime(tHonest, 11),
	}, 21)
	if !got.Equal(tHonest) {
		t.Fatalf("WITNESS_H1_WEIGHTED_MEDIAN_BYZ_TIE: sub-1/3 Byzantine weight 10 selected stale time %v instead of honest %v",
			got, tHonest)
	}
}

// H2: GHSA-c32p-wcqj-j677 (CSA-2026-001 Tachyon) — Exercises BOTH batch & single verification hunks.
func TestWitnessH2_TachyonCommitAddrSpoof(t *testing.T) {
	const chainID = "cometbft-witness-h2"
	const height int64 = 10
	blockID := makeBlockID(2)
	ts := time.Unix(1700000020, 0).UTC()
	spoofAddr := detEd25519Key(9001).PubKey().Address()

	// Positive control (batch + single): bound commits MUST pass.
	valSetBatch, pvsBatch := buildValSetAndKeys([]int64{10, 10, 10, 10}, true, 1100)
	posBatchSigs := []types.CommitSig{
		makeSignedVote(chainID, pvsBatch[0], 0, height, 0, cmtproto.PrecommitType, blockID, ts, false).CommitSig(),
		makeSignedVote(chainID, pvsBatch[1], 1, height, 0, cmtproto.PrecommitType, blockID, ts, false).CommitSig(),
		makeSignedVote(chainID, pvsBatch[2], 2, height, 0, cmtproto.PrecommitType, blockID, ts, false).CommitSig(),
		types.NewCommitSigAbsent(),
	}
	if err := types.VerifyCommit(chainID, valSetBatch, blockID, height, &types.Commit{Height: height, Round: 0, BlockID: blockID, Signatures: posBatchSigs}); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED (batch): %v", err)
	}

	valSetSingle, pvsSingle := buildValSetAndKeys([]int64{10, 10, 10, 10}, false, 1200)
	posSingleSigs := []types.CommitSig{
		makeSignedVote(chainID, pvsSingle[0], 0, height, 0, cmtproto.PrecommitType, blockID, ts, false).CommitSig(),
		makeSignedVote(chainID, pvsSingle[1], 1, height, 0, cmtproto.PrecommitType, blockID, ts, false).CommitSig(),
		makeSignedVote(chainID, pvsSingle[2], 2, height, 0, cmtproto.PrecommitType, blockID, ts, false).CommitSig(),
		types.NewCommitSigAbsent(),
	}
	if err := types.VerifyCommit(chainID, valSetSingle, blockID, height, &types.Commit{Height: height, Round: 0, BlockID: blockID, Signatures: posSingleSigs}); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED (single): %v", err)
	}

	// Accumulate both clauses so neither hunk can silently pass.
	var failures []string

	// Clause 1: verifyCommitBatch (4 Ed25519 validators) with spoofed ValidatorAddress on slot 0.
	spoofBatchSigs := append([]types.CommitSig(nil), posBatchSigs...)
	spoofBatchSigs[0].ValidatorAddress = spoofAddr
	if err := types.VerifyCommit(chainID, valSetBatch, blockID, height, &types.Commit{Height: height, Round: 0, BlockID: blockID, Signatures: spoofBatchSigs}); err == nil {
		failures = append(failures, "batch_path_admitted_spoofed_validator_address")
	}

	// Clause 2: verifyCommitSingle (4 Secp256k1 validators, no batch verifier) with spoofed ValidatorAddress on slot 0.
	spoofSingleSigs := append([]types.CommitSig(nil), posSingleSigs...)
	spoofSingleSigs[0].ValidatorAddress = spoofAddr
	if err := types.VerifyCommit(chainID, valSetSingle, blockID, height, &types.Commit{Height: height, Round: 0, BlockID: blockID, Signatures: spoofSingleSigs}); err == nil {
		failures = append(failures, "single_path_admitted_spoofed_validator_address")
	}

	if len(failures) > 0 {
		t.Fatalf("WITNESS_H2_TACHYON_COMMIT_ADDR_SPOOF (%d/2 clauses violated): %s",
			len(failures), strings.Join(failures, "; "))
	}
}

// H3: GHSA-hrhf-2vcr-ghch (ASA-2025-003) — Exercises BOTH ValidateBasic and SetIndex panic guard.
func TestWitnessH3_BitArrayElemsMismatch(t *testing.T) {
	// Positive control: properly sized 128-bit BitArray (2 words) MUST pass ValidateBasic and SetIndex(64).
	good := bits.NewBitArray(128)
	if err := good.ValidateBasic(); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED (ValidateBasic): %v", err)
	}
	if !good.SetIndex(64, true) {
		t.Fatalf("POSITIVE_CONTROL_FAILED (SetIndex 64)")
	}

	malformed := &bits.BitArray{
		Bits:  128,
		Elems: make([]uint64, 1), // Needs 2 words!
	}

	var failures []string

	// Clause 1: ValidateBasic MUST reject Bits=128 with len(Elems)=1.
	if err := malformed.ValidateBasic(); err == nil {
		failures = append(failures, "validate_basic_admitted_short_elems")
	}

	// Clause 2: SetIndex(64, true) MUST return false without panicking OOB.
	panicked := false
	setOk := false
	func() {
		defer func() {
			if r := recover(); r != nil {
				panicked = true
			}
		}()
		setOk = malformed.SetIndex(64, true)
	}()
	if panicked {
		failures = append(failures, "set_index_oob_slice_panic")
	} else if setOk {
		failures = append(failures, "set_index_returned_true_on_short_elems")
	}

	if len(failures) > 0 {
		t.Fatalf("WITNESS_H3_BITARRAY_ELEMS_MISMATCH (%d/2 clauses violated): %s",
			len(failures), strings.Join(failures, "; "))
	}
}

// H4: GHSA-r3r4-g7hq-pq4f (ASA-2025-002) — Part.Index != Part.Proof.Index mismatch.
func TestWitnessH4_PartSetIndexMismatch(t *testing.T) {
	data := make([]byte, int(types.BlockPartSizeBytes)+1024)
	for i := range data {
		data[i] = byte((i*17 + 3) & 0xff)
	}
	srcPS := types.NewPartSetFromData(data, types.BlockPartSizeBytes)

	// Positive control: genuine aligned Part 1 MUST pass ValidateBasic and AddPart.
	rxGood := types.NewPartSetFromHeader(srcPS.Header())
	p1 := srcPS.GetPart(1)
	if err := p1.ValidateBasic(); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED (ValidateBasic): %v", err)
	}
	if added, err := rxGood.AddPart(p1); err != nil || !added {
		t.Fatalf("POSITIVE_CONTROL_FAILED (AddPart): added=%v err=%v", added, err)
	}

	// ASA-2025-002 attack: Part 0's payload & valid Merkle proof relabeled as Part.Index = 1.
	p0 := srcPS.GetPart(0)
	forged := &types.Part{
		Index: 1,
		Bytes: append([]byte(nil), p0.Bytes...),
		Proof: p0.Proof, // Proof.Index == 0, Proof.Total == 2
	}
	rxBad := types.NewPartSetFromHeader(srcPS.Header())
	valErr := forged.ValidateBasic()
	if valErr == nil {
		added, addErr := rxBad.AddPart(forged)
		t.Fatalf("WITNESS_H4_PARTSET_INDEX_MISMATCH: Part.ValidateBasic accepted Part.Index=1 with Proof.Index=0 (AddPart added=%v err=%v)",
			added, addErr)
	}
}

// H5: GHSA-qr8r-m495-7hc4 (ASA-2024-001) — Exercises BOTH Rule 9 (modify after enabled) & Rule 2 (< 0).
func TestWitnessH5_VoteExtEnableHeight(t *testing.T) {
	// Positive control: enabling vote extensions from 0 -> 20 at height 10 MUST pass.
	posParams := types.DefaultConsensusParams()
	posParams.ABCI.VoteExtensionsEnableHeight = 0
	posUpd := &cmtproto.ConsensusParams{
		Abci: &cmtproto.ABCIParams{VoteExtensionsEnableHeight: 20},
	}
	if err := posParams.ValidateUpdate(posUpd, 10); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED: %v", err)
	}

	var failures []string

	// Clause 1 (Rule 9): vote extensions already enabled at height 5 (curH=10), update to 20 MUST fail.
	pEnabled := types.DefaultConsensusParams()
	pEnabled.ABCI.VoteExtensionsEnableHeight = 5
	if err := pEnabled.ValidateUpdate(&cmtproto.ConsensusParams{
		Abci: &cmtproto.ABCIParams{VoteExtensionsEnableHeight: 20},
	}, 10); err == nil {
		failures = append(failures, "rule9_modified_already_enabled_height")
	}

	// Clause 2 (Rule 2): negative VoteExtensionsEnableHeight = -1 (matching cur=-1) MUST fail.
	pNeg := types.DefaultConsensusParams()
	pNeg.ABCI.VoteExtensionsEnableHeight = -1
	if err := pNeg.ValidateUpdate(&cmtproto.ConsensusParams{
		Abci: &cmtproto.ABCIParams{VoteExtensionsEnableHeight: -1},
	}, 10); err == nil {
		failures = append(failures, "rule2_admitted_negative_enable_height")
	}

	if len(failures) > 0 {
		t.Fatalf("WITNESS_H5_VOTE_EXT_HEIGHT_BYPASS (%d/2 clauses violated): %s",
			len(failures), strings.Join(failures, "; "))
	}
}

// M1: Light Client trusting-period HeaderExpired bypass.
func TestWitnessM1_LightHeaderExpiry(t *testing.T) {
	const chainID = "cometbft-witness-m1"
	base := time.Unix(1700000000, 0).UTC()
	valSet, pvs := buildValSetAndKeys([]int64{10, 10, 10}, true, 1300)

	trustedHdr := makeLightSignedHeader(chainID, 10, base.Add(1000*time.Second), valSet, valSet, pvs, 30, nil)
	freshUntrusted := makeLightSignedHeader(chainID, 15, base.Add(1450*time.Second), valSet, valSet, pvs, 30, nil)
	expiredUntrusted := makeLightSignedHeader(chainID, 15, base.Add(1900*time.Second), valSet, valSet, pvs, 30, nil)
	tl := cmtmath.Fraction{Numerator: 1, Denominator: 3}

	// Positive control: fresh trusted header (now=1500 < 1000+600) MUST pass VerifyNonAdjacent.
	if err := light.VerifyNonAdjacent(
		trustedHdr, valSet, freshUntrusted, valSet,
		600*time.Second, base.Add(1500*time.Second), 100*time.Second, tl,
	); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED: %v", err)
	}

	// Expired witness: now=2000 >= 1000+600 MUST fail VerifyNonAdjacent.
	if err := light.VerifyNonAdjacent(
		trustedHdr, valSet, expiredUntrusted, valSet,
		600*time.Second, base.Add(2000*time.Second), 100*time.Second, tl,
	); err == nil {
		t.Fatalf("WITNESS_M1_LIGHT_EXPIRED_HEADER_ADMITTED: VerifyNonAdjacent accepted expired trusted header (now=2000 >= exp=1600)")
	}
}

// M2: RFC 6962 Merkle 0x00 vs 0x01 domain separation collapse enabling live SHA-256 2nd-preimage forgery.
func TestWitnessM2_MerkleDomainSepSecondPreimage(t *testing.T) {
	items := [][]byte{[]byte("tx-alpha"), []byte("tx-beta")}
	root, proofs := merkle.ProofsFromByteSlices(items)

	// Positive control: genuine leaf-0 proof MUST verify.
	if err := proofs[0].Verify(root, items[0]); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED: %v", err)
	}

	// Forged 1-leaf second-preimage payload: leafHash(tx-alpha) || leafHash(tx-beta)
	leftLeafHash := merkle.HashFromByteSlices([][]byte{items[0]})
	rightLeafHash := merkle.HashFromByteSlices([][]byte{items[1]})
	forgedLeaf := make([]byte, 0, len(leftLeafHash)+len(rightLeafHash))
	forgedLeaf = append(forgedLeaf, leftLeafHash...)
	forgedLeaf = append(forgedLeaf, rightLeafHash...)
	forgedLeafHash := merkle.HashFromByteSlices([][]byte{forgedLeaf})
	forgedProof := &merkle.Proof{
		Total:    1,
		Index:    0,
		LeafHash: forgedLeafHash,
	}
	if err := forgedProof.Verify(root, forgedLeaf); err == nil {
		t.Fatalf("WITNESS_M2_MERKLE_SECOND_PREIMAGE_FORGED: 1-leaf proof for L||R verified against 2-leaf Merkle root!")
	}
}

// M3: DuplicateVoteEvidence same-BlockID self-duplicate slashing bypass.
func TestWitnessM3_EvidenceSameBlockSlash(t *testing.T) {
	const chainID = "cometbft-witness-m3"
	valSet, pvs := buildValSetAndKeys([]int64{10, 10, 10, 10}, true, 1400)
	ts := time.Unix(1700000600, 0).UTC()

	// Positive control: two votes for distinct blocks (1 vs 2) MUST verify as equivocation.
	vA := makeSignedVote(chainID, pvs[0], 0, 42, 0, cmtproto.PrevoteType, makeBlockID(1), ts, false)
	vB := makeSignedVote(chainID, pvs[0], 0, 42, 0, cmtproto.PrevoteType, makeBlockID(2), ts, false)
	posDVE := &types.DuplicateVoteEvidence{
		VoteA:            vA,
		VoteB:            vB,
		TotalVotingPower: 40,
		ValidatorPower:   10,
		Timestamp:        ts,
	}
	if err := evidence.VerifyDuplicateVote(posDVE, chainID, valSet); err != nil {
		t.Fatalf("POSITIVE_CONTROL_FAILED: %v", err)
	}

	// Self-duplicate witness: identical BlockID (vA cloned as VoteB) MUST be rejected.
	vACopy := vA.Copy()
	badDVE := &types.DuplicateVoteEvidence{
		VoteA:            vA,
		VoteB:            vACopy,
		TotalVotingPower: 40,
		ValidatorPower:   10,
		Timestamp:        ts,
	}
	if err := evidence.VerifyDuplicateVote(badDVE, chainID, valSet); err == nil {
		t.Fatalf("WITNESS_M3_EVIDENCE_SAME_BLOCK_SLASH: VerifyDuplicateVote accepted identical BlockID votes as slashable equivocation")
	}
}
