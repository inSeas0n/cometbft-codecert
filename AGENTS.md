# AGENTS.md — CometBftCodeCert

Repo: `cometbft-codecert` (`v1.0.0`, Pure-Init Lean `4.37.0` + Pure-Go `CGO_ENABLED=0` verification of `cometbft/cometbft v0.38.27`, `5c01e19cd89342a8f9687000be177786f1014b2a`, consuming `ConstellationCore v4.0.0` Pillar 47 `UniversalSixPillarBridge`).

## Invariants

- **Read-Only Upstream:** Never edit `third_party/cometbft/`. Apply `patches/{H1..H5,M1..M3}*.diff` strictly inside disposable `TemporaryDirectory()` sandboxes.
- **Zero-Choice Lean:** Build under `lean/` (`-DwarningAsError=true -Dwarn.sorry=true`); keep `0` Mathlib/`sorryAx`/`native_decide`/`grind`/`Classical.choice`/`Quot.sound`/`partial` across all `78` public project theorems (`44 [] + 34 [propext]`, `45` Palomar pins). Never edit `lean/Vendor/ConstellationCoreSingle.lean` (`v4.0.0`).
- **Dual-TCB & Safe Host:** Keep Tier-1 (`SecuritySpec.lean`) `<= 5.0%` of project-owned LOC (`40 / 5,743 = 0.6965%`, excluding `Vendor/`). Keep `0` Go `"unsafe"`, `"C"`, or `//go:linkname` and `0` Python `eval`/`exec`/`ctypes`.
- **Embargo Wall:** If `scripts/audit_live_cometbft.py` latches `auto_embargo_latched: true`, `scripts/emit_exports.py` emits `0` HF rows and exits `rc = 2`; keep `0` remotes and follow `SECURITY.md` (`security@interchain.io`).

## Verification Commands (Run from Repository Root)

```bash
(cd lean && lake build && lake env lean -D warningAsError=true -D warn.sorry=true --run EmitGoldenVectors.lean --stdout | diff -u ../artifacts/golden_vectors.json -)
(cd harness && CGO_ENABLED=0 GOTOOLCHAIN=local GOWORK=off GOPROXY=off go test -mod=readonly -v -count=1 .)
python3 -m scripts.run_cve_reintro . --spec artifacts/cve_reintro_spec.json --pretty
python3 -m scripts.trust_audit self-test --pretty
python3 -m scripts.trust_audit boundary . --pretty
python3 -m scripts.audit_live_cometbft . --pretty
uv run --no-project --with pytest --with pyyaml pytest tests/ -v -p no:cacheprovider
uv run --no-project --with ruff ruff check --no-cache scripts/ tests/
sha256sum -c SHA256SUMS.txt
```
