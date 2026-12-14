// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {PaymentToken} from "../src/PaymentToken.sol";
import {MarketplaceNFT} from "../src/MarketplaceNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";

contract DeployNFTMarketplace is Script {
    uint256 public constant INITIAL_SUPPLY = 1_000_000 ether;

    function run()
        external
        returns (PaymentToken paymentToken, MarketplaceNFT nftCollection, NFTMarketplace marketplace)
    {
        vm.startBroadcast();
        paymentToken = new PaymentToken(INITIAL_SUPPLY);
        nftCollection = new MarketplaceNFT();
        marketplace = new NFTMarketplace(address(paymentToken), address(nftCollection));
        nftCollection.setMarketplace(address(marketplace));
        vm.stopBroadcast();
    }
}
