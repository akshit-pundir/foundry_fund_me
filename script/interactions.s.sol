// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Script, console } from "forge-std/Script.sol";
import { stdJson } from "forge-std/StdJson.sol";
import {fundMe} from "../src/fundMe.sol";

contract fundInteractions is Script {
    
    using stdJson for string;
    uint256 constant SEND_VALUE = 0.01 ether;

    function interactWithFundMe(address recentContract) public {
        vm.startBroadcast();
        fundMe(payable(recentContract)).fund{value: SEND_VALUE}();
        vm.stopBroadcast();
        console.log("funded fund me with", SEND_VALUE);
    }

    function run() external {
        address recentContractAddress = getMostRecentDeployment();
        
        vm.startBroadcast();
        interactWithFundMe(recentContractAddress);
        vm.stopBroadcast();

    }

    function getMostRecentDeployment() internal returns (address) {
        string memory chainID = vm.toString(block.chainid);

        string memory pathName = string.concat(
            "broadcast/deployFundMe.s.sol/",
            chainID,
            "run-latest.json"
        );

        string memory json = vm.readFile(pathName);

        address deployedAddress = json.readAddress(
            ".transactions[-1].contractAddress"
        );

        return deployedAddress;
    }
}

contract withdrawInteractions is Script {}
