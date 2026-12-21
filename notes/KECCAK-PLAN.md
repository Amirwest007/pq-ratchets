# keccak-f1600 plan

## Baseline
- PR #943: **20,622** gas, 22,512-byte runtime
- Local check 2026-12-21: **PASSED** (anvil 1.7.1)
- Credit needs **<= 20,212** (min_step 410)

## Technique stack (credited)
1. Diagonal / row packing (early PRs)
2. 2-bit rotation + chi (PR 241)
3. Alternating row layouts (PR 322)
4. Deferred iota into theta masks (PR 943)

## Attack surface for next 410 gas
1. Same-address MLOAD → DUP (PR273 found 120 gas on older 22861 code)
2. Further iota / theta fusion
3. Final chi projection micro-schedule
4. PC-wide PUSH constant packing (already partially used)

## Reproduce baseline
```bash
bash scripts/fetch_pr943_generator.sh
# then assemble artifact + pnp check
```
