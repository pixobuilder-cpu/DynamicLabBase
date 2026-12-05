// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import {SpaceDrumNFT} from "../src/SpaceDrumNFT.sol";
import {DeploySpaceDrum} from "../script/DeploySpaceDrum.s.sol";

contract SpaceDrumNFTTest is Test {
    SpaceDrumNFT public nft;
    address public attacker = address(0xBEEF);
    address public collector = address(0x1234);

    string constant LIMITED_IMG = "8s28GWGctZyxMGoJFkqahUNvuRDzCrtjgCBLPRQaUuf3";
    string constant AUDIO_MP3 = "4t2MU7zH9BSF982AKM7fXPJekttu2oPYgjKMD4ERH5V4";
    string constant MASTER_WAV = "7GLkYwGFFeqjjuqe5g9CygtcvfaTxyjZ61osxC2rpEVM";

    function setUp() public {
        nft = new SpaceDrumNFT();
    }

    function testMintBatch50AndCap() public {
        nft.mintBatch(address(this), 50, LIMITED_IMG, AUDIO_MP3, MASTER_WAV, "D Celtic Minor", false);
        assertEq(nft.totalSupply(), 50);

        vm.expectRevert("Exceeds MAX_SUPPLY of 50");
        nft.mintBatch(address(this), 1, LIMITED_IMG, AUDIO_MP3, MASTER_WAV, "D Celtic Minor", false);
    }

    function testSecurityUnauthorizedMintReverts() public {
        vm.prank(attacker);
        vm.expectRevert();
        nft.mintBatch(attacker, 1, LIMITED_IMG, AUDIO_MP3, MASTER_WAV, "D Celtic Minor", false);
    }

    function testSecurityUnauthorizedToggleReverts() public {
        nft.mintBatch(collector, 1, LIMITED_IMG, AUDIO_MP3, MASTER_WAV, "D Celtic Minor", false);

        vm.prank(attacker);
        vm.expectRevert("Not authorized");
        nft.toggleVisualMode(1);
    }

    function testDeploymentScriptSimulation() public {
        DeploySpaceDrum deployerScript = new DeploySpaceDrum();
        deployerScript.run();
    }
}
