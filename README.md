# aave-erc4626-vault

src/
├── AaveERC4626Vault.sol      ← החוזה הראשי (ERC-4626 + אינטגרציה עם Aave)
└── interfaces/
    ├── IPool.sol             ← ממשק מינימלי של Aave V3 Pool
    └── IAToken.sol           ← ממשק aToken

test/
└── AaveERC4626Vault.t.sol    ← בדיקות בסיסיות

script/
└── Deploy.s.sol              ← סקריפט פריסה ל-Sepolia

README.md                     ← תוכן עניינים + פירוט מלא של כל התהליך
foundry.toml
.env.example

git add .
git commit -m "Initial Aave ERC-4626 vault implementation"
git push origin main

