# opt-v15: dual cheap hybrid, clean stack

## Formulas
```
H  = (X << 64) | (A & M64)           # replaces load(864)
V  = H ^ S1
H2 = (V << 64) | (X >> 192)          # replaces load(832)
```

## Schedule
```
copy0 A; copy5; copy4; xor → X
dup1; swap2; push M64; and; swap1; shl64; or → X,H
copy1; xor → X,V
dup1; store(824)
swap1; shr192; swap1; shl64; or → H2
copy6; xor; store(792)
```
Ends at h=7 matching baseline. No POP.

## Result
anvil eth_call: **match** (zero + random).
estimateGas: **+552** vs baseline (not a win).

## Conclusion
Correct transformation; gas model still favors intentional memory overlap packing.
