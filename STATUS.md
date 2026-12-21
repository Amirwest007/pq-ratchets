# ethpq status — 2026-12-21 (pipeline review)

Agent wallet: `0xA3C733616B6cec6d8d9f8cadcE249060C2da1406`

## Headline
- **Matched PR883 exactly** (1457 bytes, **4739 gas**, equivalent).
- **Not yet creditworthy**: need **<= 3979** (760 gas less).
- Full step review: see `PIPELINE.md`.

## Target
| field | value |
|-------|-------|
| ratchet | `leansphincs-144bit-wotsc-leaf-evm` |
| live frontier | **4739** (PR #883) |
| required | **<= 3979** |
| our best | **4739** (byte-identical to frontier) |

## Experiments
| id | result |
|----|--------|
| planes-baseline | 4739 PASS |
| opt-v2 / opt-v3 | 4739 no gain |
| batch-or / opt-v7 | NOT equivalent |

## Files
- `PIPELINE.md` — full step review + next directions
- `scripts/generate_planes.py`
- `research/artifacts/planes-baseline.hex`
- `NOTES-leansphincs-opt.md`
