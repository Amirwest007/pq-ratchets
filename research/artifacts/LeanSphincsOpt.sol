// SPDX-License-Identifier: MIT
// Upstream: leanEthereum/leanVM@b813e6792f81be77b6b6bef8baae539a0426fe48 formal/Statement/LeanSphincs.lean (MIT).
// Work-in-progress candidate for leansphincs-144bit-wotsc-leaf-evm.
// Local evm-equivalence-v1 checker: PASSED. Metric ~36033 gas (frontier ~4739; need <=3979).
pragma solidity 0.8.37;

contract LeanSphincs144BitWotsCLeafOpt {
    function verifyWotsC144(
        bytes32 pubSeed,
        uint256 layerTreeKeyAdrs,
        bytes32 msgDigest,
        uint256 counter,
        bytes32[16] calldata chainValues
    ) external pure returns (bytes32 otsLeaf, bool validSum) {
        assembly {
            let low112 := 0xffffffffffffffffffffffffffff
            if and(pubSeed, low112) { revert(0, 0) }
            if and(msgDigest, low112) { revert(0, 0) }
            if and(layerTreeKeyAdrs, 0xffffffff00000000ffffffffffffffff) { revert(0, 0) }
            if shr(32, counter) { revert(0, 0) }

            let mem := mload(0x40)
            mstore(mem, pubSeed)
            mstore(add(mem, 18), or(layerTreeKeyAdrs, shl(96, 7)))
            mstore(add(mem, 50), msgDigest)
            mstore(add(mem, 68), shl(224, counter))
            let enc := keccak256(mem, 72)

            let packed := add(mem, 0x100)
            for { let z := 0 } lt(z, 288) { z := add(z, 32) } { mstore(add(packed, z), 0) }

            let digitSum := 0
            for { let i := 0 } lt(i, 16) { i := add(i, 1) } {
                let cv := calldataload(add(chainValues, mul(i, 32)))
                if and(cv, low112) { revert(0, 0) }
                let d := and(shr(sub(254, mul(2, i)), enc), 3)
                digitSum := add(digitSum, d)
                let y := cv
                let chainAdrs := or(layerTreeKeyAdrs, shl(32, i))
                for { let s := 0 } lt(s, 3) { s := add(s, 1) } {
                    mstore(mem, pubSeed)
                    mstore(add(mem, 18), or(chainAdrs, s))
                    mstore(add(mem, 50), y)
                    let next := and(keccak256(mem, 68), not(low112))
                    let keep := div(sub(add(s, 4), d), 4)
                    y := xor(y, and(xor(y, next), sub(0, keep)))
                }
                let dst := add(packed, mul(i, 18))
                for { let b := 0 } lt(b, 18) { b := add(b, 1) } {
                    mstore8(add(dst, b), byte(b, y))
                }
            }
            validSum := eq(digitSum, 24)
            mstore(mem, pubSeed)
            mstore(add(mem, 18), or(layerTreeKeyAdrs, shl(96, 1)))
            let leafBase := add(mem, 50)
            for { let z := 0 } lt(z, 288) { z := add(z, 32) } {
                mstore(add(leafBase, z), mload(add(packed, z)))
            }
            otsLeaf := and(keccak256(mem, 338), not(low112))
        }
    }
}
