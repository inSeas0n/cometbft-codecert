# Security Policy

## Scope & Defensive-Only Verification Posture

`CometBftCodeCert` is a defensive-only formal verification and regression-audit repository targeting historical, already-patched vulnerabilities and core BFT consensus, light-client, Merkle, evidence, and block-assembly invariants in `cometbft/cometbft` (`v0.38.27`, commit `5c01e19cd89342a8f9687000be177786f1014b2a`).

- **Zero unpatched live defects disclosed:** All 5 historical security advisories (`H1`–`H5`) studied in this campaign were fixed upstream prior to or in `CometBFT v0.38.27`, and all 3 targeted security mutants (`M1`–`M3`) verify existing `v0.38.27` safety guards (`artifacts/live_audit_report.json`: `status = "CLEAR_PUBLIC_PATCHED_UPSTREAM"`, `auto_embargo_latched = false`, `unpatched_defects_found = 0`).
- **Zero exploit or DoS payloads:** All formal witnesses and Go regression tests are benign static-verifier / local in-process unit checks running strictly against isolated ephemeral `TemporaryDirectory()` sandboxes (`0` network attacks, `0` crash/DoS payloads).

## Reporting a Security Vulnerability

### Upstream `cometbft/cometbft` Vulnerabilities

If you discover a **new, unpatched vulnerability in `cometbft/cometbft`**, please report it privately through the official Interchain Stack Coordinated Vulnerability Disclosure channels:

- **Primary Bug Bounty Program:** [Cosmos HackerOne Bug Bounty Program](https://hackerone.com/cosmos?type=team)
- **Security Email:** [security@interchain.io](mailto:security@interchain.io)
- **GitHub Security Advisories:** https://github.com/cometbft/cometbft/security/advisories
- **Upstream Security Policy:** https://github.com/cometbft/cometbft/blob/main/SECURITY.md

Please **do not** open a public GitHub issue or public pull request for an undisclosed upstream CometBFT vulnerability.

### Issues in `CometBftCodeCert` Verification Artifacts

For soundness bugs, TCB scanner gaps, or reproducibility defects in `CometBftCodeCert` itself, contact **Jordan D. Endres** (`jdendres93@gmail.com`).
