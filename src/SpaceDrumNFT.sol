// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "solady/tokens/ERC721.sol";
import {Ownable} from "solady/auth/Ownable.sol";
import {Base64} from "solady/utils/Base64.sol";
import {LibString} from "solady/utils/LibString.sol";

contract SpaceDrumNFT is ERC721, Ownable {
    using LibString for uint256;

    string public constant IRYS_GATEWAY = "https://gateway." "irys.xyz/";
    uint256 public constant MAX_SUPPLY = 50;

    struct TrackMetadata {
        string imageTxId;
        string audioTxId;
        string masterWavTxId;
        string tuning;
        bool useOnChainSvg;
    }

    uint256 public nextTokenId = 1;
    mapping(uint256 => TrackMetadata) public tracks;

    event MetadataUpdate(uint256 _tokenId);

    constructor() {
        _initializeOwner(msg.sender);
    }

    function name() public pure override returns (string memory) {
        return "DynamicLab Space Drum Limited";
    }

    function symbol() public pure override returns (string memory) {
        return "DLSDL";
    }

    function totalSupply() public view returns (uint256) {
        return nextTokenId - 1;
    }

    function mintBatch(
        address to,
        uint256 quantity,
        string calldata imageTxId,
        string calldata audioTxId,
        string calldata masterWavTxId,
        string calldata tuning,
        bool useOnChainSvg
    ) external onlyOwner {
        uint256 currentId = nextTokenId;
        require(currentId + quantity - 1 <= MAX_SUPPLY, "Exceeds MAX_SUPPLY of 50");

        for (uint256 i = 0; i < quantity; ) {
            uint256 tokenId = currentId + i;
            tracks[tokenId] = TrackMetadata({
                imageTxId: imageTxId,
                audioTxId: audioTxId,
                masterWavTxId: masterWavTxId,
                tuning: tuning,
                useOnChainSvg: useOnChainSvg
            });
            _mint(to, tokenId);
            unchecked { ++i; }
        }
        nextTokenId = currentId + quantity;
    }

    function toggleVisualMode(uint256 tokenId) external {
        require(msg.sender == ownerOf(tokenId) || msg.sender == owner(), "Not authorized");
        tracks[tokenId].useOnChainSvg = !tracks[tokenId].useOnChainSvg;
        emit MetadataUpdate(tokenId);
    }

    function renderPlayer(uint256 tokenId) public view returns (string memory) {
        TrackMetadata memory meta = tracks[tokenId];
        string memory imgUrl = string(abi.encodePacked(IRYS_GATEWAY, meta.imageTxId));
        string memory audUrl = string(abi.encodePacked(IRYS_GATEWAY, meta.audioTxId));

        string memory html = string(
            abi.encodePacked(
                '<!DOCTYPE html><html><head><meta charset="utf-8"><style>',
                'body{margin:0;background:#020617;display:flex;flex-direction:column;align-items:center;justify-content:center;height:100vh;color:#f8fafc;font-family:monospace;overflow:hidden}',
                'img{width:100%;height:100%;object-fit:cover;position:absolute;inset:0;opacity:0.85}',
                '.box{position:relative;z-index:2;background:rgba(2,6,23,0.75);backdrop-filter:blur(8px);padding:16px 24px;border-radius:16px;border:1px solid #38bdf8;text-align:center;width:85%;max-width:420px}',
                'audio{width:100%;margin-top:10px;height:36px}',
                '</style></head><body><img src="', imgUrl, '"/><div class="box">',
                '<div>SPACE DRUM #', tokenId.toString(), ' / 50 - ', meta.tuning, '</div>',
                '<audio controls preload="metadata" src="', audUrl, '"></audio>',
                '</div></body></html>'
            )
        );
        return string(abi.encodePacked("data:text/html;base64,", Base64.encode(bytes(html))));
    }

    function renderSvg(uint256 tokenId) public pure returns (string memory) {
        uint256 seed = uint256(keccak256(abi.encodePacked(tokenId)));
        uint256 radiusOffset = seed % 15;
        uint256 outerR = 135 + radiusOffset;
        uint256 bodyR = 110 + (radiusOffset / 2);

        string memory svg = string(
            abi.encodePacked(
                '<svg xmlns="http://w3.org" viewBox="0 0 500 500" width="100%" height="100%">',
                '<defs><radialGradient id="bg" cx="50%" cy="50%" r="75%"><stop offset="0%" stop-color="#0f172a"/><stop offset="100%" stop-color="#020617"/></radialGradient>',
                '<radialGradient id="drum" cx="45%" cy="40%" r="60%"><stop offset="0%" stop-color="#38bdf8" stop-opacity="0.9"/><stop offset="100%" stop-color="#0c4a6e" stop-opacity="0.95"/></radialGradient></defs>',
                '<rect width="100%" height="100%" fill="url(#bg)"/>',
                '<circle cx="250" cy="250" r="', outerR.toString(), '" fill="none" stroke="#38bdf8" stroke-width="1.5" stroke-dasharray="4 6" opacity="0.45"/>',
                '<circle cx="250" cy="250" r="', bodyR.toString(), '" fill="url(#drum)" stroke="#7dd3fc" stroke-width="2.5"/>',
                '<ellipse cx="250" cy="250" rx="36" ry="32" fill="#0284c7" stroke="#e0f2fe" stroke-width="2"/>',
                '<text x="250" y="445" font-family="monospace" font-size="12" fill="#94a3b8" text-anchor="middle" letter-spacing="2">SPACE DRUM #', tokenId.toString(), ' / 50</text>',
                '<text x="250" y="465" font-family="monospace" font-size="10" fill="#0284c7" text-anchor="middle">HYBRID BASE + IRYS AUDIO</text></svg>'
            )
        );
        return string(abi.encodePacked("data:image/svg+xml;base64,", Base64.encode(bytes(svg))));
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        require(_exists(tokenId), "Token does not exist");
        TrackMetadata memory meta = tracks[tokenId];

        string memory imageField = meta.useOnChainSvg
            ? renderSvg(tokenId)
            : string(abi.encodePacked(IRYS_GATEWAY, meta.imageTxId));

        string memory json = string(
            abi.encodePacked(
                '{"name":"Space Drum Limited #', tokenId.toString(), ' / 50",',
                '"description":"Limited Edition (50 units) hybrid on-chain Space Drum NFT on Base with interactive HTML5 audio player, permanent MP3 & 44.1kHz WAV master on Irys.",',
                '"image":"', imageField, '",',
                '"animation_url":"', renderPlayer(tokenId), '",',
                '"attributes":[',
                    '{"trait_type":"Edition","value":"Limited (50 Units)"},',
                    '{"trait_type":"Instrument","value":"Space Drum / Handpan"},',
                    '{"trait_type":"Tuning","value":"', meta.tuning, '"},',
                    '{"trait_type":"Master WAV Irys TX","value":"', meta.masterWavTxId, '"},',
                    '{"trait_type":"Storage","value":"Base + Irys Permanent"}',
                ']}'
            )
        );
        return string(abi.encodePacked("data:application/json;base64,", Base64.encode(bytes(json))));
    }
}
