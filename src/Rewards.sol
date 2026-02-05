// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

interface ICredNFT {
    function tierId(address user) external view returns (uint8);
}

contract Rewards {
    using ECDSA for bytes32;

    error ZeroNFT();
    error NotEligible();
    error AlreadyClaimed();
    error InvalidProof();
    error InvalidSignature();

    ICredNFT public immutable nft;

    bytes32 public immutable merkleRoot;
    address public immutable signer;

    mapping(address => bool) public claimed;

    event RewardClaimed(address indexed user);

    constructor(
        address _nft,
        bytes32 _merkleRoot,
        address _signer
    ) {
        if (_nft == address(0)) revert ZeroNFT();
        nft = ICredNFT(_nft);
        merkleRoot = _merkleRoot;
        signer = _signer;
    }

    /*//////////////////////////////////////////////////////////////
                        MERKLE-BASED CLAIM
    //////////////////////////////////////////////////////////////*/
    function claimWithMerkle(bytes32[] calldata proof) external {
        if (claimed[msg.sender]) revert AlreadyClaimed();
        if (nft.tierId(msg.sender) == 0) revert NotEligible();

        bytes32 leaf = keccak256(abi.encodePacked(msg.sender));
        if (!MerkleProof.verify(proof, merkleRoot, leaf)) {
            revert InvalidProof();
        }

        claimed[msg.sender] = true;
        emit RewardClaimed(msg.sender);
    }

    /*//////////////////////////////////////////////////////////////
                     SIGNATURE-BASED CLAIM
    //////////////////////////////////////////////////////////////*/
    function claimWithSignature(bytes calldata signature) external {
        if (claimed[msg.sender]) revert AlreadyClaimed();
        if (nft.tierId(msg.sender) == 0) revert NotEligible();

        bytes32 digest = MessageHashUtils.toEthSignedMessageHash(
            keccak256(abi.encodePacked(msg.sender, address(this)))
        );

        if (digest.recover(signature) != signer) {
            revert InvalidSignature();
        }

        claimed[msg.sender] = true;
        emit RewardClaimed(msg.sender);
    }
}
