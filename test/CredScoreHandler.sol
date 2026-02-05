// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/CredScore.sol";
import {MessageHashUtils} from
    "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract CredScoreHandler is Test {
    using MessageHashUtils for bytes32;

    CredScore public credScore;

    uint256 private signerKey;
    address public signer;

    address[] public users;

    mapping(address => uint64) public lastSeen;

    constructor(CredScore _credScore) {
        credScore = _credScore;

        signerKey = 0xA11CE;
        signer = vm.addr(signerKey);

        for (uint256 i = 1; i <= 5; i++) {
            users.push(address(uint160(i)));
        }
    }

    /*//////////////////////////////////////////////////////////////
                            VALID UPDATE
    //////////////////////////////////////////////////////////////*/
    function updateScore(
        uint8 userIndex,
        uint8 score,
        uint256 timeOffset
    ) external {
        address user = users[userIndex % users.length];

        uint256 timestamp =
            block.timestamp - (timeOffset % 2 hours);

        bytes32 digest =
            keccak256(abi.encodePacked(user, score, timestamp))
                .toEthSignedMessageHash();

        (uint8 v, bytes32 r, bytes32 s) =
            vm.sign(signerKey, digest);

        bytes memory signature = abi.encodePacked(r, s, v);

        try credScore.updateScore(user, score, timestamp, signature) {
            lastSeen[user] = uint64(block.timestamp);
        } catch {
            // expected sometimes
        }
    }

    /*//////////////////////////////////////////////////////////////
                        INVALID SIGNATURE PATH
    //////////////////////////////////////////////////////////////*/
    function invalidUpdate(
        uint8 userIndex,
        uint8 score
    ) external {
        address user = users[userIndex % users.length];

        bytes32 digest =
            keccak256(abi.encodePacked(user, score, block.timestamp))
                .toEthSignedMessageHash();

        // sign with WRONG key
        (uint8 v, bytes32 r, bytes32 s) =
            vm.sign(0xBEEF, digest);

        bytes memory signature = abi.encodePacked(r, s, v);

        try credScore.updateScore(
            user,
            score,
            block.timestamp,
            signature
        ) {
            revert("invalid signature should not succeed");
        } catch {
            // correct path
        }
    }

    function getUsers() external view returns (address[] memory) {
        return users;
    }

}
