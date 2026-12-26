// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {AaveVault, IPool, IAToken} from "../src/AaveVault.sol";

contract AaveVaultForkTest is Test {
    address constant DAI = 0xFF34B3d4Aee8ddCd6F9AFFFB6Fe49bD371b8a357;
    address constant POOL = 0x6Ae43d3271ff6888e7Fc43Fd7321a503ff738951;
    address constant ADAI = 0x29598b72eb5CeBd806C5dCD549490FdA35B13cD8;

    AaveVault vault;
    address alice = makeAddr("alice");

    function setUp() public {
        string memory rpc = vm.envOr("SEPOLIA_RPC_URL", string(""));
        if (bytes(rpc).length == 0) vm.skip(true);
        vm.createSelectFork(rpc);
        vault = new AaveVault(IERC20(DAI), IPool(POOL), IAToken(ADAI));
        deal(DAI, alice, 1_000e18);
    }

    function test_depositAndRedeem() public {
        vm.startPrank(alice);
        IERC20(DAI).approve(address(vault), 1_000e18);
        uint256 shares = vault.deposit(1_000e18, alice);
        assertApproxEqAbs(vault.totalAssets(), 1_000e18, 2);

        skip(30 days);
        vault.redeem(shares, alice, alice);
        vm.stopPrank();

        assertGt(IERC20(DAI).balanceOf(alice), 1_000e18);
    }
}
