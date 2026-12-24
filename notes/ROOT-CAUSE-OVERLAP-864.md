# Root cause: overlapping MSTORE at 856/864

## Sequence in `diagonal()` (baseline)
```
copy(0)              # A
store(864)           # mem[864..895] = A
copy(5); copy(4); xor
store(856)           # mem[856..887] = …  OVERWRITES mem[864..887]
copy(1)
load(864)            # reads CLObbered word, not original A
xor
store(824)
```

## Why stack-resident A fails
Keeping A on the stack preserves the pre-overlap value. The algorithm **depends** on the post-overlap load. Confirmed with mini-EVM lockstep on PR943 bytecode vs opt-v4.

## Implication for gas work
Any optimization must either:
- preserve the overlap effect (e.g. still MLOAD after the clobber), or
- rewrite the packing so 856 and 864 do not share bytes, with full equivalence re-proof.

opt-v1 (DUP for dual `load(base)` at 736 in the correction window) does not hit this pattern and remains valid at 20622 gas.
