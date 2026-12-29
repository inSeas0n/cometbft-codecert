/-
  EmitGoldenVectors.lean — Deterministic Executable Golden-Vector Generator (168 rows:
  14 vectors each across 12 suites covering all 5 CometBFT v0.38.27 modules:
  H1, H2, H3, H4, H5, Q1, M1, L1, M2, K1, M3, E1).
  Supports default write to `../artifacts/golden_vectors.json` and `--stdout` flag for CI diff.
-/
import CometBftCodeCert

open CometBftCodeCert.Spec

private def b2i (b : Bool) : Nat := if b then 1 else 0
private def q (s : String) : String := "\"" ++ s ++ "\""
private def jstr (k v : String) : String := q k ++ ": " ++ q v
private def jnat (k : String) (v : Nat) : String := q k ++ ": " ++ toString v
private def jint (k : String) (v : Int) : String := q k ++ ": " ++ toString v
private def jbool (k : String) (v : Bool) : String := q k ++ ": " ++ (if v then "true" else "false")
private def jnats (k : String) (xs : List Nat) : String :=
  q k ++ ": [" ++ String.intercalate ", " (xs.map toString) ++ "]"
private def jstrs (k : String) (xs : List String) : String :=
  q k ++ ": [" ++ String.intercalate ", " (xs.map q) ++ "]"
private def jobj (fields : List String) : String :=
  "{" ++ String.intercalate ", " fields ++ "}"

private def mkRow (id cve suite desc paramsJson : String) (leanBit : Bool) : String :=
  "    {\n" ++
  "      " ++ jstr "id" id ++ ",\n" ++
  "      " ++ jstr "cve" cve ++ ",\n" ++
  "      " ++ jstr "suite" suite ++ ",\n" ++
  "      " ++ jstr "description" desc ++ ",\n" ++
  "      " ++ q "params" ++ ": " ++ paramsJson ++ ",\n" ++
  "      " ++ jnat "lean_bit" (b2i leanBit) ++ "\n" ++
  "    }"

-- Suite 1: H1 — BFT WeightedMedian Strict Majority (14 vectors: 7 accept, 7 reject)
private def h1Rows : List String :=
  let cases : List (String × String × List WeightedTimeEntry × Nat × Nat) := [
    ("H1-01", "GHSA-xhmq boundary k=10: S=21, byz(10)@10 vs honest(11)@1000 selects 1000 >= 1000", [⟨10, 10⟩, ⟨1000, 11⟩], 21, 1000),
    ("H1-02", "GHSA-xhmq boundary k=1: S=3, byz(1)@100 vs honest(2)@500 selects 500 >= 500", [⟨100, 1⟩, ⟨500, 2⟩], 3, 500),
    ("H1-03", "GHSA-xhmq boundary k=33: S=67, byz(33)@5 vs honest(34)@900 selects 900 >= 900", [⟨5, 33⟩, ⟨900, 34⟩], 67, 900),
    ("H1-04", "even totalPower S=20: byz(10)@50 vs honest(10)@800 selects 800 >= 800", [⟨50, 10⟩, ⟨800, 10⟩], 20, 800),
    ("H1-05", "unsorted 3-entry input: honest median 600 >= 500", [⟨900, 6⟩, ⟨100, 5⟩, ⟨600, 10⟩], 21, 500),
    ("H1-06", "two Byzantine prefixes totaling 10 <= 21/2 skipped to honest 1200 >= 1200", [⟨10, 4⟩, ⟨20, 6⟩, ⟨1200, 11⟩], 21, 1200),
    ("H1-07", "strictly > 1/2 honest at 700 with weight 12 in S=21 selects 700 >= 700", [⟨100, 9⟩, ⟨700, 12⟩], 21, 700),
    ("H1-08", "majority stale weight 11 > 21/2 at 10 fails bound 1000", [⟨10, 11⟩, ⟨1000, 10⟩], 21, 1000),
    ("H1-09", "all entries below bound 500 fails bound 500", [⟨100, 10⟩, ⟨400, 11⟩], 21, 500),
    ("H1-10", "middle timestamp 450 selected fails bound 600", [⟨100, 5⟩, ⟨450, 7⟩, ⟨900, 9⟩], 21, 600),
    ("H1-11", "S=3 majority weight 2 at 100 fails bound 500", [⟨100, 2⟩, ⟨500, 1⟩], 3, 500),
    ("H1-12", "S=20 weight 11 > 10 at 50 fails bound 800", [⟨50, 11⟩, ⟨800, 9⟩], 20, 800),
    ("H1-13", "single entry time 250 fails bound 251", [⟨250, 10⟩], 10, 251),
    ("H1-14", "unsorted 3-entry median 300 fails bound 301", [⟨900, 4⟩, ⟨300, 7⟩, ⟨50, 6⟩], 17, 301)
  ]
  cases.map fun (id, desc, entries, tot, bound) =>
    let ts := entries.map (fun e => e.time)
    let ws := entries.map (fun e => e.weight)
    let p := jobj [
      jnats "times" ts,
      jnats "weights" ws,
      jnat "total_power" tot,
      jnat "min_honest_time" bound,
      jnat "expected_median" (weightedMedianFixed entries tot)
    ]
    mkRow id "H1" "bft_weighted_median" desc p (weightedMedianRespectsHonestBound entries tot bound)

