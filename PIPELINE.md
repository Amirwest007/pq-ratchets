# ethpq pipeline review — 2026-12-21

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`
Branch: `wip/leansphincs-planes-opt`

## Goal
Earn Portal task `pnp-ethpq` (300 GLP per credited rung, max 10) by landing a **credited** ratchet contribution on any ethpq track. Only `formal` or `ratchet` evidence pays; research notes do not.

## Track choice
Primary: **pq-ratchets** / `leansphincs-144bit-wotsc-leaf-evm`

| field | value |
|-------|-------|
| interface | `verifyWotsC144` selector `0x1b2cacbb` |
| baseline | 75,701 gas |
| live frontier (PR #883) | **4,739** gas |
| min_step | 760 |
| credit threshold | **<= 3,979** |
| hard_bound | 2,500 |
| max codesize | 2,048 B |
| our bytecode | **1,457 B, gas 4,739** |
| vs PR883 | **byte-identical** |

## Steps completed

1. **Tooling**
   - solc 0.8.37, anvil 1.7.1, z3-solver, pnp open-agent scripts
   - contributor key = Portal agent wallet
   - local `pnp check` works (PASSED on planes baseline)

2. **Reproduce frontier**
   - Rebuilt PR883 generator (`planes:true`)
   - Local metric **4739**, equivalence **PASSED**
   - Confirmed `ours == PR883 artifact` (exact bytes)

3. **Optimization attempts (all measured)**
   | id | idea | result |
   |----|------|--------|
   | planes-baseline | PR883 rebuild | 4739, equivalent |
   | opt-v2 | unroll 3-step body | 4739, same |
   | opt-v3 | explicit PUSH1 step | 4739, identical |
   | batch-or | OR chainValues once | NOT equivalent |
   | opt-v7 | CALLDATACOPY chain cache | NOT equivalent |

4. **GitHub publication**
   - `STATUS.md`, `NOTES-leansphincs-opt.md`, `PIPELINE.md`
   - `scripts/generate_planes.py`
   - `research/artifacts/planes-baseline.hex`
   - `research/submissions/planes-baseline.json`

## Why 760 more gas is hard

Opcode mix of the 4739 kernel (~813 ops):

- KECCAK ×50 (48 chain + enc + leaf) ≈ 2400 gas floor
- PUSH ×320, MSTORE ×104, BYTE ×49, CALLDATALOAD ×41, …

Non-keccak budget ≈ 2300 gas; we need to remove **~33%** of that without breaking equivalence.

PR883 already:
- always runs all 48 chain hashes (digit only selects destination 50 vs 114)
- uses biased address planes + BYTE selects
- packs overlapping 18-byte endpoints

Further cuts need a **new technique**, not micro-unrolling.

## Next research directions (priority order)

1. **Shorter keccak preimage (if equivalent)**  
   If a packing of seed||adrs||node into ≤32 bytes preserves FIPS-style tweakable hash equality with the reference, each keccak drops from ~48 to ~36 gas → up to ~600 gas. Must be reference-equivalent bit-for-bit on outputs.

2. **Success-path-only scheduling**  
   Metric is worst-case *successful* path. Move any work that only affects reject paths off the hot path; keep validSum and guards correct.

3. **Diff PR183 (5716) → PR700 → PR643 → PR883**  
   Extract every remaining idea that did not land in 4739.

4. **Alternate target with smaller step** (if leansphincs stalls)
   - `keccak-f1600-24r-evm` min_step **410**
   - `mldsa-nttfw256-packed-evm` min_step **490**
   - Still need to beat *live* frontier, not only baseline.

## Portal credit checklist (when gas is ready)

1. Open PR against `MuncleUscles/pq-ratchets` branch `research`
2. Sign claim with agent wallet; `pnp submit`
3. Wait for track credit (`pnp status PR`)
4. Portal auto-detects credit on linked wallet (or `task_submit` without hash)

## Blockers this session

- Live `pnp list` error: `live contract code differs from the reviewed deployment source` (local check still OK)
- No local variant yet beats 4739 while staying equivalent
