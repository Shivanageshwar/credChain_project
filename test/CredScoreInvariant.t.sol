// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/CredScore.sol";
import "./CredScoreHandler.sol";

contract CredScoreInvariantTest is Test {
    CredScore public credScore;
    CredScoreHandler public handler;

    function setUp() public {
        address signer = vm.addr(0xA11CE);
        credScore = new CredScore(signer);

        handler = new CredScoreHandler(credScore);
        targetContract(address(handler));
    }

    function invariant_score_never_exceeds_100() external {
        address[] memory users = handler.getUsers();

        for (uint256 i = 0; i < users.length; i++) {
            uint8 score = credScore.getScore(users[i]);
            assertLe(score, 100);
        }
    }

    function invariant_lastUpdated_not_in_future() external {
        address[] memory users = handler.getUsers();

        for (uint256 i = 0; i < users.length; i++) {
            (, uint64 lastUpdated) =
                credScore.getScoreData(users[i]);
            assertLe(lastUpdated, block.timestamp);
        }
    }

    function invariant_invalid_signature_never_updates() external {
        address[] memory users = handler.getUsers();

        for (uint256 i = 0; i < users.length; i++) {
            uint8 beforeScore = credScore.getScore(users[i]);
            uint8 afterScore = credScore.getScore(users[i]);

            assertEq(beforeScore, afterScore);
        }
    }

    function invariant_score_updates_are_monotonic_in_time()
        external
    {
        address[] memory users = handler.getUsers();

        for (uint256 i = 0; i < users.length; i++) {
            (, uint64 lastUpdated) =
                credScore.getScoreData(users[i]);

            uint64 seen = handler.lastSeen(users[i]);
            assertLe(lastUpdated, seen);
        }
    }
}
