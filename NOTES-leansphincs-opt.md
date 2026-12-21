# leansphincs-144bit optimization log

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Target
- ratchet: `leansphincs-144bit-wotsc-leaf-evm`
- live frontier: **4739** (PR #883 planes)
- required for credit: **<= 3979** (min_step 760)
- hard_bound: 2500

## Experiments
| id | idea | local gas | equivalent? |
|----|------|-----------|-------------|
| winner-rebuild / planes-baseline | PR883 planes generator | **4739** | yes |
| opt-v2 | unroll 3-step inner loop | **4739** | yes (same cost) |
| opt-v3 | explicit PUSH1 for step patches | **4739** | yes (identical bytes) |
| batch-or | OR all chainValues then one mask | n/a | NO |

## Gas structure (winner)
- ~50 KECCAK (48 chain + enc + leaf)
- theoretical keccak opcodes alone ~2400 gas
- remaining ~2300 is memory/stack/control
- need to remove **760** from that ~2300 (~33%)

## Notes
- Matched frontier exactly with local checker (anvil 1.7.1 + z3) on 2026-12-21.
- Unrolling did not change gas (bytecode already optimal in that region).
- Solidity assembly path ~36k gas — not competitive.
- Live `pnp list` may fail when deployment source drifts; local check still works.

## Next ideas
1. Fuse plane table construction with digit dilation
2. Replace BYTE+MSTORE destination selects with precomputed address words
3. Study PR 183 (5716) → PR 883 (4739) delta for remaining tricks
4. Measure non-keccak op cost with custom trace

## Links
- Branch: `wip/leansphincs-planes-opt`
- Generator: `scripts/generate_planes.py`
- Status: `STATUS.md`
