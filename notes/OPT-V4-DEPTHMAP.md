# opt-v4: diagonal depth map

## Height trace (baseline, start h=7)
After each of the first stores height returns to 7:
- copy(0)→8, store(864)→7
- copy(5),copy(4),xor,store(856)→7
- copy(1),load(864),xor,store(824)→7

`copy(slot)` uses `dup(h - slot)` — **slot is index from bottom**, so an extra temporary on top does not renumber S0..S6.

## Proposed rewrite
Keep A on top across `store(864)`, then `copy(1); swap(1); xor` instead of `load(864)`.
Symbolic values for mem[864], mem[856], mem[824] and final stack S0..S6 match baseline.

## Failure mode
Full `generate()` bytecode fails anvil eth_call vs baseline (first differing output word on zero input). `pnp check` reports NOT Keccak-f[1600].
opt-v1 (only dual `load(base)`→DUP in the carry correction) remains equivalent at 20622 gas.

## Next
1. Value-level simulate entire `diagonal` including carry branches and all `mul`/`shl` lanes
2. Diff mem[864] readers outside the immediate pair (stage cuts / later rounds)
3. Consider re-emitting with PC_WIDTHS recomputed for the new layout
