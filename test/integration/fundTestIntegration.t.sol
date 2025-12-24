// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test, console } from "forge-std/Test.sol";
import {fundMe} from "../../src/fundMe.sol";
import { deployFundMe } from "../../script/deployFundMe.s.sol";
import  { fundInteractions } from "../../script/interactions.s.sol";


contract fundMeTestIntegration is Test {

    fundMe newFundMe;


    address user = makeAddr("user");
    uint256 constant STARTING_BALANCE = 50 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        deployFundMe newDeployFundMe = new deployFundMe();
        newFundMe = newDeployFundMe.run();
        vm.deal(user, STARTING_BALANCE);
    }

    function testUserCanFund() public {

        fundInteractions newFundInteraction = new fundInteractions();
        newFundInteraction.interactWithFundMe(address(newFundMe) );

        // vm.prank(user);
        // vm.deal(user, 1e18);


        // address funder = newFundMe.getFunders(0);
        assert(address(newFundMe).balance != 0);
    }

}
