// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract CredScore {
    using ECDSA for bytes32;

    error InvalidScore();
    error StaleUpdate();
    error InvalidSignature();
    error ZeroSigner();

    address public immutable signer;

    uint256 public constant MAX_STALENESS = 1 hours;

    struct ScoreData {
        uint8 score;
        uint64 lastUpdated;
    }

    mapping(address => ScoreData) private scores;

    event ScoreUpdated(address indexed user, uint8 score, uint64 timestamp);

    constructor(address _signer) {
        if (_signer == address(0)) revert ZeroSigner();
        signer = _signer;
    }

    /// @notice Updates user credibility score using a signed off-chain attestation
    /// @dev Anyone can submit, but only a valid signer attestation is accepted
    function updateScore(
        address user,
        uint8 score,
        uint256 timestamp,
        bytes calldata signature
    ) external {
        if (score > 100) revert InvalidScore();
        if (block.timestamp > timestamp + MAX_STALENESS) revert StaleUpdate();

        bytes32 messageHash = keccak256(
            abi.encodePacked(
                user,
                score,
                timestamp,
                address(this),
                block.chainid
            )
        );

        bytes32 digest =
            MessageHashUtils.toEthSignedMessageHash(messageHash);

        if (digest.recover(signature) != signer) revert InvalidSignature();

        scores[user] = ScoreData(score, uint64(block.timestamp));
        emit ScoreUpdated(user, score, uint64(block.timestamp));
    }

    function getScore(address user) external view returns (uint8) {
        return scores[user].score;
    }

   function getScoreData(address user)
    external
    view
    returns (uint8 score, uint64 lastUpdated)
{
    ScoreData memory data = scores[user];
    return (data.score, data.lastUpdated);
}


    function isFresh(address user) external view returns (bool) {
        return block.timestamp - scores[user].lastUpdated <= MAX_STALENESS;
    }
}
