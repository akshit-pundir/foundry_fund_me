// SPDX-License-Identifier: MIT

/*
1. Deploy mocks when we are on a local anvil chain
2.Keep track of contract address across different chains
    -> Sepolia ETH/USD
    -> Mainnet ETH/USD   etc......
*/

pragma solidity ^0.8.30;

import { Script } from "forge-std/Script.sol";
import { MockV3Aggregator } from "../test/mocks/mockV3Aggregator.sol";



contract helperConfig is Script{

    struct NetworkConfig {
        address priceFeed;  //ETH/USD price feed address
    }

    NetworkConfig public activeNetworkConfig;

    constructor(){
        if(block.chainid == 11155111 ){
            activeNetworkConfig = getSepoliaEthConfig();
        }else{
            activeNetworkConfig = getAnvilEthConfig();
        }
        
    }

    
    function getSepoliaEthConfig() public pure returns(NetworkConfig memory){

        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed:0x694AA1769357215DE4FAC081bf1f309aDC325306
        });

        return sepoliaConfig;
    }

    function getAnvilEthConfig() public returns(NetworkConfig memory) {
            
            if(activeNetworkConfig.priceFeed != address(0)){
                return activeNetworkConfig;
            }


            vm.startBroadcast();
            MockV3Aggregator mockPriceFeed = new MockV3Aggregator(8, 2000e8);
            vm.stopBroadcast();

            NetworkConfig memory anvilConfig = NetworkConfig({
                priceFeed: address(mockPriceFeed)   
            });
            
            return anvilConfig;
    }




}




