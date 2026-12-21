# opt-v1 log

## Change
In `diagonal()`, for both `carry` and non-carry branches:

```python
# before
e.load(base); e.shl(1)
e.load(base); e.shr(63)

# after
e.load(base); e.dup(1); e.shl(1); e.swap(1); e.shr(63)
```

## Result
- Runtime 22,512 → 22,466 bytes
- `pnp check` localChecker **passed**
- metric_value **20622** (unchanged)
- Source rebuild matches

## Why gas flat
Warm MLOAD is 3 gas; DUP1 is 3 gas; saving one PUSH2 (3) is offset by SWAP1 (3) on this formulation. Net ~0 on the measured worst-case path.
