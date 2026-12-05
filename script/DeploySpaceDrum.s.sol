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
        nft.mintBatch(
            deployer,
            50,
            "8s28GWGctZyxMGoJFkqahUNvuRDzCrtjgCBLPRQaUuf3",
            "4t2MU7zH9BSF982AKM7fXPJekttu2oPYgjKMD4ERH5V4",
            "7GLkYwGFFeqjjuqe5g9CygtcvfaTxyjZ61osxC2rpEVM",
            "D Celtic Minor",
            false
        );

        vm.stopBroadcast();

        console2.log("SpaceDrumNFT Limited deployed at:", address(nft));
        console2.log("Minted 50 tokens to:", deployer);
    }
}
