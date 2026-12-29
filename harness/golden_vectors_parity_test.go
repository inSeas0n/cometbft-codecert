package harness

import (
	"crypto/sha256"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/cometbft/cometbft/crypto"
	"github.com/cometbft/cometbft/crypto/ed25519"
	"github.com/cometbft/cometbft/crypto/merkle"
	"github.com/cometbft/cometbft/crypto/secp256k1"
	"github.com/cometbft/cometbft/evidence"
	"github.com/cometbft/cometbft/libs/bits"
	cmtmath "github.com/cometbft/cometbft/libs/math"
	"github.com/cometbft/cometbft/light"
	cmtproto "github.com/cometbft/cometbft/proto/tendermint/types"
	cmtversion "github.com/cometbft/cometbft/proto/tendermint/version"
	"github.com/cometbft/cometbft/types"
	cmttime "github.com/cometbft/cometbft/types/time"
	"github.com/cometbft/cometbft/version"
)

type goldenFile struct {
	SchemaVersion string         `json:"schema_version"`
	Target        string         `json:"target"`
	TotalVectors  int            `json:"total_vectors"`
	Vectors       []goldenVector `json:"vectors"`
}

type goldenVector struct {
	ID          string          `json:"id"`
	CVE         string          `json:"cve"`
	Suite       string          `json:"suite"`
	Description string          `json:"description"`
	Params      json.RawMessage `json:"params"`
	LeanBit     int             `json:"lean_bit"`
}

type parityRow struct {
	ID      string `json:"id"`
	CVE     string `json:"cve"`
	Suite   string `json:"suite"`
	LeanBit int    `json:"lean_bit"`
	GoBit   int    `json:"go_bit"`
	Agreed  bool   `json:"agreed"`
}

type parityReport struct {
	TotalChecked int         `json:"total_checked"`
	Agreed       int         `json:"agreed"`
	Rows         []parityRow `json:"rows"`
}

func loadGoldenVectors(t *testing.T) goldenFile {
	t.Helper()
	p := os.Getenv("COMETBFT_GOLDEN_JSON")
	if p == "" {
		p = filepath.Join("..", "artifacts", "golden_vectors.json")
	}
	raw, err := os.ReadFile(p)
	if err != nil {
		t.Fatalf("read golden_vectors.json (%s): %v", p, err)
	}
	var gf goldenFile
	if err := json.Unmarshal(raw, &gf); err != nil {
		t.Fatalf("unmarshal golden_vectors.json: %v", err)
	}
	return gf
}

func detEd25519Key(seed uint32) crypto.PrivKey {
	h := sha256.Sum256([]byte(fmt.Sprintf("cometbft-codecert-ed25519-%d", seed)))
	return ed25519.GenPrivKeyFromSecret(h[:])
}

func detSecp256k1Key(seed uint32) crypto.PrivKey {
	h := sha256.Sum256([]byte(fmt.Sprintf("cometbft-codecert-secp256k1-%d", seed)))
	return secp256k1.GenPrivKeySecp256k1(h[:])
}

func makeBlockID(tag int) types.BlockID {
	if tag == 0 {
		return types.BlockID{}
	}
	// Deterministic hex-ordered hashes so tag 1 < tag 2 < tag 3 lexicographically in BlockID.Key()
	h := make([]byte, 32)
	h[0] = byte(tag)
	h[31] = byte(tag)
	ph := make([]byte, 32)
	ph[0] = byte(tag)
	ph[31] = 0x55
	return types.BlockID{
		Hash: h,
		PartSetHeader: types.PartSetHeader{
			Total: 1,
			Hash:  ph,
		},
	}
}

func makeSignedVote(
	chainID string,
	pv crypto.PrivKey,
	valIdx int32,
	height int64,
	round int32,
	msgType cmtproto.SignedMsgType,
	blockID types.BlockID,
	ts time.Time,
	corruptSig bool,
) *types.Vote {
	v := &types.Vote{
		Type:             msgType,
		Height:           height,
		Round:            round,
		BlockID:          blockID,
		Timestamp:        ts,
		ValidatorAddress: pv.PubKey().Address(),
		ValidatorIndex:   valIdx,
	}
	signBytes := types.VoteSignBytes(chainID, v.ToProto())
	sig, err := pv.Sign(signBytes)
	if err != nil {
		panic(fmt.Sprintf("sign vote: %v", err))
	}
	if corruptSig && len(sig) > 0 {
		sig[0] ^= 0xff
	}
	v.Signature = sig
	return v
}

