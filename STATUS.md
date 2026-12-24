# keccak-f1600 status — dual hybrid series

Wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Metric
| field | value |
|-------|-------|
| frontier | **20,622** |
| credit | **≤ 20,212** |
| best verified | **20,622** |

## Experiments (all anvil-equivalent unless noted)

| id | idea | estimateGas Δ | notes |
|----|------|---------------|-------|
| opt-v1 | dual load(base)→DUP | 0 | neutral |
| opt-v9 | hybrid+both stores | +552 metric (pnp) | correct, slower |
| opt-v11 | drop store864, keep 856 | +208 est | correct |
| opt-v13 | cheap hybrid (X<<64)\|(A&M64) | +208 est | correct |
| opt-v14 | dual hybrid + POP cleanup | +621 est | correct, worse |
| opt-v15 | dual hybrid clean stack | +552 est | correct, worse |
| opt-v10 | drop both stores | FAIL | load832 needs 856 |

## Why hybrid loses
Original packing: store864 (≈5) + store856 (≈6) + load864 (≈5) ≈ **16 gas**.
Cheap hybrid arithmetic ≈ **18–24 gas**. Dual hybrid ≈ **30+**.
MSIZE/CALLDATASIZE make the memory path unusually cheap.

## Dependency chain
```
store(864,A) → store(856,X) → load(864)=hybrid(A,X)
store(824,V) overlaps load(832)
store(856,X) supplies high bytes of load(832)
load(832)=hybrid2(V,X)
```
store(824) also feeds load(800) overlap — cannot drop casually.

## Path that can still reach −410
1. **middle_chi stack-passing**: 7 MLOADs × 22 rounds; leave edges on stack at diagonal end (currently h=1).
2. **New packing layout** with fewer MSTORE overall.
3. Other target with larger slack.
