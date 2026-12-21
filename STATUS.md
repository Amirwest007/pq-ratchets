# keccak-f1600 status — 2026-12-21 (continued)

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`
Branch: `wip/keccak-f1600`

## Target
| field | value |
|-------|-------|
| ratchet | `keccak-f1600-24r-evm` |
| live frontier | **20,622** (PR #943) |
| min_step | **410** |
| credit needs | **<= 20,212** |
| our best | **20,622** (matched frontier) |

## Measurements today
| id | change | local metric | equivalent? |
|----|--------|--------------|-------------|
| baseline PR943 | deferred iota generator | **20622 PASS** | yes |
| opt-v1 | dual `load(base)` → `load+DUP` in diagonal | **20622 PASS** | yes (gas-neutral) |
| opt-v2 | keep carry word on stack across store | gen assert fail | n/a |

## Finding
Bytecode scan found ~22 nearby dual MLOADs of address 736. Replacing with DUP **shrinks code** (22512→22466) but **does not change worst-case gas** (same op-cost on the hot path: PUSH+MLOAD+DUP+SHL+SWAP+SHR ≈ two×(PUSH+MLOAD)+SHL+SHR).

Stack-preserving opt-v2 broke the emitter height assert — the middle-round stack schedule is tight.

## Implication
Another **410 gas** needs a **new schedule idea** (like PR943’s deferred iota over PR652), not peephole DUP/MLOAD swaps. Prior art notes (PR273) found only ~120 gas local slack on older code — below min_step.

## Next ideas
1. New theta/chi packing (fewer than 22 MLOAD / 31 MSTORE per middle round — PR652 numbers)
2. Further iota fusion beyond two correction windows
3. Entry/exit projection micro-schedule (one-shot savings help less than per-round)

## Files
- `notes/KECCAK-PLAN.md`
- `scripts/fetch_pr943_generator.sh`
- Local: `generate_opt_v1.py` measured at 20622