func buildValSetAndKeys(powers []int64, useBatchKey bool, seedBase uint32) (*types.ValidatorSet, []crypto.PrivKey) {
	pvs := make([]crypto.PrivKey, len(powers))
	vals := make([]*types.Validator, len(powers))
	for i, pw := range powers {
		var pv crypto.PrivKey
		if useBatchKey {
			pv = detEd25519Key(seedBase + uint32(i))
		} else {
			pv = detSecp256k1Key(seedBase + uint32(i))
		}
		pvs[i] = pv
		vals[i] = types.NewValidator(pv.PubKey(), pw)
	}
	vs := types.NewValidatorSet(vals)
	// Align pvs to vs.Validators canonical sort order
	byAddr := make(map[string]crypto.PrivKey, len(pvs))
	for _, pv := range pvs {
		byAddr[string(pv.PubKey().Address())] = pv
	}
	orderedPvs := make([]crypto.PrivKey, len(vs.Validators))
	for i, val := range vs.Validators {
		orderedPvs[i] = byAddr[string(val.Address)]
	}
	return vs, orderedPvs
}

func makeLightSignedHeader(
	chainID string,
	height int64,
	headerTime time.Time,
	valSet *types.ValidatorSet,
	nextValSet *types.ValidatorSet,
	signers []crypto.PrivKey,
	signedPowerTarget int64,
	overrideValHash []byte,
) *types.SignedHeader {
	valHash := valSet.Hash()
	if overrideValHash != nil {
		valHash = overrideValHash
	}
	nextHash := valSet.Hash()
	if nextValSet != nil {
		nextHash = nextValSet.Hash()
	}
	zero32 := make([]byte, 32)
	hdr := &types.Header{
		Version:            cmtversion.Consensus{Block: version.BlockProtocol, App: 1},
		ChainID:            chainID,
		Height:             height,
		Time:               headerTime,
		LastBlockID:        makeBlockID(1),
		LastCommitHash:     zero32,
		DataHash:           zero32,
		ValidatorsHash:     valHash,
		NextValidatorsHash: nextHash,
		ConsensusHash:      zero32,
		AppHash:            zero32,
		LastResultsHash:    zero32,
		EvidenceHash:       zero32,
		ProposerAddress:    valSet.Validators[0].Address,
	}
	blockID := types.BlockID{
		Hash: hdr.Hash(),
		PartSetHeader: types.PartSetHeader{
			Total: 1,
			Hash:  sha256Hash([]byte(fmt.Sprintf("parts-%d", height))),
		},
	}
	sigs := make([]types.CommitSig, len(valSet.Validators))
	var acc int64
	for i, v := range valSet.Validators {
		if acc < signedPowerTarget {
			vote := makeSignedVote(chainID, signers[i], int32(i), height, 0, cmtproto.PrecommitType, blockID, headerTime, false)
			sigs[i] = vote.CommitSig()
			acc += v.VotingPower
		} else {
			sigs[i] = types.NewCommitSigAbsent()
		}
	}
	commit := &types.Commit{Height: height, Round: 0, BlockID: blockID, Signatures: sigs}
	return &types.SignedHeader{Header: hdr, Commit: commit}
}

func sha256Hash(b []byte) []byte {
	s := sha256.Sum256(b)
	return s[:]
}

func evalH1(t *testing.T, raw json.RawMessage) int {
	var p struct {
		Times          []int64 `json:"times"`
		Weights        []int64 `json:"weights"`
		TotalPower     int64   `json:"total_power"`
		MinHonestTime  int64   `json:"min_honest_time"`
		ExpectedMedian int64   `json:"expected_median"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("H1 params: %v", err)
	}
	base := time.Unix(1700000000, 0).UTC()
	wts := make([]*cmttime.WeightedTime, len(p.Times))
	for i := range p.Times {
		wts[i] = cmttime.NewWeightedTime(base.Add(time.Duration(p.Times[i])*time.Second), p.Weights[i])
	}
	got := cmttime.WeightedMedian(wts, p.TotalPower)
	gotSec := int64(got.Sub(base) / time.Second)
	if gotSec != p.ExpectedMedian {
		t.Fatalf("H1 WeightedMedian exact drift: got %d, expected %d", gotSec, p.ExpectedMedian)
	}
	if gotSec >= p.MinHonestTime {
		return 1
	}
	return 0
}

func evalH2(t *testing.T, raw json.RawMessage) int {
	var p struct {
		UseBatchKey bool     `json:"use_batch_key"`
		ValPowers   []int64  `json:"val_powers"`
		SigFlags    []string `json:"sig_flags"`
		SigAddrIdx  []int    `json:"sig_addr_idx"`
		SigValid    []int    `json:"sig_valid"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("H2 params: %v", err)
	}
	const chainID = "cometbft-codecert-h2"
	const height int64 = 10
	valSet, pvs := buildValSetAndKeys(p.ValPowers, p.UseBatchKey, 100)
	blockID := makeBlockID(2)
	ts := time.Unix(1700000010, 0).UTC()
	extraPV := detEd25519Key(9999)

	sigs := make([]types.CommitSig, len(p.SigFlags))
	for i, fl := range p.SigFlags {
		switch fl {
		case "absent":
			sigs[i] = types.NewCommitSigAbsent()
		case "commit", "nil":
			bid := blockID
			if fl == "nil" {
				bid = types.BlockID{}
			}
			corrupt := p.SigValid[i] == 0
			vote := makeSignedVote(chainID, pvs[i], int32(i), height, 0, cmtproto.PrecommitType, bid, ts, corrupt)
			cs := vote.CommitSig()
			targetIdx := p.SigAddrIdx[i]
			if targetIdx != i {
				if targetIdx >= 0 && targetIdx < len(valSet.Validators) {
					cs.ValidatorAddress = valSet.Validators[targetIdx].Address
				} else {
					cs.ValidatorAddress = extraPV.PubKey().Address()
				}
			}
			sigs[i] = cs
		default:
			t.Fatalf("H2 unknown flag: %s", fl)
		}
	}
	commit := &types.Commit{Height: height, Round: 0, BlockID: blockID, Signatures: sigs}
	err := types.VerifyCommit(chainID, valSet, blockID, height, commit)
	if err == nil {
		return 1
	}
	return 0
}

