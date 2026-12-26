// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {AaveVault, IPool, IAToken} from "../src/AaveVault.sol";

// Uses LINK: the Sepolia DAI, USDC and USDT reserves were over their supply caps.
contract AaveVaultForkTest is Test {
    address constant LINK = 0xf8Fb3713D459D7C1018BD0A49D19b4C44290EBE5;
    address constant POOL = 0x6Ae43d3271ff6888e7Fc43Fd7321a503ff738951;
    address constant ALINK = 0x3FfAf50D4F4E96eB78f2407c090b72e86eCaed24;

    AaveVault vault;
    address alice = makeAddr("alice");

    function setUp() public {
        string memory rpc = vm.envOr("SEPOLIA_RPC_URL", string(""));
        if (bytes(rpc).length == 0) vm.skip(true);
        vm.createSelectFork(rpc);
        vault = new AaveVault(IERC20(LINK), IPool(POOL), IAToken(ALINK));
        deal(LINK, alice, 1_000e18);
    }

    function test_depositAndRedeem() public {
        vm.startPrank(alice);
        IERC20(LINK).approve(address(vault), 1_000e18);
        uint256 shares = vault.deposit(1_000e18, alice);
        assertApproxEqAbs(vault.totalAssets(), 1_000e18, 100);

        skip(30 days);
        vault.redeem(shares, alice, alice);
        vm.stopPrank();

        assertGt(IERC20(LINK).balanceOf(alice), 1_000e18);
    }

    function test_twoDepositors() public {
        address bob = makeAddr("bob");
        deal(LINK, bob, 1_000e18);

        vm.startPrank(alice);
        IERC20(LINK).approve(address(vault), 1_000e18);
        uint256 aliceShares = vault.deposit(1_000e18, alice);
        vm.stopPrank();

        skip(30 days);

        vm.startPrank(bob);
        IERC20(LINK).approve(address(vault), 1_000e18);
        uint256 bobShares = vault.deposit(1_000e18, bob);
        vm.stopPrank();

        // Bob joined after yield accrued, so each of his shares cost more
        assertLt(bobShares, aliceShares);

        skip(30 days);

        vm.prank(alice);
        vault.redeem(aliceShares, alice, alice);
        vm.prank(bob);
        vault.redeem(bobShares, bob, bob);

        uint256 aliceBalance = IERC20(LINK).balanceOf(alice);
        uint256 bobBalance = IERC20(LINK).balanceOf(bob);

        // Alice was in longer, so she earned more
        assertGt(aliceBalance, bobBalance);
        assertGt(bobBalance, 1_000e18);
    }
}
