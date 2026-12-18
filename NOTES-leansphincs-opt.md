# leansphincs-144bit optimization log

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Target
- ratchet: `leansphincs-144bit-wotsc-leaf-evm`
- live frontier: **4739** (PR #883 planes)
- required for credit: **<= 3979** (min_step 760)
- hard_bound: 2500

## Experiments
| id | idea | local gas | equivalent? |
|----|------|-----------|-------------|
| winner-rebuild | PR883 planes generator | 4739 | yes |
| opt-v2 | unroll 3-step inner loop | 4739 | yes (same cost) |
| batch-or | OR all chainValues then one mask | n/a | NO |

## Notes
- 50 KECCAK (48 chain + enc + leaf) dominate.
- Further gains need denser stack schedule or cheaper destination select than BYTE tables.
- Solidity assembly path ~36k gas — not competitive.

## Next ideas
1. Fuse plane table construction with digit dilation
2. Overlap packedEnds stores with 32-byte MSTORE striping (careful with 18-byte stride)
3. Study PR 700 / 754 intermediate rungs for unused techniques