func evalH3(t *testing.T, raw json.RawMessage) int {
	var p struct {
		Op       string `json:"op"`
		IsNil    bool   `json:"is_nil"`
		Bits     int    `json:"bits"`
		ElemsLen int    `json:"elems_len"`
		SetIdx   int    `json:"set_idx"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("H3 params: %v", err)
	}
	var bA *bits.BitArray
	if !p.IsNil {
		bA = &bits.BitArray{
			Bits:  p.Bits,
			Elems: make([]uint64, p.ElemsLen),
		}
	}
	if p.Op == "validate" {
		if err := bA.ValidateBasic(); err == nil {
			return 1
		}
		return 0
	}
	panicked := false
	ok := false
	func() {
		defer func() {
			if r := recover(); r != nil {
				panicked = true
			}
		}()
		ok = bA.SetIndex(p.SetIdx, true)
	}()
	if panicked {
		t.Fatalf("H3 BitArray.SetIndex panicked on live clean build!")
	}
	if ok {
		return 1
	}
	return 0
}

func evalH4(t *testing.T, raw json.RawMessage) int {
	var p struct {
		PartIndex   uint32 `json:"part_index"`
		BytesLen    int    `json:"bytes_len"`
		ProofTotal  int64  `json:"proof_total"`
		ProofIndex  int64  `json:"proof_index"`
		PsTotal     uint32 `json:"ps_total"`
		TamperBytes bool   `json:"tamper_bytes"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("H4 params: %v", err)
	}
	psLen := int(types.BlockPartSizeBytes)
	// Build a genuine PartSet with proofTotal parts so the proof is cryptographically real
	totalForProof := int(p.ProofTotal)
	if totalForProof < 1 {
		totalForProof = 1
	}
	var dataLen int
	if int(p.ProofIndex) == totalForProof-1 && p.BytesLen <= psLen && p.BytesLen > 0 {
		dataLen = (totalForProof-1)*psLen + p.BytesLen
	} else {
		dataLen = (totalForProof-1)*psLen + 1024
	}
	data := make([]byte, dataLen)
	for i := range data {
		data[i] = byte((i*31 + 7) & 0xff)
	}
	srcPS := types.NewPartSetFromData(data, types.BlockPartSizeBytes)

	// Extract the part corresponding to ProofIndex so its Merkle proof genuinely verifies against srcPS.Hash()
	srcPart := srcPS.GetPart(int(p.ProofIndex))
	partBytes := append([]byte(nil), srcPart.Bytes...)
	if len(partBytes) != p.BytesLen {
		partBytes = make([]byte, p.BytesLen)
		copy(partBytes, srcPart.Bytes)
	}
	if p.TamperBytes && len(partBytes) > 0 {
		partBytes[0] ^= 0xff
	}
	part := &types.Part{
		Index: p.PartIndex,
		Bytes: partBytes,
		Proof: srcPart.Proof,
	}

	// Empty receiving PartSet matching psTotal & root hash
	rxPS := types.NewPartSetFromHeader(types.PartSetHeader{
		Total: p.PsTotal,
		Hash:  srcPS.Hash(),
	})

	if err := part.ValidateBasic(); err != nil {
		return 0
	}
	added, err := rxPS.AddPart(part)
	if err == nil && added {
		return 1
	}
	return 0
}

