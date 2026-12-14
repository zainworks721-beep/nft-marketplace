// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MarketplaceNFT
 * @notice ERC-721 NFT collection whose minting is exclusively restricted to the authorized marketplace.
 */
contract MarketplaceNFT is ERC721, Ownable {
    error ZeroAddress();
    error UnauthorizedMinter();

    address public marketplace;
    uint256 private _nextTokenId = 1;

    event MarketplaceUpdated(address indexed marketplace);
    event NFTMinted(address indexed to, uint256 indexed tokenId);

    constructor() ERC721("MarketplaceNFT", "MNFT") Ownable(msg.sender) {}

    /// @notice Set the authorized marketplace address allowed to mint NFTs.
    function setMarketplace(address _marketplace) external onlyOwner {
        if (_marketplace == address(0)) revert ZeroAddress();

        marketplace = _marketplace;
        emit MarketplaceUpdated(_marketplace);
    }

    /// @notice Mint a new NFT with an incrementing token ID to `to`. Callable only by the marketplace.
    function mint(address to) external returns (uint256 tokenId) {
        if (msg.sender != marketplace) revert UnauthorizedMinter();
        if (to == address(0)) revert ZeroAddress();

        tokenId = _nextTokenId++;
        emit NFTMinted(to, tokenId);

        _safeMint(to, tokenId);
    }

    /// @notice Returns the total number of NFTs minted so far.
    function totalMinted() external view returns (uint256) {
        return _nextTokenId - 1;
    }
}
