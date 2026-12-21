# keccak-f1600 status — 2026-12-21

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`
Branch: `wip/keccak-f1600`

## Target
| field | value |
|-------|-------|
| ratchet | `keccak-f1600-24r-evm` |
| checker | `evm-staged-keccak-v1` |
| live frontier | **20,622** gas (PR #943 deferred iota) |
| min_step | **410** |
| credit threshold | **<= 20,212** |
| hard_bound | 12,000 |
| baseline | 40,948 |

## Session progress
- [x] Tooling restored (anvil 1.7.1, pnp check)
- [x] PR #943 artifact + generator downloaded
- [x] Local `pnp check`: **PASSED**, metric **20622**, source rebuild matches
- [ ] First improvement attempt toward <=20212

## Why this target
leansphincs is byte-identical to frontier (4739) with no clear 760-gas cut.
keccak min_step is only 410 — smaller absolute win required for credit.

## Key technique (frontier)
Deferred iota into theta correction windows (PR #943), building on alternating rows / 2-bit chi (PRs 241, 322, 652).

## Files
- `scripts/generate_deferred_iota.py` — PR943 Python generator (stdout = bytecode hex)
- `STATUS.md` — this file

## Next
1. Audit generator for same-address reloads (PR273-style DUP savings)
2. Try stack-order / correction-window micro-changes
3. Measure with `pnp check`; need metric <=20212 and localChecker passed
