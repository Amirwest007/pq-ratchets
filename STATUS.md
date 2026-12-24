# keccak-f1600 / ethpq — 2026-12-24 end of day

Wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`
Branch: `wip/keccak-f1600`

## Metric
| field | value |
|-------|-------|
| frontier | **20,622** (PR #943) |
| credit | **≤ 20,212** |
| verified best | **20,622** (baseline + opt-v1) |

## Completed analysis
1. Full value-level simulation of `diagonal()` — high-level logic of opt-v4 matched, bytecode did not
2. Lockstep mini-EVM — **root cause**: overlapping MSTORE 856/864 intentional hybrid load
3. Full overlap map of `diagonal()` — only one safe reload pair (800) with poor gas tradeoff
4. opt-v1 (dual `load(base)`→DUP) — **PASS, gas delta 0**
5. Hybrid formula: `load(864) = ((X & ((1<<192)-1)) << 64) | (A & ((1<<64)-1))` after store(864,A) then store(856,X) — stack synthesis ≈24 gas vs MLOAD ≈5 gas (net loss)

## Why 410 gas is hard here
- Middle round is already memory-bound
- Overlapping stores are a packing optimization; undoing them costs more than they save
- Local slack on older 22,861 artifact was only ~120 gas (PR273); current frontier is tighter

## Path to a real step
1. **New packing**: redesign parity windows so fewer stores/loads per round; regenerate cuts
2. **Further iota fusion**: extend deferred-iota (PR943 style)
3. **Alternate target**: Epoch-3 NTT/normalize if faster credit is the goal

## Portal
- Taskmarket: **300 GLP credited**
- argue.fun: pending (~150)
- ethpq: **0/10**
