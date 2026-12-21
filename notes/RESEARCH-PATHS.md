# Research paths execution log — 2026-12-21

## Path 1 — Shorter keccak preimage

### Spec (Reference.sol)
- Encoding hash: `abi.encodePacked(bytes18(pubSeed), bytes32(adrs|type7), bytes18(msgDigest), uint32(counter))` = **72 bytes**
- Chain step: `abi.encodePacked(bytes18(seed), bytes32(chainAdrs|step), bytes18(y))` = **68 bytes**
- Leaf: `abi.encodePacked(bytes18(seed), bytes32(adrs|type1), packedEnds[288])` = **338 bytes**

### Finding
Hash outputs must match the reference bit-for-bit. Changing preimage length or layout changes keccak output → **NOT equivalent**.
Padding to 96 bytes would only increase gas. Packing into 32 bytes would change the function.

### Result
**Blocked by equivalence.** Floor ≈ 50 * (30 + 6*3) = 2400 gas from keccak alone (68-byte inputs use 3 words).

## Path 2 — Success-path-only scheduling

### Metric rule
`exec_gas` = max over **feasible successful** paths only. Reject paths do not set the metric.

### Finding
- All accepted WOTS+C inputs still execute **48 chain hashes + 1 enc + 1 leaf** (reference always loops s=0..2).
- Digit only selects keep vs update (or dest 50 vs 114 in PR883); it does not skip keccak.
- Worst-case successful path includes d=0 for all chains → every hash writes live node.
- Deferred guards (PR700 style) already essentially present in PR883: one accumulated flag, one JUMPI.
- Optimizing only the d=0 path can make d=3 the new worst case; both must stay cheap.

### Experiments
- skip OR for chain index 0: no measurable change
- CALLDATACOPY cache of chainValues: **broke equivalence** (memory clash with preimage window)
- batch OR of destinations: **broke equivalence**

### Result
**No additional skip available on success paths** without a new algebraic rewrite of the walk.

## Path 3 — Diff PR183 → PR700 → PR643 → PR883

| PR | gas | technique | absorbed into 4739? |
|----|-----|-----------|---------------------|
| 183 | 5716 | single 68-byte buffer, stack digit | yes |
| 700 | 4886 | conditional store, SWAR addresses, deferred guards | yes |
| 643 | 4765* | paired digit dispatch | *reported; planes beat it |
| 883 | 4739 | biased digit planes for all 3 steps | **current frontier** |

### Unused ideas checked
1. Paired dispatch (643): still 48 hashes; overhead vs BYTE planes not better.
2. Two-stage digit spread only: 4-stage [8,4,2,1] already minimal SWAR for 2-bit→byte.
3. Stack-only XOR keep (reference form): more ops than BYTE+MSTORE to 50/114.

### Result
**No leftover technique from the PR chain clearly yields another 760 gas.**

## Live frontiers (ethpq.org, 2026-12-21)
| ratchet | frontier | baseline | min_step |
|---------|----------|----------|----------|
| leansphincs-144bit-wotsc-leaf-evm | **4739** | 75701 | 760 |
| sphincs-fors-wots-evm | 15519 | 138223 | 1380 |
| keccak-f1600-24r-evm | 20622 | 40948 | 410 |

## Combined conclusion
Matched frontier (byte-identical to PR883). Credit needs <=3979. Gap is structural. Parallel option: switch to keccak-f1600 (step 410) or mldsa-nttfw (step 490) while monitoring leansphincs.

## Measurements
- Local pnp check: planes baseline **4739 PASS**
- Bytecode: 1457 bytes, == PR883 artifact
