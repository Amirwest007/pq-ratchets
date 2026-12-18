# ethpq / pq-ratchets WIP (leansphincs-144bit-wotsc-leaf-evm)

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Status
- Local `evm-equivalence-v1` checker: **PASSED** (equivalent to reference)
- Measured exec_gas (local): **~36033**
- Live frontier: **4739** (PR #883)
- Required to credit: **<= 3979** (frontier - min_step 760)
- Portal GLP: **not yet** (needs credited rung on track)

## Files
- `research/artifacts/LeanSphincsOpt.sol` — assembly rewrite (free-memory keccak buffers, no abi.encodePacked)

## Next
Hand-tuned Yul at frontier uses "biased address planes" (see MuncleUscles/pq-ratchets#883). Further gas cuts need that style of bytecode, not Solidity alone.
