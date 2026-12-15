// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {AaveVault} from "../src/AaveVault.sol";
import {MockERC20} from "./mocks/MockERC20.sol";

contract AaveVaultTest is Test {
    MockERC20 asset;
    AaveVault vault;
    address alice = makeAddr("alice");

    function setUp() public {
        asset = new MockERC20();
        vault = new AaveVault(asset);
        asset.mint(alice, 1000e18);
    }

    function test_DepositAndWithdraw() public {
        vm.startPrank(alice);
        asset.approve(address(vault), 100e18);

        uint256 shares = vault.deposit(100e18, alice);
        assertEq(vault.balanceOf(alice), shares);
        assertEq(vault.totalAssets(), 100e18);

        vault.withdraw(100e18, alice, alice);
        vm.stopPrank();

        assertEq(asset.balanceOf(alice), 1000e18);
        assertEq(vault.totalAssets(), 0);
    }
}
