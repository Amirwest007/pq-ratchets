# opt-v3 log (failed equivalence)

## Intent
After `copy(0)` of word A, `dup` before `store(base+128)` so A remains on the stack; replace the following `load(base+128)` with `swap`+`xor`.

## Result
Generator produced 22,466-byte runtime and 25 cuts, but local checker:

```
NOT Keccak-f[1600] on revm
```

Stack depth after the early XOR/store chain did not match the original schedule for later `copy(n)` indices in `diagonal()`.

## Lesson
Any removal of an intermediate store in this straight-line schedule must rebuild the entire depth map for the rest of the round, then re-verify against the Python reference before `pnp check`.
