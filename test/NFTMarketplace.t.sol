// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/IERC6093.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {PaymentToken} from "../src/PaymentToken.sol";
import {MarketplaceNFT} from "../src/MarketplaceNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";

contract NFTMarketplaceTest is Test {
    PaymentToken public paymentToken;
    MarketplaceNFT public nftCollection;
    NFTMarketplace public marketplace;

    uint256 public constant MINT_PRICE = 5 ether;
    uint256 public constant ALICE_INITIAL_BALANCE = 25 ether;

    address public owner = makeAddr("owner");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");
    address public attacker = makeAddr("attacker");

    function setUp() public {
        vm.startPrank(owner);
        paymentToken = new PaymentToken(1_000_000 ether);
        nftCollection = new MarketplaceNFT();
        marketplace = new NFTMarketplace(address(paymentToken), address(nftCollection));
        nftCollection.setMarketplace(address(marketplace));

        paymentToken.mint(alice, ALICE_INITIAL_BALANCE);
        vm.stopPrank();
    }

    function test_AliceReceivesERC20Tokens() public view {
        assertEq(paymentToken.decimals(), 18);
        assertEq(paymentToken.balanceOf(alice), ALICE_INITIAL_BALANCE);
        assertEq(marketplace.MINT_PRICE(), 5 ether);
    }

    function test_AliceApprovesFiveTokens() public {
        vm.prank(alice);
        bool ok = paymentToken.approve(address(marketplace), MINT_PRICE);

        assertTrue(ok);
        assertEq(paymentToken.allowance(alice, address(marketplace)), MINT_PRICE);
    }

    function test_AliceSuccessfullyMintsNFTWithExactTokenAccounting() public {
        vm.startPrank(alice);
        paymentToken.approve(address(marketplace), MINT_PRICE);

        vm.expectEmit(true, true, false, true, address(marketplace));
        emit NFTMarketplace.NFTPurchased(alice, MINT_PRICE, 1);

        uint256 tokenId = marketplace.mintNFT();
        vm.stopPrank();

        assertEq(tokenId, 1);
        assertEq(paymentToken.balanceOf(address(marketplace)), MINT_PRICE);
        assertEq(paymentToken.balanceOf(alice), ALICE_INITIAL_BALANCE - MINT_PRICE);
        assertEq(nftCollection.balanceOf(alice), 1);
        assertEq(nftCollection.ownerOf(tokenId), alice);
        assertEq(paymentToken.allowance(alice, address(marketplace)), 0);
    }

    function test_TokenIdsIncrementCorrectly() public {
        vm.prank(owner);
        paymentToken.mint(bob, 10 ether);

        vm.startPrank(alice);
        paymentToken.approve(address(marketplace), 10 ether);
        uint256 firstId = marketplace.mintNFT();
        uint256 secondId = marketplace.mintNFT();
        vm.stopPrank();

        vm.startPrank(bob);
        paymentToken.approve(address(marketplace), MINT_PRICE);
        uint256 thirdId = marketplace.mintNFT();
        vm.stopPrank();

        assertEq(firstId, 1);
        assertEq(secondId, 2);
        assertEq(thirdId, 3);
        assertEq(nftCollection.ownerOf(1), alice);
        assertEq(nftCollection.ownerOf(2), alice);
        assertEq(nftCollection.ownerOf(3), bob);
        assertEq(nftCollection.totalMinted(), 3);
        assertEq(paymentToken.balanceOf(address(marketplace)), 15 ether);
    }

    function test_InsufficientAllowanceReverts() public {
        vm.startPrank(alice);
        paymentToken.approve(address(marketplace), 4 ether);

        vm.expectRevert(
            abi.encodeWithSelector(
                IERC20Errors.ERC20InsufficientAllowance.selector, address(marketplace), 4 ether, MINT_PRICE
            )
        );
        marketplace.mintNFT();
        vm.stopPrank();

        assertEq(paymentToken.balanceOf(address(marketplace)), 0);
        assertEq(nftCollection.totalMinted(), 0);
    }

    function test_InsufficientBalanceReverts() public {
        vm.prank(owner);
        paymentToken.mint(bob, 3 ether);

        vm.startPrank(bob);
        paymentToken.approve(address(marketplace), MINT_PRICE);

        vm.expectRevert(
            abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, bob, 3 ether, MINT_PRICE)
        );
        marketplace.mintNFT();
        vm.stopPrank();

        assertEq(paymentToken.balanceOf(address(marketplace)), 0);
        assertEq(nftCollection.totalMinted(), 0);
    }

    function test_UnauthorizedUsersCannotDirectlyMintNFTs() public {
        vm.prank(attacker);
        vm.expectRevert(MarketplaceNFT.UnauthorizedMinter.selector);
        nftCollection.mint(attacker);

        // Even the collection owner cannot bypass the marketplace authorization check.
        vm.prank(owner);
        vm.expectRevert(MarketplaceNFT.UnauthorizedMinter.selector);
        nftCollection.mint(owner);
    }

    function test_OwnerCanWithdrawCollectedPayments() public {
        vm.startPrank(alice);
        paymentToken.approve(address(marketplace), MINT_PRICE);
        marketplace.mintNFT();
        vm.stopPrank();

        uint256 ownerBalanceBefore = paymentToken.balanceOf(owner);

        vm.prank(owner);
        marketplace.withdrawPayments(owner);

        assertEq(paymentToken.balanceOf(address(marketplace)), 0);
        assertEq(paymentToken.balanceOf(owner), ownerBalanceBefore + MINT_PRICE);
    }

    function test_NonOwnerCannotWithdrawOrConfigureMarketplace() public {
        vm.prank(attacker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, attacker));
        marketplace.withdrawPayments(attacker);

        vm.prank(attacker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, attacker));
        nftCollection.setMarketplace(attacker);
    }
}
