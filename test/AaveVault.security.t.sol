// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AaveVaultForkTest} from "./AaveVault.fork.t.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IPool} from "../src/AaveVault.sol";

contract AaveVaultSecurityTest is AaveVaultForkTest {
    address bob = makeAddr("bob");

    function _deposit(address user, uint256 amount) internal returns (uint256 shares) {
        vm.startPrank(user);
        IERC20(LINK).approve(address(vault), amount);
        shares = vault.deposit(amount, user);
        vm.stopPrank();
    }

    function test_strangerCannotRedeem() public {
        uint256 shares = _deposit(alice, 1_000e18);

        vm.prank(bob);
        vm.expectRevert();
        vault.redeem(shares, bob, alice);
    }

    function test_donationAttackIsNotProfitable() public {
        // bob is the attacker: small deposit, then a large donation
        deal(LINK, bob, 1_000e18 + 1e6);
        uint256 bobShares = _deposit(bob, 1e6);
        vm.startPrank(bob);
        IERC20(LINK).approve(POOL, 1_000e18);
        IPool(POOL).supply(LINK, 1_000e18, address(vault), 0);
        vm.stopPrank();

        uint256 aliceShares = _deposit(alice, 1_000e18);

        vm.prank(bob);
        vault.redeem(bobShares, bob, bob);
        vm.prank(alice);
        vault.redeem(aliceShares, alice, alice);

        assertLe(IERC20(LINK).balanceOf(bob), 1_000e18 + 1e6);
        assertGe(IERC20(LINK).balanceOf(alice), 999e18);
    }

    function test_depositFailsWhenAaveRejects() public {
        vm.mockCallRevert(POOL, abi.encodeWithSelector(IPool.supply.selector), "paused");

        vm.startPrank(alice);
        IERC20(LINK).approve(address(vault), 1_000e18);
        vm.expectRevert();
        vault.deposit(1_000e18, alice);
        vm.stopPrank();

        assertEq(IERC20(LINK).balanceOf(alice), 1_000e18);
    }

    function test_failedWithdrawKeepsShares() public {
        uint256 shares = _deposit(alice, 1_000e18);
        vm.mockCallRevert(POOL, abi.encodeWithSelector(IPool.withdraw.selector), "no liquidity");

        vm.prank(alice);
        vm.expectRevert();
        vault.redeem(shares, alice, alice);

        assertEq(vault.balanceOf(alice), shares);
    }
}
