# Aave ERC-4626 Vault

An [ERC-4626](https://eips.ethereum.org/EIPS/eip-4626) tokenized vault that deposits user assets into [Aave V3](https://aave.com/docs) to earn yield. Built with Foundry, targeting the Sepolia testnet.

> ⚠️ **Learning project. Testnet only.** This code has not been audited and must not be used with real funds.

## How it works

Users deposit an underlying asset (e.g. USDC) and receive vault shares. The vault supplies the assets to the Aave V3 Pool and holds the resulting aTokens. As interest accrues, the value of each share grows, and withdrawing redeems shares for the underlying asset plus yield.

```
User ──deposit──▶ Vault (ERC-4626) ──supply──▶ Aave V3 Pool
User ◀─withdraw── Vault            ◀─withdraw── Aave V3 Pool
```

## Status

- [x] Foundry project scaffold
- [x] Base ERC-4626 vault (built on OpenZeppelin v5)
- [x] Basic deposit/withdraw unit test with a mock asset
- [x] CI (GitHub Actions)
- [ ] Aave V3 integration (`totalAssets`, deposit/withdraw hooks)
- [ ] Fork tests on Sepolia
- [ ] Fuzz and invariant tests
- [ ] Deployment script

## Project structure

```
src/        Vault contract
test/       Tests and mocks
script/     Deployment scripts (planned)
```

## Getting started

**Requirements:** [Foundry](https://book.getfoundry.sh/getting-started/installation)

```bash
git clone --recurse-submodules https://github.com/dani5843/aave-erc4626-vault.git
cd aave-erc4626-vault
forge build
```

Create a `.env` file (it is git-ignored):

```
SEPOLIA_RPC_URL=<your Sepolia RPC URL>
```

## Testing

```bash
forge test -vv
```

## Roadmap

Deployment to Sepolia will use Foundry keystores, so no private key is stored in the repo or in `.env`. Deployed addresses will be added here once available.

## License

MIT
