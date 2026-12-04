// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import {SpaceDrumNFT} from "../src/SpaceDrumNFT.sol";

contract SpaceDrumNFTTest is Test {
    SpaceDrumNFT public nft;
    address public artist = address(0x1234);

    string constant IMAGE_TX = "6BUsJVARAXMdHmTSfqHbLrA7uJCSoCvQFXx4r6WKgu5t";
    string constant AUDIO_TX = "7GLkYwGFFeqjjuqe5g9CygtcvfaTxyjZ61osxC2rpEVM";

    function setUp() public {
        nft = new SpaceDrumNFT();
    }

    function testMintAndHybridToggle() public {
        uint256 tokenId = nft.mintTrack(
            artist,
            IMAGE_TX,
            AUDIO_TX,
            "D Celtic Minor",
            false
        );

        assertEq(tokenId, 1);
        assertEq(nft.ownerOf(1), artist);

        // 1. Mode Pochette Cosmique Irys
        string memory uriIrys = nft.tokenURI(1);
        console2.log("TokenURI (Irys Cover):", uriIrys);

        // 2. Bascule en mode SVG 100% On-Chain par le detenteur
        vm.prank(artist);
        nft.toggleVisualMode(1);

        string memory uriSvg = nft.tokenURI(1);
        console2.log("TokenURI (On-Chain SVG):", uriSvg);
    }
}
