# keccak-f1600 / ethpq status — 2026-12-24 (diagonal depth-map)

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`
Branch: `wip/keccak-f1600`
Portal: **pnp-ethpq** · verified_runs **0/10** · 300 GLP per credit

## Target
| field | value |
|-------|-------|
| frontier | **20,622** (PR #943) |
| credit needs | **<= 20,212** (min_step 410) |
| our best verified | **20,622** (baseline + opt-v1) |

## Depth-map work (option 1)

Traced `diagonal()` stack height from h=7 through all ops.
Goal: remove store/load pair at `base+128` (864) while returning to h=7 with same logical stack.

### opt-v4 design
```
copy(0); dup(1); store(864)   # A remains on stack, mem still written
copy(5); copy(4); xor; store(856)
copy(1); swap(1); xor; store(824)  # use A instead of MLOAD 864
# height back to 7; bottom slots S0..S6 unchanged in symbolic sim
```

### Results
| check | result |
|-------|--------|
| Emitter height assert | final h=7 OK |
| Symbolic stack+mem through early diagonal | **match** baseline |
| Full bytecode anvil eth_call (zero + random) | **MISMATCH** vs baseline |
| pnp localChecker | **NOT Keccak-f[1600]** |
| opt-v1 (dual load base only) | still **PASS @ 20622** |

### Conclusion
A local depth-correct rewrite of the first four stores is **not sufficient**. Something in the full 24-round schedule (PC-width map interaction, later use of mem 864 across stages, or an emitter subtlety) still diverges. Next step is either a full value-level simulator for the entire `diagonal()` + `middle_chi`, or a different structural idea (iota / packing).

## Portal snapshot
- Taskmarket: **300 GLP credited**
- argue.fun: pending (~150)
- ethpq: 0 credits
