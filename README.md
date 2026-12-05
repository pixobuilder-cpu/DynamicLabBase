# DynamicLab Base — Programmable Music & Hybrid On-Chain NFTs

Hybrid audiovisual smart contract architecture deployed on **Base Mainnet**, combining **100% on-chain Base64 rendering** (HTML5 audio player + generative acoustic SVG) with **permanent, lossless storage on Arweave via Irys**.

## Deployments (Base Mainnet)

### v2 — Space Drum Limited Edition (50 Units)

| Component | Identifier / Address |
| :--- | :--- |
| **Contract (`SpaceDrumNFT` Limited)** | `0xe0E0b0636E191888ebDCC97cA49554252F74FC43` |
| **Network** | Base Mainnet (Chain ID: `8453`) |
| **Verification** | BaseScan Verified (Exact Match) |
| **Supply Cap** | Hard-capped at `MAX_SUPPLY = 50` (`#1` to `#50`) |
| **Sale Format** | Direct fixed-price Seaport listings on OpenSea (`0.005 ETH` / unit) |

### v1 — Lab Genesis Proof-of-Concept

| Component | Identifier / Address |
| :--- | :--- |
| **Contract (`SpaceDrumNFT`)** | `0x654369f131f31A8A4fE1445E61c6698477bF8555` |
| **Network** | Base Mainnet (Chain ID: `8453`) |
| **Verification** | BaseScan Verified (Exact Match) |
| **Live Marketplace** | OpenSea — Space Drum On-Chain #2 |

## Permanent Media Anchors (Irys / Arweave)
* **Limited Edition Cover Art (`image/jpeg`):** `8s28GWGctZyxMGoJFkqahUNvuRDzCrtjgCBLPRQaUuf3`
* **Genesis Cosmic Cover Art (`image/jpeg`):** `6BUsJVARAXMdHmTSfqHbLrA7uJCSoCvQFXx4r6WKgu5t`
* **320kbps Stream (`audio/mpeg`):** `4t2MU7zH9BSF982AKM7fXPJekttu2oPYgjKMD4ERH5V4`
* **44.1kHz Studio Master (`audio/wav`):** `7GLkYwGFFeqjjuqe5g9CygtcvfaTxyjZ61osxC2rpEVM`

## Key Features
* **Zero External Metadata Servers:** `tokenURI(uint256)` dynamically encodes full JSON metadata into `data:application/json;base64,...`.
* **Embedded On-Chain HTML5 Audio Player:** `renderPlayer(uint256)` outputs a responsive `data:text/html;base64,...` player compatible with OpenSea, Zora, and mobile wallets.
* **Dynamic Visual Toggle (EIP-4906):** Token holders can switch on-chain at any time via `toggleVisualMode(uint256)` between the permanent Irys cover artwork and the deterministic Base64 acoustic SVG (`renderSvg(uint256)`).
* **EVM Bytecode Optimized (< 24KB):** Built with Foundry and Solady (`ERC721`, `Base64`, `LibString`, `Ownable`) — runtime size `10,001 bytes`.

## Build & Test
```bash
forge build --sizes
forge test -vv --gas-report
```
