// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

interface ICredScore {
    function getScore(address user) external view returns (uint8);
}

contract CredNFT is ERC721 {
    /*//////////////////////////////////////////////////////////////
                                ERRORS
    //////////////////////////////////////////////////////////////*/
    error AlreadyMinted();
    error ZeroScoreContract();
    error InsufficientScore();
    error NonExistentToken();

    /*//////////////////////////////////////////////////////////////
                                STORAGE
    //////////////////////////////////////////////////////////////*/
    ICredScore public immutable scoreContract;
    mapping(address => bool) public minted;

    uint8 public constant MIN_SCORE_TO_MINT = 20;

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/
    event CredNFTMinted(address indexed user, uint8 score);

    constructor(address _score) ERC721("CredChain NFT", "CRED") {
        if (_score == address(0)) revert ZeroScoreContract();
        scoreContract = ICredScore(_score);
    }

    function mint() external {
        if (minted[msg.sender]) revert AlreadyMinted();

        uint8 score = scoreContract.getScore(msg.sender);
        if (score < MIN_SCORE_TO_MINT) revert InsufficientScore();

        minted[msg.sender] = true;
        _mint(msg.sender, uint256(uint160(msg.sender)));

        emit CredNFTMinted(msg.sender, score);
    }

    /// 0 = Bronze, 1 = Silver, 2 = Gold
    function tierId(address user) public view returns (uint8) {
        uint8 score = scoreContract.getScore(user);

        if (score >= 71) return 2;
        if (score >= 31) return 1;
        return 0;
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override
        returns (string memory)
    {
        if (_ownerOf(tokenId) == address(0)) revert NonExistentToken();

        address user = address(uint160(tokenId));
        uint8 tier = tierId(user);

        if (tier == 2) return "ipfs://gold.json";
        if (tier == 1) return "ipfs://silver.json";
        return "ipfs://bronze.json";
    }
}

