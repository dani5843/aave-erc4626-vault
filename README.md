# Aave ERC4626 Vault

An ERC4626 vault that supplies deposited assets to Aave V3 on Sepolia.
This is a learning project and has not been audited.

## Test

Requires Foundry. Set `SEPOLIA_RPC_URL` in `.env`, then run:

```bash
forge test -vv
```

The fork test deposits 1,000 LINK, advances time by 30 days, redeems,
and checks that more LINK comes back than was deposited.
Without `SEPOLIA_RPC_URL` the test is skipped.

## Why LINK

When checked, the Sepolia DAI, USDC and USDT reserves were over their
supply caps. LINK had no supply cap.

## Known limitation

Aave's index-based accounting can round the aToken balance down by a few
wei, while shares are minted for the full deposit amount. The test allows
a difference of up to 100 wei.

## How it works

- `deposit` / `mint`: the vault takes the asset and supplies it to Aave.
- `totalAssets`: the vault's aToken balance, so interest raises the share value.
- `withdraw` / `redeem`: the vault burns shares and Aave sends the asset to the receiver.
- The constructor rejects an aToken that does not match the asset and pool.

`maxDeposit` and `maxWithdraw` do not account for Aave supply caps,
pauses or available liquidity.

## Two depositors

A second fork test checks that a later depositor gets fewer shares for the
same amount, and that the earlier depositor ends up with more LINK.

## Deployment (Sepolia)

Verified contract:
[0x3D35e20834e80d0b65eAdfE6037B936f36b6Ae88](https://sepolia.etherscan.io/address/0x3D35e20834e80d0b65eAdfE6037B936f36b6Ae88#code)

## Security Considerations

- **Asset validation:** the constructor rejects an aToken that does not match
  the asset and pool.
- **Reentrancy:** the deposit and withdraw paths are `nonReentrant`. No test
  simulates a reentrant call yet.
- **Share manipulation:** a fork test covers one donation attack scenario and
  checks that the attacker does not profit.
- **Aave failures:** tests mock a reverting `supply` and `withdraw`, and check
  that the user keeps their LINK or shares.
- **Access control:** the vault has no admin functions. A test checks that a
  stranger cannot redeem another user's shares.
- **Yield:** interest depends on borrowing activity in Aave and is not
  guaranteed. Tests that expect a gain rely on the forked market state.

This project has not been audited and should not be used with real funds.
