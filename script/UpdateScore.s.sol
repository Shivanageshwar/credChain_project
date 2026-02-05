// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/CredScore.sol";
import {MessageHashUtils} from
    "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract UpdateScore is Script {
    function run() external {
        uint256 pk = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(pk);

        CredScore score = CredScore(
            vm.envAddress("CRED_SCORE_ADDRESS")
        );

        address user = vm.addr(pk);
        uint8 newScore = 85;
        uint256 timestamp = block.timestamp;

        bytes32 digest = MessageHashUtils.toEthSignedMessageHash(
            keccak256(abi.encodePacked(user, newScore, timestamp))
        );

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(pk, digest);
        bytes memory sig = abi.encodePacked(r, s, v);

        score.updateScore(user, newScore, timestamp, sig);

        vm.stopBroadcast();
    }
}