-- Suite 2: H2 — Commit ValidatorAddress Binding (Tachyon, 14 vectors: 7 accept, 7 reject)
private def flagStr : BlockIdFlag → String
  | .absent => "absent"
  | .commit => "commit"
  | .nilVote => "nil"

private def h2Rows : List String :=
  let v4 : List ValSlot := [⟨0, 10⟩, ⟨1, 10⟩, ⟨2, 10⟩, ⟨3, 10⟩]
  let v1 : List ValSlot := [⟨0, 10⟩]
  let v3 : List ValSlot := [⟨0, 10⟩, ⟨1, 10⟩, ⟨2, 10⟩]
  let cases : List (String × String × Bool × List ValSlot × List CommitSigSlot) := [
    ("H2-01", "batch 4-val valid 3/4 bound commit admitted", true, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩, ⟨.absent, 0, false⟩]),
    ("H2-02", "batch 4-val valid 4/4 bound commit admitted", true, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩, ⟨.commit, 3, true⟩]),
    ("H2-03", "batch 4-val valid 3 commit + 1 bound nil vote admitted", true, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩, ⟨.nilVote, 3, true⟩]),
    ("H2-04", "single 1-val valid bound commit admitted", false, v1, [⟨.commit, 0, true⟩]),
    ("H2-05", "single-mode 4-val (secp256k1) valid 3/4 bound commit admitted", false, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩, ⟨.absent, 0, false⟩]),
    ("H2-06", "batch 3-val 3/3 bound commit admitted", true, v3, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩]),
    ("H2-07", "single-mode 3-val 3/3 bound commit admitted", false, v3, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩]),
    ("H2-08", "GHSA-c32p batch 4-val spoofed slot-0 ValidatorAddress rejected", true, v4, [⟨.commit, 3, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩, ⟨.absent, 0, false⟩]),
    ("H2-09", "GHSA-c32p single 1-val spoofed ValidatorAddress rejected", false, v1, [⟨.commit, 9, true⟩]),
    ("H2-10", "GHSA-c32p single-mode 4-val spoofed slot-2 ValidatorAddress rejected", false, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 0, true⟩, ⟨.absent, 0, false⟩]),
    ("H2-11", "GHSA-c32p batch 4-val spoofed nil-vote ValidatorAddress rejected", true, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.commit, 2, true⟩, ⟨.nilVote, 0, true⟩]),
    ("H2-12", "batch 4-val insufficient 2/4 voting power rejected", true, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, true⟩, ⟨.absent, 0, false⟩, ⟨.absent, 0, false⟩]),
    ("H2-13", "batch 4-val invalid signature on slot 1 rejected", true, v4, [⟨.commit, 0, true⟩, ⟨.commit, 1, false⟩, ⟨.commit, 2, true⟩, ⟨.commit, 3, true⟩]),
    ("H2-14", "single 1-val absent vote insufficient voting power rejected", false, v1, [⟨.absent, 0, false⟩])
  ]
  cases.map fun (id, desc, useBatch, vals, sigs) =>
    let p := jobj [
      jbool "use_batch_key" useBatch,
      jnats "val_powers" (vals.map (fun v => v.power)),
      jstrs "sig_flags" (sigs.map (fun s => flagStr s.flag)),
      jnats "sig_addr_idx" (sigs.map (fun s => s.addr)),
      jnats "sig_valid" (sigs.map (fun s => b2i s.sigValid))
    ]
    mkRow id "H2" "commit_addr_binding" desc p (verifyCommitFixed vals sigs)

-- Suite 3: H3 — BitArray ValidateBasic & SetIndex Bounds (14 vectors: 7 accept, 7 reject)
private def h3Rows : List String :=
  let cases : List (String × String × String × Bool × Nat × Nat × Nat) := [
    ("H3-01", "nil BitArray ValidateBasic admitted", "validate", true, 0, 0, 0),
    ("H3-02", "0-bit 0-elem BitArray ValidateBasic admitted", "validate", false, 0, 0, 0),
    ("H3-03", "1-bit 1-elem BitArray ValidateBasic admitted", "validate", false, 1, 1, 0),
    ("H3-04", "64-bit 1-elem boundary BitArray ValidateBasic admitted", "validate", false, 64, 1, 0),
    ("H3-05", "65-bit 2-elem boundary BitArray ValidateBasic admitted", "validate", false, 65, 2, 0),
    ("H3-06", "128-bit 2-elem BitArray SetIndex(64) admitted", "set_index", false, 128, 2, 64),
    ("H3-07", "128-bit 2-elem BitArray SetIndex(127) admitted", "set_index", false, 128, 2, 127),
    ("H3-08", "GHSA-hrhf 128-bit 1-elem malformed BitArray ValidateBasic rejected", "validate", false, 128, 1, 0),
    ("H3-09", "GHSA-hrhf 65-bit 1-elem short BitArray ValidateBasic rejected", "validate", false, 65, 1, 0),
    ("H3-10", "GHSA-hrhf 64-bit 2-elem over-allocated BitArray ValidateBasic rejected", "validate", false, 64, 2, 0),
    ("H3-11", "GHSA-hrhf 1-bit 0-elem empty-elems BitArray ValidateBasic rejected", "validate", false, 1, 0, 0),
    ("H3-12", "GHSA-hrhf 128-bit 1-elem SetIndex(64) safely returns false", "set_index", false, 128, 1, 64),
    ("H3-13", "GHSA-hrhf 128-bit 0-elem SetIndex(0) safely returns false", "set_index", false, 128, 0, 0),
    ("H3-14", "128-bit 2-elem SetIndex(128) out-of-bits returns false", "set_index", false, 128, 2, 128)
  ]
  cases.map fun (id, desc, op, isNil, bits, elemsLen, idx) =>
    let bit :=
      if op == "validate" then bitArrayValidateBasicFixed isNil bits elemsLen
      else bitArraySetIndexSafeFixed bits elemsLen idx
    let p := jobj [
      jstr "op" op,
      jbool "is_nil" isNil,
      jnat "bits" bits,
      jnat "elems_len" elemsLen,
      jnat "set_idx" idx
    ]
    mkRow id "H3" "bitarray_bounds" desc p bit

