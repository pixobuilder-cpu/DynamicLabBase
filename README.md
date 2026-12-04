# DynamicLab Base — Programmable Music & Hybrid On-Chain NFTs

Hybrid audiovisual smart contract architecture deployed on **Base Mainnet**, combining **100% on-chain Base64 rendering** (HTML5 audio player + generative acoustic SVG) with **permanent, lossless storage on Arweave via Irys**.

## Verified Deployment (Base Mainnet)

| Component | Identifier / Address |
| :--- | :--- |
| **Contract (`SpaceDrumNFT`)** | `0x654369f131f31A8A4fE1445E61c6698477bF8555` |
| **Network** | Base Mainnet (Chain ID: `8453`) |
| **Verification** | [BaseScan Verified (Exact Match)](https://basescan.org) |
| **Live Marketplace** | [OpenSea — Space Drum On-Chain #2](https://opensea.io) |

## Permanent Media Anchors (Irys / Arweave)

* **Cosmic Cover Art (`image/jpeg`):** `6BUsJVARAXMdHmTSfqHbLrA7uJCSoCvQFXx4r6WKgu5t`
* **320kbps Stream (`audio/mpeg`):** `4t2MU7zH9BSF982AKM7fXPJekttu2oPYgjKMD4ERH5V4`
* **44.1kHz Studio Master (`audio/wav`):** `7GLkYwGFFeqjjuqe5g9CygtcvfaTxyjZ61osxC2rpEVM`

## Key Features

* **Zero External Metadata Servers:** `tokenURI(uint256)` dynamically encodes full JSON metadata into `data:application/json;base64,...`.
* **Embedded On-Chain HTML5 Audio Player:** `renderPlayer(uint256)` outputs a responsive `data:text/html;base64,...` player compatible with OpenSea, Zora, and mobile wallets.
* **Dynamic Visual Toggle (`EIP-4906`):** Token holders can switch on-chain at any time via `toggleVisualMode(uint256)` between the permanent Irys cosmic artwork and the deterministic Base64 acoustic SVG (`renderSvg(uint256)`).
* **Gas-Optimized Solidity:** Built with Foundry and [Solady](https://github.com) (`ERC721`, `Base64`, `LibString`, `Ownable`).

## Build & Test

```bash
forge build
forge test -vv --gas-report
```
