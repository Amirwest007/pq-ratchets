# ethpq status — 2026-12-21

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Target
| field | value |
|-------|-------|
| ratchet | `leansphincs-144bit-wotsc-leaf-evm` |
| live frontier (last known) | **4739** gas (PR #883 planes) |
| required for credit | **<= 3979** (min_step 760) |
| hard_bound | 2500 |
| our best local | **4739** (equivalent, does not yet beat live min_step) |

## Session notes
- Local `pnp check` with anvil 1.7.1 + solc 0.8.37 + z3: **PASSED**, metric **4739**.
- Live ledger `pnp list` currently errors: `live contract code differs from the reviewed deployment source` — online frontier polling unavailable in this session; numbers use last known live frontier.
- Gap to credit: **760 gas** still required.

## Experiments log
| id | idea | local gas | equivalent? |
|----|------|-----------|-------------|
| planes-baseline | PR883 planes rebuild | **4739** | yes |
| opt-v2 | unroll 3-step body | 4739 | yes |
| opt-v3 | explicit PUSH1 step patches | 4739 | yes (identical) |
| batch-or | OR chainValues then one mask | n/a | NO |

## Gas structure
- ~50 KECCAK (48 chain + enc + leaf)
- keccak opcodes alone ~2400
- remaining ~2300 = memory / stack / control
- need ~33% cut of non-keccak overhead

## Files
- `scripts/generate_planes.py` — reproducible bytecode generator
- `research/artifacts/planes-baseline.json` — checkable artifact
- `research/submissions/planes-baseline.json` — open-research record
- `NOTES-leansphincs-opt.md` — earlier log

## Next (to beat 3979)
1. Fuse plane-table build with digit dilation (fewer PUSHes)
2. Precomputed destination addresses instead of BYTE selects
3. Diff PR183 (5716) → PR883 (4739) for remaining techniques
4. Consider alternate ethpq targets with smaller min_step if leansphincs stays blocked
