// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import { Script } from "forge-std/Script.sol";
import { fundMe } from "../src/fundMe.sol";
import { helperConfig } from "./helperConfig.s.sol";


contract deployFundMe is Script {

    function run() external returns(fundMe) {

        helperConfig newHelperConfig = new helperConfig();

        vm.startBroadcast();
        fundMe newFundMe = new fundMe(newHelperConfig.activeNetworkConfig());
        vm.stopBroadcast();
        return newFundMe;
    }


}







