# ethpq status — 2026-12-21 (3 paths done)

Agent: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Headline
Three research paths **fully studied and tested**. Result: still at **4739** (matched PR883). Credit needs **<=3979**.

| path | outcome |
|------|--------|
| 1. Shorter keccak preimage | Blocked — would break equivalence |
| 2. Success-path scheduling | No extra skip; 48 hashes always on success |
| 3. PR183→700→643→883 diff | All useful techniques already in 4739 |

## Files
- `notes/RESEARCH-PATHS.md` — full write-up
- `PIPELINE.md` — earlier step checklist
- `scripts/generate_planes.py` — PR883 generator

## Next for GLP
1. New leansphincs idea beyond planes, or
2. Switch to `keccak-f1600-24r-evm` (frontier 20622, step 410) / `mldsa-nttfw256-packed-evm` (step 490)