func evalH5(t *testing.T, raw json.RawMessage) int {
	var p struct {
		UpdAbciNil      bool  `json:"upd_abci_nil"`
		CurEnableHeight int64 `json:"cur_enable_height"`
		UpdEnableHeight int64 `json:"upd_enable_height"`
		ChainHeight     int64 `json:"chain_height"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("H5 params: %v", err)
	}
	params := types.DefaultConsensusParams()
	params.ABCI.VoteExtensionsEnableHeight = p.CurEnableHeight
	var upd *cmtproto.ConsensusParams
	if p.UpdAbciNil {
		upd = &cmtproto.ConsensusParams{Abci: nil}
	} else {
		upd = &cmtproto.ConsensusParams{
			Abci: &cmtproto.ABCIParams{
				VoteExtensionsEnableHeight: p.UpdEnableHeight,
			},
		}
	}
	if err := params.ValidateUpdate(upd, p.ChainHeight); err == nil {
		return 1
	}
	return 0
}

func evalQ1(t *testing.T, raw json.RawMessage) int {
	var p struct {
		SubKind     string  `json:"sub_kind"`
		TotalPower  int64   `json:"total_power"`
		BlockPower  int64   `json:"block_power"`
		Powers      []int64 `json:"powers"`
		IsNil       bool    `json:"is_nil"`
		ValIndex    int32   `json:"val_index"`
		AddrMatches bool    `json:"addr_matches"`
		Height      int64   `json:"height"`
		Round       int32   `json:"round"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("Q1 params: %v", err)
	}
	const chainID = "cometbft-codecert-q1"
	ts := time.Unix(1700000100, 0).UTC()

	switch p.SubKind {
	case "quorum":
		valSet, pvs := buildValSetAndKeys(p.Powers, true, 200)
		vs := types.NewVoteSet(chainID, 10, 0, cmtproto.PrevoteType, valSet)
		bid := makeBlockID(1)
		var acc int64
		for i, v := range valSet.Validators {
			if acc+v.VotingPower <= p.BlockPower {
				vote := makeSignedVote(chainID, pvs[i], int32(i), 10, 0, cmtproto.PrevoteType, bid, ts, false)
				if _, err := vs.AddVote(vote); err != nil {
					t.Fatalf("Q1 quorum AddVote: %v", err)
				}
				acc += v.VotingPower
			}
		}
		if vs.HasTwoThirdsMajority() {
			return 1
		}
		return 0

	case "max_power":
		vals := make([]*types.Validator, len(p.Powers))
		for i, pw := range p.Powers {
			pv := detEd25519Key(300 + uint32(i))
			vals[i] = types.NewValidator(pv.PubKey(), pw)
		}
		vs := &types.ValidatorSet{Validators: vals}
		if _, err := vs.TotalVotingPowerSafe(); err == nil {
			return 1
		}
		return 0

	case "add_vote":
		valSet, pvs := buildValSetAndKeys(p.Powers, true, 400)
		vs := types.NewVoteSet(chainID, 10, 0, cmtproto.PrevoteType, valSet)
		if p.IsNil {
			if _, err := vs.AddVote(nil); err == nil {
				return 1
			}
			return 0
		}
		signerIdx := int(p.ValIndex)
		if signerIdx < 0 || signerIdx >= len(pvs) {
			signerIdx = 0
		}
		vote := makeSignedVote(chainID, pvs[signerIdx], p.ValIndex, p.Height, p.Round, cmtproto.PrevoteType, makeBlockID(1), ts, false)
		if !p.AddrMatches {
			vote.ValidatorAddress = detEd25519Key(9998).PubKey().Address()
		}
		added, err := vs.AddVote(vote)
		if err == nil && added {
			return 1
		}
		return 0

	default:
		t.Fatalf("Q1 unknown sub_kind: %s", p.SubKind)
		return 0
	}
}

