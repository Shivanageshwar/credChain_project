// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/CredScore.sol";
import "../src/CredNFT.sol";
import "../src/Rewards.sol";

contract Deploy is Script {
    function run() external {
        vm.startBroadcast();

        // Trusted signer (same one used for score updates & rewards)
        address signer = msg.sender;

        // Deploy CredScore
        CredScore score = new CredScore(signer);

        //  Deploy CredNFT (depends on CredScore)
        CredNFT nft = new CredNFT(address(score));

        // Deploy Rewards (signature-based mode)
        Rewards rewards = new Rewards(
            address(nft),
            bytes32(0), // merkle root unused
            signer
        );

        vm.stopBroadcast();
    }
}
