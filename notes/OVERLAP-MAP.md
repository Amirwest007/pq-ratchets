# Memory overlap map — keccak-f1600 diagonal()

Base = 736. Every MSTORE writes 32 bytes `[addr, addr+31]`.

## Critical intentional overlaps (packing tricks)

| First store | Second store | Overlap region | Effect on later LOAD |
|-------------|--------------|----------------|----------------------|
| 864 (base+128) | 856 (base+120) | 864–887 (24 bytes) | `load(864)` returns **hybrid** word, not original A |
| 824 | 856/832 | various | parity windows |
| 792 | 760/800 | various | shifted windows |
| 768 | 736/800 | various | correction windows |

The 864/856 pair is a **feature**: two values packed into one word via overlapping stores. Replacing `load(864)` with a stack-resident pre-clobber A breaks Keccak equivalence (confirmed lockstep mini-EVM).

## Hybrid formula
After `store(864, A)` then `store(856, X)`:
```
load(864) == ((X & ((1<<192)-1)) << 64) | (A & ((1<<64)-1))
```
Stack synthesis of this hybrid costs ~24 gas vs ~5 for MLOAD — not a win.

## Safe store→load pairs (no clobber between)

| addr | notes |
|------|-------|
| 800 (base+64) | store then load in carry path; only arithmetic + other loads between. Stack-keep possible but V ends at depth 4; rotate-to-top costs more gas than CALLDATASIZE+MLOAD (5 gas). |

## Unsafe (clobbered) pairs

- 864, 792, 760 — all have overlapping stores before reload

## Implication

Peephole elimination of loads in this schedule rarely wins gas and often breaks packing. A ≥410 gas step needs fewer MSTORE/MLOAD per middle round via a **new packing layout** (new cut descriptors), not stack-residency of clobbered words.
