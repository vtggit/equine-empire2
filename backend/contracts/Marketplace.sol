
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Marketplace {
    mapping(address => uint256) public balances;

    function addBalance(address user, uint256 amount) public {
        balances[user] += amount;
    }

    function getBalance(address user) public view returns (uint256) {
        return balances[user];
    }
}