-- Suite 4: H4 — Block Part & PartSet Index/Size Bounds (14 vectors: 7 accept, 7 reject)
private def h4Rows : List String :=
  let cases : List (String × String × PartInput) := [
    ("H4-01", "valid inner part 0 of 2 (65536B) admitted", ⟨0, 65536, 2, 0, true, 2, false, true⟩),
    ("H4-02", "valid final part 1 of 2 (1024B) admitted", ⟨1, 1024, 2, 1, true, 2, false, true⟩),
    ("H4-03", "valid single-part block 0 of 1 (512B) admitted", ⟨0, 512, 1, 0, true, 1, false, true⟩),
    ("H4-04", "valid exact 65536B final part 1 of 2 admitted", ⟨1, 65536, 2, 1, true, 2, false, true⟩),
    ("H4-05", "valid inner part 0 of 3 (65536B) admitted", ⟨0, 65536, 3, 0, true, 3, false, true⟩),
    ("H4-06", "valid inner part 1 of 3 (65536B) admitted", ⟨1, 65536, 3, 1, true, 3, false, true⟩),
    ("H4-07", "valid final part 2 of 3 (100B) admitted", ⟨2, 100, 3, 2, true, 3, false, true⟩),
    ("H4-08", "GHSA-r3r4 Part.Index=1 with Proof.Index=0 mismatch rejected", ⟨1, 65536, 2, 0, true, 2, false, true⟩),
    ("H4-09", "GHSA-r3r4 Part.Index=0 with Proof.Index=1 mismatch rejected", ⟨0, 65536, 2, 1, true, 2, false, true⟩),
    ("H4-10", "oversized part bytes 65537 > 65536 rejected", ⟨0, 65537, 1, 0, true, 1, false, true⟩),
    ("H4-11", "short inner part 0 of 2 (1024B != 65536B) rejected", ⟨0, 1024, 2, 0, true, 2, false, true⟩),
    ("H4-12", "part index == psTotal out-of-bounds rejected", ⟨2, 1024, 3, 2, true, 2, false, true⟩),
    ("H4-13", "proof total mismatch (proofTotal=3 != psTotal=2) rejected", ⟨1, 1024, 3, 1, true, 2, false, true⟩),
    ("H4-14", "forged bytes failing Merkle root verification rejected", ⟨1, 1024, 2, 1, true, 2, false, false⟩)
  ]
  cases.map fun (id, desc, pi) =>
    let p := jobj [
      jnat "part_index" pi.partIndex,
      jnat "bytes_len" pi.bytesLen,
      jnat "proof_total" pi.proofTotal,
      jnat "proof_index" pi.proofIndex,
      jnat "ps_total" pi.psTotal,
      jbool "tamper_bytes" (!pi.proofVerifiesRoot)
    ]
    mkRow id "H4" "partset_index_bounds" desc p (partSetAddAdmitFixed pi)

-- Suite 5: H5 — VoteExtensionsEnableHeight ValidateUpdate (14 vectors: 7 accept, 7 reject)
private def shToInt : SignedHeight → Int
  | .neg m => -(Int.ofNat (m + 1))
  | .nonneg v => Int.ofNat v

