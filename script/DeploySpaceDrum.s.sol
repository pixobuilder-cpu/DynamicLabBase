// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {SpaceDrumNFT} from "../src/SpaceDrumNFT.sol";

contract DeploySpaceDrum is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        SpaceDrumNFT nft = new SpaceDrumNFT();
        uint256 tokenId = nft.mintTrack(
            deployer,
            "6BUsJVARAXMdHmTSfqHbLrA7uJCSoCvQFXx4r6WKgu5t",
            "7GLkYwGFFeqjjuqe5g9CygtcvfaTxyjZ61osxC2rpEVM",
            "D Celtic Minor",
            false
        );

        vm.stopBroadcast();

        console2.log("SpaceDrumNFT deployed at:", address(nft));
        console2.log("Minted Token ID:", tokenId);
        console2.log("Owner:", deployer);
    }
}
