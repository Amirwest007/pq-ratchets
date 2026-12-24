# keccak-f1600 status — 2026-12-24 (hybrid synthesis)

Wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Metric
| field | value |
|-------|-------|
| frontier | **20,622** |
| credit needs | **≤ 20,212** |
| best verified | **20,622** (baseline/opt-v1) |

## New experiments
| id | change | equivalence | metric |
|----|--------|-------------|--------|
| opt-v9 | stack hybrid + keep both stores | **PASS** (anvil+pnp) | **21,174** (+552, worse) |
| opt-v11 | drop store(864), keep store(856), stack hybrid | **PASS** (anvil zero+rand) | pnp pending / likely ≥20622 |
| opt-v10 | drop both stores | FAIL (load832 needs store856) | n/a |

## Hybrid formula (confirmed)
```
load(864) == ((X & ((1<<192)-1)) << 64) | (A & M64)
```
after store(864,A) then store(856,X).

## Why gas rises
Arithmetic hybrid (~18–24 gas) exceeds one warm MLOAD (~5 gas). Dropping store(864) alone does not offset mask PUSH/AND/SHL/OR.

## Dependency
`store(856)` **must stay** — `load(832)` reads the overlapped 856–863 region.

## Next for real win
1. Cheaper hybrid (reuse masks already on stack / shorter immediates)
2. Eliminate more dependent loads of the 856 window in the same rewrite
3. New packing layout (structural)
