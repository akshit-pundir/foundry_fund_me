// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {priceConverter} from "./priceConverter.sol";
import {
    AggregatorV3Interface
} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

error notOwner();

contract fundMe {
    using priceConverter for uint256;
    AggregatorV3Interface public s_priceFeed;

    uint256 public constant MINIMUM_USD = 5e18;

    address[] private s_funders;
    mapping(address funder => uint256 amountFunded) private s_funderToAmount;

    address public immutable I_OWNER;

    constructor(address feedAddress) {
        I_OWNER = msg.sender;
        s_priceFeed = AggregatorV3Interface(feedAddress);
    }

    function fund() public payable {
        require(
            msg.value.getConversion(s_priceFeed) >= MINIMUM_USD,
            "didn't send enough ETH "
        );

        s_funders.push(msg.sender);

        s_funderToAmount[msg.sender] =
            msg.value.getConversion(s_priceFeed) +
            s_funderToAmount[msg.sender];
    }

    function cheaperWithdraw() public onlyOwner {

        uint256 funderLength = s_funders.length;

        for (uint256 i = 0; i < funderLength; i++) {
            
            address funderAddress = s_funders[i];
            s_funderToAmount[funderAddress] = 0;
        }

        s_funders = new address[](0);

        (bool success, ) = payable(msg.sender).call{
            value: address(this).balance
        }(" ");

        require(success, "withdraw failed !!");
    }

    function withdraw() public onlyOwner {
        for (uint256 i = 0; i < s_funders.length; i++) {
            address funderAddress = s_funders[i];
            s_funderToAmount[funderAddress] = 0;
        }

        s_funders = new address[](0);

        (bool success, ) = payable(msg.sender).call{
            value: address(this).balance
        }(" ");

        require(success, "withdraw failed !!");
    }

    modifier onlyOwner() {
        if (msg.sender != I_OWNER) revert notOwner();
        _;
    }

    // pure / view functions (Getters)

    function getAddressToAmountFunded(
        address fundingAddress
    ) external view returns (uint256) {
        return s_funderToAmount[fundingAddress];
    }

    function getFunders(uint256 index) external view returns (address) {
        return s_funders[index];
    }
}
