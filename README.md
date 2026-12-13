# Aave ERC-4626 Vault

An [ERC-4626](https://eips.ethereum.org/EIPS/eip-4626) tokenized vault that deposits user assets into [Aave V3](https://aave.com/docs) to earn yield. Built with Foundry and deployed on the Sepolia testnet.

> ⚠️ **Learning project. Testnet only.** This code has not been audited and must not be used with real funds.

## How it works

Users deposit an underlying asset (e.g. USDC) and receive vault shares. The vault supplies the assets to the Aave V3 Pool and holds the resulting aTokens. As interest accrues, the value of each share grows, and withdrawing redeems shares for the underlying asset plus yield.

```
User ──deposit──▶ Vault (ERC-4626) ──supply──▶ Aave V3 Pool
User ◀─withdraw── Vault            ◀─withdraw── Aave V3 Pool
```

## Status

- [x] Foundry project scaffold
- [ ] Base ERC-4626 vault
- [ ] Aave V3 integration (`totalAssets`, deposit/withdraw hooks)
- [ ] Unit tests
- [ ] Fork tests on Sepolia
- [ ] Fuzz and invariant tests
- [ ] Deployment script
- [ ] CI (GitHub Actions)

## Project structure

```
src/        Vault contract and interfaces
test/       Unit, fork, fuzz and invariant tests
script/     Deployment scripts
```

## Getting started

**Requirements:** [Foundry](https://book.getfoundry.sh/getting-started/installation)

```bash
git clone https://github.com/dani5843/aave-erc4626-vault.git
cd aave-erc4626-vault
forge install
forge build
```

Create a `.env` file (it is git-ignored):

```
SEPOLIA_RPC_URL=<your Sepolia RPC URL>
```

## Testing

```bash
forge test            # unit tests
forge test --fork-url sepolia   # fork tests (requires SEPOLIA_RPC_URL)
```

## Deployment

Deployment uses Foundry keystores, so no private key is stored in the repo or in `.env`.

```bash
forge script script/Deploy.s.sol --rpc-url sepolia --account <keystore-name> --broadcast
```

## Security

Unaudited, educational code. See `SECURITY.md` for how to report an issue.

## License

MIT
