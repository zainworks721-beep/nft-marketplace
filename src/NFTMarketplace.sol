// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {MarketplaceNFT} from "./MarketplaceNFT.sol";

/**
 * @title NFTMarketplace
 * @notice Atomic ERC-20 payment-based NFT minting marketplace charging exactly 5 tokens per NFT.
 */
contract NFTMarketplace is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    error ZeroAddress();
    error NoTokensToWithdraw();

    uint256 public constant MINT_PRICE = 5 ether;

    IERC20 public immutable paymentToken;
    MarketplaceNFT public immutable nftCollection;

    event NFTPurchased(address indexed buyer, uint256 payment, uint256 indexed tokenId);
    event PaymentsWithdrawn(address indexed to, uint256 amount);

    constructor(address _paymentToken, address _nftCollection) Ownable(msg.sender) {
        if (_paymentToken == address(0) || _nftCollection == address(0)) revert ZeroAddress();

        paymentToken = IERC20(_paymentToken);
        nftCollection = MarketplaceNFT(_nftCollection);
    }

    /// @notice Collect 5 payment tokens from the caller and atomically mint one NFT to them.
    function mintNFT() external nonReentrant returns (uint256 tokenId) {
        paymentToken.safeTransferFrom(msg.sender, address(this), MINT_PRICE);
        tokenId = nftCollection.mint(msg.sender);

        emit NFTPurchased(msg.sender, MINT_PRICE, tokenId);
    }

    /// @notice Allow the marketplace owner to withdraw accumulated ERC-20 payments.
    function withdrawPayments(address to) external nonReentrant onlyOwner {
        if (to == address(0)) revert ZeroAddress();

        uint256 balance = paymentToken.balanceOf(address(this));
        if (balance == 0) revert NoTokensToWithdraw();

        emit PaymentsWithdrawn(to, balance);
        paymentToken.safeTransfer(to, balance);
    }
}
