// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;


import { AggregatorV3Interface } from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";


library priceConverter {

    function getPrice(AggregatorV3Interface priceFeed) internal view returns(uint256){

        // AggregatorV3Interface priceFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        (,int256 answer,  ,  , ) = priceFeed.latestRoundData();

        require(answer > 0,"price can't be negative");
        
        // forge-lint: disable-next-line(unsafe-typecast)
        
        return uint256(answer * 1e10); 

    }


    function getConversion(uint256 ethAmount , AggregatorV3Interface priceFeed) internal view returns(uint256) {
        uint256  ethPrice = getPrice(priceFeed);
        uint256 ethAmountInUsd = (ethPrice * ethAmount)/1e18;
        return ethAmountInUsd;

    }



}










