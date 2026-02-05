// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/CredScore.sol";
import "../src/CredNFT.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract DemoFlow is Script {
    using MessageHashUtils for bytes32;
    uint256 internal signerKey;
    address internal signer;

    function run() external {
        // ---------------------------------------------------------
        // Setup
        // ---------------------------------------------------------
        signerKey = vm.envUint("SIGNER_PRIVATE_KEY");
        signer = vm.addr(signerKey);

        vm.startBroadcast();

        // Deploy contracts
        CredScore score = new CredScore(signer);
        CredNFT nft = new CredNFT(address(score));

        address user = msg.sender;

        vm.stopBroadcast();

        // ---------------------------------------------------------
        // 1. Low score → mint should FAIL
        // ---------------------------------------------------------
        _updateScore(score, user, 15);
        vm.startBroadcast();
        try nft.mint() {
            revert("Mint should have failed");
        } catch {}
        vm.stopBroadcast();

        // ---------------------------------------------------------
        // 2. Score improves → mint succeeds
        // ---------------------------------------------------------
        _updateScore(score, user, 40);
        vm.startBroadcast();
        nft.mint();
        vm.stopBroadcast();

        // ---------------------------------------------------------
        // 3. Score improves again → tier upgrades
        // ---------------------------------------------------------
        _updateScore(score, user, 85);

        uint8 tier = nft.tierId(user);
        require(tier == 2, "User should be Gold");
    }

    function _updateScore(
        CredScore score,
        address user,
        uint8 newScore
    ) internal {
        uint256 timestamp = block.timestamp;

        bytes32 digest = keccak256(
            abi.encodePacked(user, newScore, timestamp)
        ).toEthSignedMessageHash();
        

        (uint8 v, bytes32 r, bytes32 s) =
            vm.sign(signerKey, digest);

        bytes memory signature = abi.encodePacked(r, s, v);

        vm.startBroadcast();
        score.updateScore(user, newScore, timestamp, signature);
        vm.stopBroadcast();
    }
}