func evalM1(t *testing.T, raw json.RawMessage) int {
	var p struct {
		TrustedHeight      int64 `json:"trusted_height"`
		UntrustedHeight    int64 `json:"untrusted_height"`
		TrustedTime        int64 `json:"trusted_time"`
		TrustingPeriod     int64 `json:"trusting_period"`
		Now                int64 `json:"now"`
		MaxClockDrift      int64 `json:"max_clock_drift"`
		UntrustedTime      int64 `json:"untrusted_time"`
		ValHashMatches     bool  `json:"val_hash_matches"`
		NextValHashMatches bool  `json:"next_val_hash_matches"`
		UntrustedTotal     int64 `json:"untrusted_total"`
		UntrustedCommit    int64 `json:"untrusted_commit"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("M1 params: %v", err)
	}
	const chainID = "cometbft-codecert-m1"
	base := time.Unix(1700000000, 0).UTC()
	powers := []int64{p.UntrustedCommit, p.UntrustedTotal - p.UntrustedCommit}
	if powers[1] == 0 {
		powers = []int64{10, 10, p.UntrustedTotal - 20}
	}
	valSet, pvs := buildValSetAndKeys(powers, true, 500)
	otherSet, _ := buildValSetAndKeys([]int64{15, 15}, true, 550)

	trustedNext := valSet
	if !p.NextValHashMatches {
		trustedNext = otherSet
	}
	trustedHdr := makeLightSignedHeader(
		chainID, p.TrustedHeight, base.Add(time.Duration(p.TrustedTime)*time.Second),
		valSet, trustedNext, pvs, p.UntrustedTotal, nil,
	)
	var overrideVH []byte
	if !p.ValHashMatches {
		overrideVH = otherSet.Hash()
	}
	untrustedHdr := makeLightSignedHeader(
		chainID, p.UntrustedHeight, base.Add(time.Duration(p.UntrustedTime)*time.Second),
		valSet, valSet, pvs, p.UntrustedCommit, overrideVH,
	)

	err := light.VerifyAdjacent(
		trustedHdr,
		untrustedHdr,
		valSet,
		time.Duration(p.TrustingPeriod)*time.Second,
		base.Add(time.Duration(p.Now)*time.Second),
		time.Duration(p.MaxClockDrift)*time.Second,
	)
	if err == nil {
		return 1
	}
	return 0
}

func evalL1(t *testing.T, raw json.RawMessage) int {
	var p struct {
		SubKind         string `json:"sub_kind"`
		TrustedHeight   int64  `json:"trusted_height"`
		UntrustedHeight int64  `json:"untrusted_height"`
		TrustedTime     int64  `json:"trusted_time"`
		TrustingPeriod  int64  `json:"trusting_period"`
		Now             int64  `json:"now"`
		MaxClockDrift   int64  `json:"max_clock_drift"`
		UntrustedTime   int64  `json:"untrusted_time"`
		TrustNum        uint64 `json:"trust_num"`
		TrustDen        uint64 `json:"trust_den"`
		TrustedTotal    int64  `json:"trusted_total"`
		TrustedOverlap  int64  `json:"trusted_overlap"`
		UntrustedTotal  int64  `json:"untrusted_total"`
		UntrustedCommit int64  `json:"untrusted_commit"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("L1 params: %v", err)
	}
	tl := cmtmath.Fraction{Numerator: p.TrustNum, Denominator: p.TrustDen}
	if p.SubKind == "trust_level" {
		if err := light.ValidateTrustLevel(tl); err == nil {
			return 1
		}
		return 0
	}

	const chainID = "cometbft-codecert-l1"
	base := time.Unix(1700000000, 0).UTC()

	// Construct trusted validator set with exact overlap validator + remaining validators
	overlapPV := detEd25519Key(600)
	trustedRemPV := detEd25519Key(601)
	untrustedExtraPV := detEd25519Key(602)
	untrustedRemPV := detEd25519Key(603)

	trustedVals := []*types.Validator{
		types.NewValidator(overlapPV.PubKey(), p.TrustedOverlap),
	}
	if p.TrustedTotal > p.TrustedOverlap {
		trustedVals = append(trustedVals, types.NewValidator(trustedRemPV.PubKey(), p.TrustedTotal-p.TrustedOverlap))
	}
	trustedSet := types.NewValidatorSet(trustedVals)

	// Untrusted validator set includes overlapPV (so VerifyCommitLightTrusting sees exact TrustedOverlap!)
	// plus untrustedExtraPV to reach UntrustedCommit, plus untrustedRemPV for unsigned remainder.
	untrustedVals := []*types.Validator{
		types.NewValidator(overlapPV.PubKey(), p.TrustedOverlap),
	}
	extraCommit := p.UntrustedCommit - p.TrustedOverlap
	if extraCommit > 0 {
		untrustedVals = append(untrustedVals, types.NewValidator(untrustedExtraPV.PubKey(), extraCommit))
	}
	remUnsigned := p.UntrustedTotal - p.UntrustedCommit
	if remUnsigned > 0 {
		untrustedVals = append(untrustedVals, types.NewValidator(untrustedRemPV.PubKey(), remUnsigned))
	}
	untrustedSet := types.NewValidatorSet(untrustedVals)

	keyMap := map[string]crypto.PrivKey{
		string(overlapPV.PubKey().Address()):        overlapPV,
		string(trustedRemPV.PubKey().Address()):     trustedRemPV,
		string(untrustedExtraPV.PubKey().Address()): untrustedExtraPV,
		string(untrustedRemPV.PubKey().Address()):   untrustedRemPV,
	}
	trustedKeys := make([]crypto.PrivKey, len(trustedSet.Validators))
	for i, v := range trustedSet.Validators {
		trustedKeys[i] = keyMap[string(v.Address)]
	}
	trustedHdr := makeLightSignedHeader(
		chainID, p.TrustedHeight, base.Add(time.Duration(p.TrustedTime)*time.Second),
		trustedSet, trustedSet, trustedKeys, p.TrustedTotal, nil,
	)

	// Build untrusted header where ONLY overlapPV and untrustedExtraPV sign (exact TrustedOverlap & UntrustedCommit!)
	zero32 := make([]byte, 32)
	uTime := base.Add(time.Duration(p.UntrustedTime) * time.Second)
	uHdr := &types.Header{
		Version:            cmtversion.Consensus{Block: version.BlockProtocol, App: 1},
		ChainID:            chainID,
		Height:             p.UntrustedHeight,
		Time:               uTime,
		LastBlockID:        makeBlockID(1),
		LastCommitHash:     zero32,
		DataHash:           zero32,
		ValidatorsHash:     untrustedSet.Hash(),
		NextValidatorsHash: untrustedSet.Hash(),
		ConsensusHash:      zero32,
		AppHash:            zero32,
		LastResultsHash:    zero32,
		EvidenceHash:       zero32,
		ProposerAddress:    untrustedSet.Validators[0].Address,
	}
	uBlockID := types.BlockID{
		Hash: uHdr.Hash(),
		PartSetHeader: types.PartSetHeader{
			Total: 1,
			Hash:  sha256Hash([]byte(fmt.Sprintf("skip-parts-%d", p.UntrustedHeight))),
		},
	}
	uSigs := make([]types.CommitSig, len(untrustedSet.Validators))
	for i, v := range untrustedSet.Validators {
		addr := string(v.Address)
		if addr == string(overlapPV.PubKey().Address()) || addr == string(untrustedExtraPV.PubKey().Address()) {
			vote := makeSignedVote(chainID, keyMap[addr], int32(i), p.UntrustedHeight, 0, cmtproto.PrecommitType, uBlockID, uTime, false)
			uSigs[i] = vote.CommitSig()
		} else {
			uSigs[i] = types.NewCommitSigAbsent()
		}
	}
	untrustedHdr := &types.SignedHeader{
		Header: uHdr,
		Commit: &types.Commit{Height: p.UntrustedHeight, Round: 0, BlockID: uBlockID, Signatures: uSigs},
	}

	if err := light.ValidateTrustLevel(tl); err != nil {
		return 0
	}
	err := light.VerifyNonAdjacent(
		trustedHdr,
		trustedSet,
		untrustedHdr,
		untrustedSet,
		time.Duration(p.TrustingPeriod)*time.Second,
		base.Add(time.Duration(p.Now)*time.Second),
		time.Duration(p.MaxClockDrift)*time.Second,
		tl,
	)
	if err == nil {
		return 1
	}
	return 0
}

