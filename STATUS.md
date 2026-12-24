# keccak-f1600 / ethpq status — 2026-12-24

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`
Branch: `wip/keccak-f1600`
Portal task: **pnp-ethpq** (featured, 300 GLP per credited contribution, 0/10 so far)

## Target
| field | value |
|-------|-------|
| ratchet | `keccak-f1600-24r-evm` |
| live frontier | **20,622** gas (PR #943 deferred iota) |
| min_step | **410** |
| credit threshold | **<= 20,212** |
| hard_bound | 12,000 |
| baseline | 40,948 |

## Measurements
| id | change | local metric | equivalence |
|----|--------|--------------|-------------|
| PR943 baseline | deferred iota generator | **20622 PASS** | yes |
| opt-v1 | dual `load(base)` → DUP | **20622 PASS** | yes (gas-neutral) |
| opt-v2 | keep carry word across store | gen assert fail | n/a |
| opt-v3 | stack-resident A across store(base+128) | rejected | **NOT Keccak** (stack depth) |

## Finding
Peephole MLOAD→DUP does not move worst-case gas enough for min_step 410.
Eliminating the base+128 store/load requires a full stack re-schedule of `diagonal()`; naive index shifts break functional equivalence under revm.

Opcode mix (frontier, ~6695 ops): MSTORE 742, MLOAD 470, XOR 568 — memory-bound schedule.

## Portal
- Taskmarket: **300 GLP credited** (done)
- argue.fun: **pending** 150 GLP (tx `0xb26e610e…`)
- ethpq verified_runs: **0/10**

## Next structural ideas
1. Re-derive `diagonal()` stack plan so intermediate parity words stay on stack (target: −1 MLOAD and −1 MSTORE per middle round ≈ 6 gas × 22 ≈ 132; need ~3 such wins)
2. Further iota fusion beyond two correction windows
3. Alternate packing (PR652-style window join) with new constants
4. If keccak stays blocked, evaluate other Epoch-3 targets with larger slack

## Files in this branch
- `STATUS.md` — this file
- `notes/KECCAK-PLAN.md`, `notes/OPT-V1.md`, `notes/OPT-V3.md`
- `scripts/fetch_pr943_generator.sh`
