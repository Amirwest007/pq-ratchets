# opt-v11: stack hybrid without store(864)

## Code change
Replace:
```
copy(0); store(864); copy(5); copy(4); xor; store(856); copy(1); load(864); xor; store(824)
```
With:
```
copy(0); copy(5); copy(4); xor; dup; store(856);
push(mask192); and; shl(64); swap1; push(M64); and; or;
copy(1); xor; store(824)
```

## Results
- anvil eth_call: **match** baseline (zero and random inputs)
- bytecode 23,296 B vs 22,512 B (+784)
- opt-v9 (keep both stores) pnp metric **21,174** vs frontier **20,622**

## Lesson
Hybrid is correct; gas model still favors the original overlap+MLOAD packing until more loads of the 856 window are removed in the same change.