func splitPointGo(n int) int {
	k := 1
	for 2*k < n {
		k *= 2
	}
	return k
}

func evalM2(t *testing.T, raw json.RawMessage) int {
	var p struct {
		SubKind string `json:"sub_kind"`
		Total   int    `json:"total"`
		Index   int    `json:"index"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("M2 params: %v", err)
	}
	items := make([][]byte, p.Total)
	for i := 0; i < p.Total; i++ {
		items[i] = []byte(fmt.Sprintf("cometbft-merkle-leaf-%d", i))
	}
	root, proofs := merkle.ProofsFromByteSlices(items)

	switch p.SubKind {
	case "genuine":
		if err := proofs[p.Index].Verify(root, items[p.Index]); err == nil {
			return 1
		}
		return 0
	case "second_preimage":
		// Real RFC 6962 second-preimage attack: present L_root || R_root as a single forged leaf
		k := splitPointGo(p.Total)
		leftRoot := merkle.HashFromByteSlices(items[:k])
		rightRoot := merkle.HashFromByteSlices(items[k:])
		forgedLeaf := make([]byte, 0, len(leftRoot)+len(rightRoot))
		forgedLeaf = append(forgedLeaf, leftRoot...)
		forgedLeaf = append(forgedLeaf, rightRoot...)
		forgedLeafHash := merkle.HashFromByteSlices([][]byte{forgedLeaf})
		forgedProof := &merkle.Proof{
			Total:    1,
			Index:    0,
			LeafHash: forgedLeafHash,
			Aunts:    nil,
		}
		if err := forgedProof.Verify(root, forgedLeaf); err == nil {
			return 1
		}
		return 0
	case "tamper_leaf":
		badLeaf := append([]byte(nil), items[p.Index]...)
		badLeaf[0] ^= 0xff
		if err := proofs[p.Index].Verify(root, badLeaf); err == nil {
			return 1
		}
		return 0
	case "tamper_aunt":
		pr := proofs[p.Index]
		pr.Aunts[0][0] ^= 0xff
		if err := pr.Verify(root, items[p.Index]); err == nil {
			return 1
		}
		return 0
	case "tamper_root":
		badRoot := append([]byte(nil), root...)
		badRoot[0] ^= 0xff
		if err := proofs[p.Index].Verify(badRoot, items[p.Index]); err == nil {
			return 1
		}
		return 0
	default:
		t.Fatalf("M2 unknown sub_kind: %s", p.SubKind)
		return 0
	}
}

func evalK1(t *testing.T, raw json.RawMessage) int {
	var p struct {
		SubKind     string `json:"sub_kind"`
		TotalNeg    bool   `json:"total_neg"`
		IndexNeg    bool   `json:"index_neg"`
		Total       int64  `json:"total"`
		Index       int64  `json:"index"`
		LeafHashLen int    `json:"leaf_hash_len"`
		AuntLens    []int  `json:"aunt_lens"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("K1 params: %v", err)
	}
	if p.SubKind == "validate" {
		tot := p.Total
		if p.TotalNeg {
			tot = -tot
		}
		idx := p.Index
		if p.IndexNeg {
			idx = -idx
		}
		aunts := make([][]byte, len(p.AuntLens))
		for i, l := range p.AuntLens {
			aunts[i] = make([]byte, l)
		}
		sp := &merkle.Proof{
			Total:    tot,
			Index:    idx,
			LeafHash: make([]byte, p.LeafHashLen),
			Aunts:    aunts,
		}
		if err := sp.ValidateBasic(); err == nil {
			return 1
		}
		return 0
	}
	// verify
	if p.Total == 0 {
		leaf := []byte("leaf0")
		sp := &merkle.Proof{
			Total:    0,
			Index:    0,
			LeafHash: merkle.HashFromByteSlices([][]byte{leaf}),
		}
		if err := sp.Verify(merkle.HashFromByteSlices(nil), leaf); err == nil {
			return 1
		}
		return 0
	}
	items := make([][]byte, p.Total)
	for i := int64(0); i < p.Total; i++ {
		items[i] = []byte(fmt.Sprintf("k1-leaf-%d", i))
	}
	root, proofs := merkle.ProofsFromByteSlices(items)
	if p.Index >= p.Total {
		sp := *proofs[0]
		sp.Index = p.Index
		if err := sp.Verify(root, items[0]); err == nil {
			return 1
		}
		return 0
	}
	pr := proofs[p.Index]
	if err := pr.ValidateBasic(); err != nil {
		return 0
	}
	if err := pr.Verify(root, items[p.Index]); err == nil {
		return 1
	}
	return 0
}

