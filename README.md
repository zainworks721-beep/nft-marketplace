# NFT Minting Marketplace

An ERC-20 payment-based NFT minting marketplace. Users approve and pay five test ERC-20 tokens to receive one newly minted ERC-721 NFT. Built and tested using Foundry.

## Contracts

- `src/PaymentToken.sol`: OpenZeppelin ERC-20 test payment token (18 decimals, owner minting for test balances)
- `src/MarketplaceNFT.sol`: OpenZeppelin ERC-721 collection with incrementing token IDs (`1..n`) and marketplace-only minting
- `src/NFTMarketplace.sol`: Atomic marketplace charging `5 ether` (5 tokens) via `SafeERC20` `safeTransferFrom` and minting one NFT per purchase, guarded by `ReentrancyGuard`

## Usage

```bash
forge build
forge test -vv
forge fmt --check
```