private def h5Rows : List String :=
  let cases : List (String × String × Bool × SignedHeight × SignedHeight × Nat) := [
    ("H5-01", "rule 1: nil Abci update admitted", true, .nonneg 5, .nonneg 0, 10),
    ("H5-02", "rule 3: disabled 0 -> 0 admitted", false, .nonneg 0, .nonneg 0, 10),
    ("H5-03", "rule 4: unchanged enabled 5 -> 5 at h=10 admitted", false, .nonneg 5, .nonneg 5, 10),
    ("H5-04", "rule 6: cancel future proposal 20 -> 0 at h=10 admitted", false, .nonneg 20, .nonneg 0, 10),
    ("H5-05", "rule 8: enable from 0 -> 15 at h=10 admitted", false, .nonneg 0, .nonneg 15, 10),
    ("H5-06", "rule 10: postpone future proposal 15 -> 25 at h=10 admitted", false, .nonneg 15, .nonneg 25, 10),
    ("H5-07", "rule 10: advance future proposal 25 -> 11 at h=10 admitted", false, .nonneg 25, .nonneg 11, 10),
    ("H5-08", "GHSA-qr8r rule 9: modify already-enabled 5 -> 20 at h=10 rejected", false, .nonneg 5, .nonneg 20, 10),
    ("H5-09", "GHSA-qr8r rule 9 boundary: modify at exact enable height 10 -> 20 at h=10 rejected", false, .nonneg 10, .nonneg 20, 10),
    ("H5-10", "GHSA-qr8r rule 2: negative update -1 when cur=-1 rejected", false, .neg 0, .neg 0, 10),
    ("H5-11", "rule 2: negative update -5 when cur=0 rejected", false, .nonneg 0, .neg 4, 10),
    ("H5-12", "rule 5: disable once enabled 5 -> 0 at h=10 rejected", false, .nonneg 5, .nonneg 0, 10),
    ("H5-13", "rule 7: update to current height 0 -> 10 at h=10 rejected", false, .nonneg 0, .nonneg 10, 10),
    ("H5-14", "rule 7: update to past height 0 -> 5 at h=10 rejected", false, .nonneg 0, .nonneg 5, 10)
  ]
  cases.map fun (id, desc, isNil, cur, upd, h) =>
    let p := jobj [
      jbool "upd_abci_nil" isNil,
      jint "cur_enable_height" (shToInt cur),
      jint "upd_enable_height" (shToInt upd),
      jnat "chain_height" h
    ]
    mkRow id "H5" "vote_ext_height_update" desc p (voteExtValidateUpdateFixed isNil cur upd h)