func evalM3(t *testing.T, raw json.RawMessage) int {
	var p struct {
		ValInSet     bool  `json:"val_in_set"`
		HeightA      int64 `json:"height_a"`
		HeightB      int64 `json:"height_b"`
		RoundA       int32 `json:"round_a"`
		RoundB       int32 `json:"round_b"`
		TypeA        int32 `json:"type_a"`
		TypeB        int32 `json:"type_b"`
		AddrA        int   `json:"addr_a"`
		AddrB        int   `json:"addr_b"`
		BlockA       int   `json:"block_a"`
		BlockB       int   `json:"block_b"`
		EvValPower   int64 `json:"ev_val_power"`
		EvTotalPower int64 `json:"ev_total_power"`
		SigAValid    bool  `json:"sig_a_valid"`
		SigBValid    bool  `json:"sig_b_valid"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("M3 params: %v", err)
	}
	const chainID = "cometbft-codecert-m3"
	valSet, pvs := buildValSetAndKeys([]int64{10, 10, 10, 10}, true, 700)
	outsiderPV := detEd25519Key(799)
	ts := time.Unix(1700000500, 0).UTC()

	getPV := func(idx int) crypto.PrivKey {
		if !p.ValInSet || idx >= len(pvs) {
			return outsiderPV
		}
		return pvs[idx]
	}
	pvA := getPV(p.AddrA)
	pvB := getPV(p.AddrB)

	vA := makeSignedVote(chainID, pvA, int32(p.AddrA), p.HeightA, p.RoundA, cmtproto.SignedMsgType(p.TypeA), makeBlockID(p.BlockA), ts, !p.SigAValid)
	vB := makeSignedVote(chainID, pvB, int32(p.AddrB), p.HeightB, p.RoundB, cmtproto.SignedMsgType(p.TypeB), makeBlockID(p.BlockB), ts, !p.SigBValid)
	dve := &types.DuplicateVoteEvidence{
		VoteA:            vA,
		VoteB:            vB,
		TotalVotingPower: p.EvTotalPower,
		ValidatorPower:   p.EvValPower,
		Timestamp:        ts,
	}
	if err := evidence.VerifyDuplicateVote(dve, chainID, valSet); err == nil {
		return 1
	}
	return 0
}

func evalE1(t *testing.T, raw json.RawMessage) int {
	var p struct {
		SubKind      string `json:"sub_kind"`
		HeightNow    int64  `json:"height_now"`
		TimeNow      int64  `json:"time_now"`
		HeightEv     int64  `json:"height_ev"`
		TimeEv       int64  `json:"time_ev"`
		MaxAgeBlocks int64  `json:"max_age_blocks"`
		MaxAgeDur    int64  `json:"max_age_dur"`
		BlockA       int    `json:"block_a"`
		BlockB       int    `json:"block_b"`
	}
	if err := json.Unmarshal(raw, &p); err != nil {
		t.Fatalf("E1 params: %v", err)
	}
	base := time.Unix(1700000000, 0).UTC()
	if p.SubKind == "fresh" {
		ep := types.EvidenceParams{
			MaxAgeNumBlocks: p.MaxAgeBlocks,
			MaxAgeDuration:  time.Duration(p.MaxAgeDur) * time.Second,
		}
		expired := evidence.IsEvidenceExpired(
			p.HeightNow,
			base.Add(time.Duration(p.TimeNow)*time.Second),
			p.HeightEv,
			base.Add(time.Duration(p.TimeEv)*time.Second),
			ep,
		)
		if !expired {
			return 1
		}
		return 0
	}
	pv := detEd25519Key(800)
	vA := makeSignedVote("cometbft-e1", pv, 0, 10, 0, cmtproto.PrevoteType, makeBlockID(p.BlockA), base, false)
	vB := makeSignedVote("cometbft-e1", pv, 0, 10, 0, cmtproto.PrevoteType, makeBlockID(p.BlockB), base, false)
	dve := &types.DuplicateVoteEvidence{
		VoteA:            vA,
		VoteB:            vB,
		TotalVotingPower: 40,
		ValidatorPower:   10,
		Timestamp:        base,
	}
	if err := dve.ValidateBasic(); err == nil {
		return 1
	}
	return 0
}

func TestLayer1_GoldenVectorsParity(t *testing.T) {
	gf := loadGoldenVectors(t)
	if len(gf.Vectors) != gf.TotalVectors || gf.TotalVectors < 160 {
		t.Fatalf("unexpected golden vector count: len=%d total=%d", len(gf.Vectors), gf.TotalVectors)
	}

	rows := make([]parityRow, 0, len(gf.Vectors))
	agreed := 0
	for _, vec := range gf.Vectors {
		var goBit int
		switch vec.CVE {
		case "H1":
			goBit = evalH1(t, vec.Params)
		case "H2":
			goBit = evalH2(t, vec.Params)
		case "H3":
			goBit = evalH3(t, vec.Params)
		case "H4":
			goBit = evalH4(t, vec.Params)
		case "H5":
			goBit = evalH5(t, vec.Params)
		case "Q1":
			goBit = evalQ1(t, vec.Params)
		case "M1":
			goBit = evalM1(t, vec.Params)
		case "L1":
			goBit = evalL1(t, vec.Params)
		case "M2":
			goBit = evalM2(t, vec.Params)
		case "K1":
			goBit = evalK1(t, vec.Params)
		case "M3":
			goBit = evalM3(t, vec.Params)
		case "E1":
			goBit = evalE1(t, vec.Params)
		default:
			t.Fatalf("unhandled golden vector suite %s (%s)", vec.CVE, vec.ID)
		}
		ok := goBit == vec.LeanBit
		if ok {
			agreed++
		} else {
			t.Errorf("FAIL_PARITY_MISMATCH PARITY MISMATCH on %s (%s): lean_bit=%d go_bit=%d (%s)",
				vec.ID, vec.CVE, vec.LeanBit, goBit, vec.Description)
		}
		rows = append(rows, parityRow{
			ID:      vec.ID,
			CVE:     vec.CVE,
			Suite:   vec.Suite,
			LeanBit: vec.LeanBit,
			GoBit:   goBit,
			Agreed:  ok,
		})
	}

	if len(rows) != gf.TotalVectors {
		t.Fatalf("checked_vectors %d != total_vectors %d", len(rows), gf.TotalVectors)
	}

	if outPath := os.Getenv("COMETBFT_PARITY_REPORT"); outPath != "" {
		rep := parityReport{
			TotalChecked: len(rows),
			Agreed:       agreed,
			Rows:         rows,
		}
		b, err := json.MarshalIndent(rep, "", "  ")
		if err != nil {
			t.Fatalf("marshal parity report: %v", err)
		}
		if err := os.WriteFile(outPath, append(b, '\n'), 0o644); err != nil {
			t.Fatalf("write parity report %s: %v", outPath, err)
		}
	}
}
