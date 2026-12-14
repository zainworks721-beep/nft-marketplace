// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title PaymentToken
 * @notice ERC-20 test payment token (18 decimals) used to purchase NFTs on the marketplace.
 */
contract PaymentToken is ERC20, Ownable {
    error ZeroAddress();
    error ZeroAmount();

    constructor(uint256 initialSupply) ERC20("PaymentToken", "PAY") Ownable(msg.sender) {
        if (initialSupply > 0) {
            _mint(msg.sender, initialSupply);
        }
    }

    /// @notice Mint test tokens to `to` for marketplace testing and distribution.
    function mint(address to, uint256 amount) external onlyOwner {
        if (to == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();

        _mint(to, amount);
    }
}