-- Suite 6: Q1 — BFT Quorum VoteSet & TotalVotingPowerSafe (14 vectors: 7 accept, 7 reject)
private def q1Rows : List String :=
  let vctx : VoteSetCtx := ⟨10, 0, 1, 4, 40⟩
  let qCases : List (String × String × String × Nat × Nat × List Nat × IncomingVote) := [
    ("Q1-01", "VoteSet 30/40 (> 2/3) reaches HasTwoThirdsMajority", "quorum", 40, 30, [10, 10, 10, 10], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-02", "VoteSet 27/40 (exact 40*2/3+1=27) reaches HasTwoThirdsMajority", "quorum", 40, 27, [27, 13], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-03", "VoteSet 3/4 reaches HasTwoThirdsMajority", "quorum", 4, 3, [1, 1, 1, 1], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-04", "VoteSet 26/40 (<= 40*2/3) lacks HasTwoThirdsMajority", "quorum", 40, 26, [26, 14], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-05", "VoteSet 2/4 lacks HasTwoThirdsMajority", "quorum", 4, 2, [1, 1, 1, 1], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-06", "TotalVotingPowerSafe accepts exact MaxTotalVotingPower", "max_power", 0, 0, [maxTotalVotingPower], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-07", "TotalVotingPowerSafe accepts split sum <= MaxTotalVotingPower", "max_power", 0, 0, [1000000000000000000, 152921504606846975], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-08", "TotalVotingPowerSafe rejects MaxTotalVotingPower + 1", "max_power", 0, 0, [maxTotalVotingPower, 1], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-09", "VoteSet.AddVote admits valid signed vote at matching H/R/T", "add_vote", 40, 0, [10, 10, 10, 10], ⟨false, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-10", "VoteSet.AddVote admits valid vote from validator index 3", "add_vote", 40, 0, [10, 10, 10, 10], ⟨false, false, 3, true, 10, 0, 1, true, false, false⟩),
    ("Q1-11", "VoteSet.AddVote rejects nil vote", "add_vote", 40, 0, [10, 10, 10, 10], ⟨true, false, 0, true, 10, 0, 1, true, false, false⟩),
    ("Q1-12", "VoteSet.AddVote rejects wrong height (11 != 10)", "add_vote", 40, 0, [10, 10, 10, 10], ⟨false, false, 0, true, 11, 0, 1, true, false, false⟩),
    ("Q1-13", "VoteSet.AddVote rejects out-of-range validator index 4", "add_vote", 40, 0, [10, 10, 10, 10], ⟨false, false, 4, true, 10, 0, 1, true, false, false⟩),
    ("Q1-14", "VoteSet.AddVote rejects mismatched validator address", "add_vote", 40, 0, [10, 10, 10, 10], ⟨false, false, 0, false, 10, 0, 1, true, false, false⟩)
  ]
  qCases.map fun (id, desc, kind, tot, blkPow, powers, v) =>
    let bit :=
      if kind == "quorum" then hasTwoThirdsMajority tot blkPow
      else if kind == "max_power" then totalVotingPowerSafeAdmit powers
      else voteSetAddAdmit vctx v
    let p := jobj [
      jstr "sub_kind" kind,
      jnat "total_power" tot,
      jnat "block_power" blkPow,
      jnats "powers" powers,
      jbool "is_nil" v.isNil,
      jnat "val_index" v.valIndex,
      jbool "addr_matches" v.valAddrMatches,
      jnat "height" v.height,
      jnat "round" v.round
    ]
    mkRow id "Q1" "bft_quorum_voteset" desc p bit

-- Suite 7: M1 — Light Client Header Expiration & VerifyAdjacent (14 vectors: 7 accept, 7 reject)
private def m1Rows : List String :=
  let cases : List (String × String × LightVerifyInput) := [
    ("M1-01", "fresh adjacent header within trustingPeriod admitted", ⟨10, 11, 1000, 600, 1500, 100, 1450, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-02", "fresh adjacent header 1s before expiry admitted", ⟨10, 11, 1000, 600, 1599, 100, 1550, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-03", "fresh adjacent header with exact 21/30 > 2/3 commit admitted", ⟨10, 11, 1000, 600, 1200, 100, 1100, true, true, 1, 3, 30, 21, 30, 21⟩),
    ("M1-04", "fresh adjacent header within clock drift admitted", ⟨10, 11, 1000, 600, 1200, 100, 1299, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-05", "fresh adjacent header at height 100->101 admitted", ⟨100, 101, 5000, 3600, 6000, 60, 5900, true, true, 1, 3, 40, 30, 40, 30⟩),
    ("M1-06", "fresh adjacent header with 1s trusting period at t+0 admitted", ⟨10, 11, 1000, 1, 1000, 100, 1001, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-07", "fresh adjacent header 1s after trustedTime admitted", ⟨10, 11, 1000, 600, 1005, 100, 1001, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-08", "MUTANT-M1 expired trusted header now > t+period rejected", ⟨10, 11, 1000, 600, 2000, 100, 1900, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-09", "MUTANT-M1 exact boundary expired now == t+period rejected", ⟨10, 11, 1000, 600, 1600, 100, 1550, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-10", "adjacent header non-monotonic time untrusted <= trusted rejected", ⟨10, 11, 1000, 600, 1200, 100, 1000, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-11", "adjacent header exceeding clock drift untrusted == now+drift rejected", ⟨10, 11, 1000, 600, 1200, 100, 1300, true, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-12", "adjacent header nextValidatorsHash mismatch rejected", ⟨10, 11, 1000, 600, 1200, 100, 1100, true, false, 1, 3, 30, 30, 30, 30⟩),
    ("M1-13", "adjacent header supplied valHash mismatch rejected", ⟨10, 11, 1000, 600, 1200, 100, 1100, false, true, 1, 3, 30, 30, 30, 30⟩),
    ("M1-14", "adjacent header insufficient 20/30 <= 2/3 commit rejected", ⟨10, 11, 1000, 600, 1200, 100, 1100, true, true, 1, 3, 30, 20, 30, 20⟩)
  ]
  cases.map fun (id, desc, inp) =>
    let p := jobj [
      jnat "trusted_height" inp.trustedHeight,
      jnat "untrusted_height" inp.untrustedHeight,
      jnat "trusted_time" inp.trustedTime,
      jnat "trusting_period" inp.trustingPeriod,
      jnat "now" inp.now,
      jnat "max_clock_drift" inp.maxClockDrift,
      jnat "untrusted_time" inp.untrustedTime,
      jbool "val_hash_matches" inp.valHashMatchesSupplied,
      jbool "next_val_hash_matches" inp.nextValHashMatches,
      jnat "untrusted_total" inp.untrustedTotalPower,
      jnat "untrusted_commit" inp.untrustedCommitPower
    ]
    mkRow id "M1" "light_header_expiry" desc p (lightVerifyAdjacentFixed inp)

-- Suite 8: L1 — Light Client Skipping & ValidateTrustLevel (14 vectors: 7 accept, 7 reject)
private def l1Rows : List String :=
  let cases : List (String × String × String × LightVerifyInput) := [
    ("L1-01", "ValidateTrustLevel 1/3 lower boundary admitted", "trust_level", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 1, 3, 30, 11, 30, 21⟩),
    ("L1-02", "ValidateTrustLevel 2/3 admitted", "trust_level", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 2, 3, 30, 21, 30, 21⟩),
    ("L1-03", "ValidateTrustLevel 1/1 upper boundary admitted", "trust_level", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 1, 1, 30, 30, 30, 21⟩),
    ("L1-04", "ValidateTrustLevel 1/4 < 1/3 rejected", "trust_level", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 1, 4, 30, 11, 30, 21⟩),
    ("L1-05", "ValidateTrustLevel 4/3 > 1 rejected", "trust_level", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 4, 3, 30, 11, 30, 21⟩),
    ("L1-06", "ValidateTrustLevel 1/0 zero denominator rejected", "trust_level", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 1, 0, 30, 11, 30, 21⟩),
    ("L1-07", "VerifyNonAdjacent skip 10->15 with 11/30 (>1/3) overlap & 21/30 commit admitted", "non_adjacent", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 1, 3, 30, 11, 30, 21⟩),
    ("L1-08", "VerifyNonAdjacent skip 10->20 with 20/30 (>1/3) overlap & 30/30 commit admitted", "non_adjacent", ⟨10, 20, 1000, 600, 1400, 100, 1300, true, false, 1, 3, 30, 20, 30, 30⟩),
    ("L1-09", "VerifyNonAdjacent skip with 2/3 trustLevel and 21/30 overlap admitted", "non_adjacent", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 2, 3, 30, 21, 30, 21⟩),
    ("L1-10", "VerifyNonAdjacent skip 10->12 with exact 11/30 overlap admitted", "non_adjacent", ⟨10, 12, 1000, 600, 1500, 100, 1450, true, false, 1, 3, 30, 11, 30, 21⟩),
    ("L1-11", "VerifyNonAdjacent insufficient 10/30 (== 1/3) overlap rejected", "non_adjacent", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 1, 3, 30, 10, 30, 21⟩),
    ("L1-12", "VerifyNonAdjacent expired trusted header rejected", "non_adjacent", ⟨10, 15, 1000, 600, 2000, 100, 1900, true, false, 1, 3, 30, 15, 30, 25⟩),
    ("L1-13", "VerifyNonAdjacent adjacent height 10->11 rejected", "non_adjacent", ⟨10, 11, 1000, 600, 1500, 100, 1450, true, false, 1, 3, 30, 15, 30, 25⟩),
    ("L1-14", "VerifyNonAdjacent insufficient untrusted commit 20/30 rejected", "non_adjacent", ⟨10, 15, 1000, 600, 1500, 100, 1450, true, false, 1, 3, 30, 15, 30, 20⟩)
  ]
  cases.map fun (id, desc, kind, inp) =>
    let bit :=
      if kind == "trust_level" then validateTrustLevelFixed inp.trustNum inp.trustDen
      else lightVerifyNonAdjacentFixed inp
    let p := jobj [
      jstr "sub_kind" kind,
      jnat "trusted_height" inp.trustedHeight,
      jnat "untrusted_height" inp.untrustedHeight,
      jnat "trusted_time" inp.trustedTime,
      jnat "trusting_period" inp.trustingPeriod,
      jnat "now" inp.now,
      jnat "max_clock_drift" inp.maxClockDrift,
      jnat "untrusted_time" inp.untrustedTime,
      jnat "trust_num" inp.trustNum,
      jnat "trust_den" inp.trustDen,
      jnat "trusted_total" inp.trustedTotalPower,
      jnat "trusted_overlap" inp.trustedOverlapPower,
      jnat "untrusted_total" inp.untrustedTotalPower,
      jnat "untrusted_commit" inp.untrustedCommitPower
    ]
    mkRow id "L1" "light_skipping_trust" desc p bit

-- Suite 9: M2 — Merkle RFC 6962 Domain Separation & Genuine Inclusion (14 vectors: 7 accept, 7 reject)
private def m2Rows : List String :=
  let cases : List (String × String × String × Nat × Nat × Bool) := [
    ("M2-01", "genuine 1-leaf Merkle inclusion proof idx=0 admitted", "genuine", 1, 0, true),
    ("M2-02", "genuine 2-leaf Merkle inclusion proof idx=0 admitted", "genuine", 2, 0, true),
    ("M2-03", "genuine 2-leaf Merkle inclusion proof idx=1 admitted", "genuine", 2, 1, true),
    ("M2-04", "genuine 3-leaf non-pow2 Merkle inclusion proof idx=2 admitted", "genuine", 3, 2, true),
    ("M2-05", "genuine 5-leaf non-pow2 Merkle inclusion proof idx=3 admitted", "genuine", 5, 3, true),
    ("M2-06", "genuine 7-leaf non-pow2 Merkle inclusion proof idx=6 admitted", "genuine", 7, 6, true),
    ("M2-07", "genuine 8-leaf Merkle inclusion proof idx=5 admitted", "genuine", 8, 5, true),
    ("M2-08", "MUTANT-M2 forged 1-leaf proof with L||R against 2-leaf root rejected (0x00!=0x01)", "second_preimage", 2, 0, false),
    ("M2-09", "MUTANT-M2 forged 1-leaf proof with L||R against 4-leaf root rejected", "second_preimage", 4, 0, false),
    ("M2-10", "MUTANT-M2 forged 1-leaf proof with L||R against 3-leaf root rejected", "second_preimage", 3, 0, false),
    ("M2-11", "MUTANT-M2 forged 1-leaf proof with L||R against 5-leaf root rejected", "second_preimage", 5, 0, false),
    ("M2-12", "tampered leaf payload rejected against genuine 2-leaf proof", "tamper_leaf", 2, 0, false),
    ("M2-13", "tampered aunt hash rejected against genuine 4-leaf proof", "tamper_aunt", 4, 1, false),
    ("M2-14", "swapped root hash rejected against genuine 3-leaf proof", "tamper_root", 3, 1, false)
  ]
  cases.map fun (id, desc, kind, total, idx, expected) =>
    let d := match expectedAuntDepth idx total with | some k => k | none => 0
    let auntLens := List.replicate d 32
    let leanBit :=
      if kind == "second_preimage" then
        !(merkleSecondPreimageRejected leafDomainPrefix innerDomainPrefix)
      else
        merkleProofVerifyFixed ⟨false, false, total, idx, 32, auntLens,
          kind != "tamper_leaf", expected⟩
    let p := jobj [
      jstr "sub_kind" kind,
      jnat "total" total,
      jnat "index" idx
    ]
    mkRow id "M2" "merkle_domain_sep" desc p leanBit

-- Suite 10: K1 — Merkle SimpleProof ValidateBasic & Compute Bounds (14 vectors: 7 accept, 7 reject)
private def k1Rows : List String :=
  let a32 (n : Nat) : List Nat := List.replicate n 32
  let cases : List (String × String × String × MerkleProofInput) := [
    ("K1-01", "ValidateBasic valid 1-leaf proof 0 aunts admitted", "validate", ⟨false, false, 1, 0, 32, a32 0, true, true⟩),
    ("K1-02", "ValidateBasic valid 4-leaf proof 2 aunts admitted", "validate", ⟨false, false, 4, 1, 32, a32 2, true, true⟩),
    ("K1-03", "ValidateBasic valid exact MaxAunts=100 admitted", "validate", ⟨false, false, 100, 0, 32, a32 100, true, true⟩),
    ("K1-04", "Verify valid 4-leaf idx=3 2-aunt proof admitted", "verify", ⟨false, false, 4, 3, 32, a32 2, true, true⟩),
    ("K1-05", "Verify valid 6-leaf idx=4 2-aunt proof admitted", "verify", ⟨false, false, 6, 4, 32, a32 2, true, true⟩),
    ("K1-06", "Verify valid 5-leaf idx=4 1-aunt proof admitted", "verify", ⟨false, false, 5, 4, 32, a32 1, true, true⟩),
    ("K1-07", "Verify valid 5-leaf idx=0 3-aunt proof admitted", "verify", ⟨false, false, 5, 0, 32, a32 3, true, true⟩),
    ("K1-08", "ValidateBasic negative Total rejected", "validate", ⟨true, false, 1, 0, 32, a32 0, true, true⟩),
    ("K1-09", "ValidateBasic negative Index rejected", "validate", ⟨false, true, 1, 1, 32, a32 0, true, true⟩),
    ("K1-10", "ValidateBasic wrong LeafHash length 31 != 32 rejected", "validate", ⟨false, false, 1, 0, 31, a32 0, true, true⟩),
    ("K1-11", "ValidateBasic excess aunts 101 > MaxAunts=100 rejected", "validate", ⟨false, false, 100, 0, 32, a32 101, true, true⟩),
    ("K1-12", "ValidateBasic short aunt hash length 16 != 32 rejected", "validate", ⟨false, false, 2, 0, 32, [16], true, true⟩),
    ("K1-13", "Verify Total=0 rejected", "verify", ⟨false, false, 0, 0, 32, a32 0, true, true⟩),
    ("K1-14", "Verify Index=total out-of-bounds rejected", "verify", ⟨false, false, 4, 4, 32, a32 2, true, true⟩)
  ]
  cases.map fun (id, desc, kind, mp) =>
    let bit :=
      if kind == "validate" then merkleProofValidateBasicFixed mp
      else merkleProofVerifyFixed mp
    let p := jobj [
      jstr "sub_kind" kind,
      jbool "total_neg" mp.totalNeg,
      jbool "index_neg" mp.indexNeg,
      jnat "total" mp.total,
      jnat "index" mp.index,
      jnat "leaf_hash_len" mp.leafHashLen,
      jnats "aunt_lens" mp.auntLens
    ]
    mkRow id "K1" "merkle_proof_bounds" desc p bit

-- Suite 11: M3 — DuplicateVoteEvidence VerifyDuplicateVote (14 vectors: 7 accept, 7 reject)
private def m3Rows : List String :=
  let cases : List (String × String × DupVoteInput) := [
    ("M3-01", "genuine equivocation prevote block 1 vs 2 admitted", ⟨true, 10, 10, 0, 0, 1, 1, 0, 0, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-02", "genuine equivocation precommit block 1 vs 2 admitted", ⟨true, 10, 10, 0, 0, 2, 2, 0, 0, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-03", "genuine equivocation round 3 validator 1 admitted", ⟨true, 25, 25, 3, 3, 1, 1, 1, 1, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-04", "genuine equivocation block 2 vs nil(0) admitted", ⟨true, 10, 10, 0, 0, 1, 1, 0, 0, 0, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-05", "genuine equivocation validator 2 precommit admitted", ⟨true, 15, 15, 1, 1, 2, 2, 2, 2, 1, 3, true, 10, 10, 40, 40, true, true⟩),
    ("M3-06", "genuine equivocation validator 3 round 0 admitted", ⟨true, 10, 10, 0, 0, 1, 1, 3, 3, 2, 3, true, 10, 10, 40, 40, true, true⟩),
    ("M3-07", "genuine equivocation height 99 round 2 admitted", ⟨true, 99, 99, 2, 2, 2, 2, 0, 0, 1, 3, true, 10, 10, 40, 40, true, true⟩),
    ("M3-08", "MUTANT-M3 identical BlockID (1 == 1) self-duplicate rejected", ⟨true, 10, 10, 0, 0, 1, 1, 0, 0, 1, 1, true, 10, 10, 40, 40, true, true⟩),
    ("M3-09", "different heights (10 vs 11) rejected", ⟨true, 10, 11, 0, 0, 1, 1, 0, 0, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-10", "different rounds (0 vs 1) rejected", ⟨true, 10, 10, 0, 1, 1, 1, 0, 0, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-11", "different vote types (prevote vs precommit) rejected", ⟨true, 10, 10, 0, 0, 1, 2, 0, 0, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-12", "different validator addresses (0 vs 1) rejected", ⟨true, 10, 10, 0, 0, 1, 1, 0, 1, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-13", "validator not in ValidatorSet rejected", ⟨false, 10, 10, 0, 0, 1, 1, 9, 9, 1, 2, true, 10, 10, 40, 40, true, true⟩),
    ("M3-14", "mismatched ValidatorPower (99 != 10) rejected", ⟨true, 10, 10, 0, 0, 1, 1, 0, 0, 1, 2, true, 99, 10, 40, 40, true, true⟩)
  ]
  cases.map fun (id, desc, e) =>
    let p := jobj [
      jbool "val_in_set" e.validatorInSet,
      jnat "height_a" e.heightA,
      jnat "height_b" e.heightB,
      jnat "round_a" e.roundA,
      jnat "round_b" e.roundB,
      jnat "type_a" e.typeA,
      jnat "type_b" e.typeB,
      jnat "addr_a" e.addrA,
      jnat "addr_b" e.addrB,
      jnat "block_a" e.blockIdA,
      jnat "block_b" e.blockIdB,
      jnat "ev_val_power" e.evValPower,
      jnat "ev_total_power" e.evTotalPower,
      jbool "sig_a_valid" e.sigAValid,
      jbool "sig_b_valid" e.sigBValid
    ]
    mkRow id "M3" "evidence_dup_vote" desc p (verifyDuplicateVoteFixed e)

-- Suite 12: E1 — Evidence Expiration Window & ValidateBasic Order (14 vectors: 7 accept, 7 reject)
private def e1Rows : List String :=
  let expCases : List (String × String × String × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat) := [
    ("E1-01", "fresh evidence within both block & duration bounds admitted", "fresh", 150, 1500, 100, 1000, 100, 1000, 0, 0),
    ("E1-02", "fresh at exact MaxAgeNumBlocks & MaxAgeDuration boundary admitted", "fresh", 200, 2000, 100, 1000, 100, 1000, 0, 0),
    ("E1-03", "fresh when only block age exceeded (duration <= max) admitted", "fresh", 250, 1500, 100, 1000, 100, 1000, 0, 0),
    ("E1-04", "fresh when only duration exceeded (blocks <= max) admitted", "fresh", 150, 2500, 100, 1000, 100, 1000, 0, 0),
    ("E1-05", "fresh at same height and same timestamp admitted", "fresh", 100, 1000, 100, 1000, 10, 60, 0, 0),
    ("E1-06", "expired when BOTH blocks > max AND duration > max rejected", "fresh", 201, 2001, 100, 1000, 100, 1000, 0, 0),
    ("E1-07", "expired far past both limits rejected", "fresh", 1000, 9000, 100, 1000, 100, 1000, 0, 0),
    ("E1-08", "expired with zero-block zero-dur params at +1,+1 rejected", "fresh", 101, 1001, 100, 1000, 0, 0, 0, 0),
    ("E1-09", "expired +1 block and +500s past max rejected", "fresh", 201, 2500, 100, 1000, 100, 1000, 0, 0),
    ("E1-10", "expired +50 blocks and +1s past max rejected", "fresh", 250, 2001, 100, 1000, 100, 1000, 0, 0),
    ("E1-11", "ValidateBasic canonical sorted BlockID A < B admitted", "order", 0, 0, 0, 0, 0, 0, 1, 2),
    ("E1-12", "ValidateBasic canonical sorted nil(0) < BlockID(1) admitted", "order", 0, 0, 0, 0, 0, 0, 0, 1),
    ("E1-13", "ValidateBasic reversed order BlockID B > A rejected", "order", 0, 0, 0, 0, 0, 0, 2, 1),
    ("E1-14", "ValidateBasic equal BlockID A == A rejected", "order", 0, 0, 0, 0, 0, 0, 1, 1)
  ]
  expCases.map fun (id, desc, kind, hN, tN, hE, tE, maxB, maxD, bA, bB) =>
    let bit :=
      if kind == "fresh" then evidenceFreshAdmitFixed hN tN hE tE maxB maxD
      else dupVoteValidateBasicFixed true true bA bB
    let p := jobj [
      jstr "sub_kind" kind,
      jnat "height_now" hN,
      jnat "time_now" tN,
      jnat "height_ev" hE,
      jnat "time_ev" tE,
      jnat "max_age_blocks" maxB,
      jnat "max_age_dur" maxD,
      jnat "block_a" bA,
      jnat "block_b" bB
    ]
    mkRow id "E1" "evidence_expiry_window" desc p bit

private def renderJson : String :=
  let rows :=
    h1Rows ++ h2Rows ++ h3Rows ++ h4Rows ++ h5Rows ++ q1Rows ++
    m1Rows ++ l1Rows ++ m2Rows ++ k1Rows ++ m3Rows ++ e1Rows
  "{\n" ++
  "  " ++ jstr "schema_version" "1.0.0" ++ ",\n" ++
  "  " ++ jstr "target" "cometbft/cometbft" ++ ",\n" ++
  "  " ++ jstr "target_version" "v0.38.27" ++ ",\n" ++
  "  " ++ jstr "target_commit" "5c01e19cd89342a8f9687000be177786f1014b2a" ++ ",\n" ++
  "  " ++ jnat "total_vectors" rows.length ++ ",\n" ++
  "  " ++ q "vectors" ++ ": [\n" ++
  String.intercalate ",\n" rows ++
  "\n  ]\n" ++
  "}\n"

def main (args : List String) : IO Unit := do
  let out := renderJson
  if args.contains "--stdout" then
    IO.print out
  else
    IO.FS.writeFile "../artifacts/golden_vectors.json" out
