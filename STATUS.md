# keccak-f1600 / ethpq status — 2026-12-24 (value-level root cause)

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`
Branch: `wip/keccak-f1600`
Portal: **pnp-ethpq** · 0/10 verified · need ≤20,212 gas (frontier 20,622)

## Root cause of opt-v4 failure

Value-level + bytecode lockstep shows:

1. `store(864)` writes full 256-bit word A to mem[864..895]
2. `store(856)` writes 32 bytes to mem[856..887] — **overlaps 864..887**
3. baseline `load(864)` therefore returns a **clobbered** word (low 8 bytes of A + high bytes from the 856 store)
4. opt-v4 kept **pre-clobber A** on the stack → XOR at 824 differs → not Keccak-f[1600]

So the dual use of `base+128` is not a pure store/load pair: the load is load-after-overlapping-store. Stack-resident A is **semantically wrong**.

### Evidence (zero input, first diagonal)
| path | value used for XOR into 824 |
|------|-----------------------------|
| baseline MLOAD(864) after store(856) | `0xffffffffffffffff` (64-bit fragment) |
| opt-v4 stack A | `0xff…ff` (full 256-bit) |

## Validated so far
| id | result |
|----|--------|
| PR943 baseline | **20622 PASS** |
| opt-v1 dual load(base)→DUP | **20622 PASS** (gas-neutral) |
| opt-v4 stack A | **INVALID** (overlap) |

## Next safe directions
1. Only eliminate reloads where **no overlapping store** sits between write and read
2. Map all overlapping MSTORE ranges in `diagonal()` before touching mem
3. Structural schedule change (iota / packing), not peephole on 864
