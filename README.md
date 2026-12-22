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
