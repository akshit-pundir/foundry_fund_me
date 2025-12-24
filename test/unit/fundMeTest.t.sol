// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {fundMe} from "../../src/fundMe.sol";
import {priceConverter} from "../../src/priceConverter.sol";
import {deployFundMe} from "../../script/DeployFundMe.s.sol";

contract fundMeTest is Test {
    fundMe newFundMe;

    address user = makeAddr("user");
    uint256 constant STARTING_BALANCE = 50 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        deployFundMe newDeployFundMe = new deployFundMe();
        // newFundMe = new fundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        newFundMe = newDeployFundMe.run();
        vm.deal(user, STARTING_BALANCE);
    }

    function testDemo() public view {
        assertEq(newFundMe.MINIMUM_USD(), 5e18);
    }

    function testOwner() public view {
        assertEq(newFundMe.I_OWNER(), msg.sender);
    }

    function testPriceFeed() public view {
        uint256 price = priceConverter.getPrice(newFundMe.s_priceFeed());
        console.log(price);
        assertEq(price, 2000000000000000000000);
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        newFundMe.fund();
    }

    function testFundUpdatesFundedDataStructure() public {
        vm.prank(user);

        newFundMe.fund{value: 10e18}();
        uint256 amountFunded = newFundMe.getAddressToAmountFunded(
            // address(this)
            user
        );
        assertEq(amountFunded, 20000e18);
    }

    function testAddFunderToArrayOfFunders() public {
        vm.prank(user);
        newFundMe.fund{value: 10e18}();

        address funder = newFundMe.getFunders(0);
        assertEq(funder, user);
    }

    function testOnlyOwnerCanWithdraw() public funded {
        // vm.prank(user);
        // newFundMe.fund{value:10e18 } ();

        vm.prank(user);
        vm.expectRevert();

        newFundMe.withdraw();
    }

    function testWithdrawWorking() public funded {
        // Arrange

        uint256 startingOwnerBalance = newFundMe.I_OWNER().balance;
        uint256 staringFundMeBalance = address(newFundMe).balance;

        // Act

        vm.prank(newFundMe.I_OWNER()); // prank means next txn will executed by this user --> inside prank( < user > )
        newFundMe.withdraw();

        // Assert

        uint256 endingOwnerBalance = newFundMe.I_OWNER().balance;
        uint256 endingFundMeBalance = address(newFundMe).balance;
        assertEq(endingFundMeBalance, 0);

        assertEq(
            staringFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testWithdrawFromMultipleFunders() public funded {
        uint256 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // vm.prank(msgSender);
            // vm.deal()

            hoax(address(i), 10e18); // do both prank and deal ,so no need to use seperate
            newFundMe.fund{value: 10e18}();
        }

        uint256 staringOwnerBalance = newFundMe.I_OWNER().balance;
        uint256 staringFundMeBalance = address(newFundMe).balance;

        vm.startPrank(newFundMe.I_OWNER());
        newFundMe.withdraw();
        vm.stopPrank();

        assert(address(newFundMe).balance == 0);
        assert(
            staringFundMeBalance + staringOwnerBalance ==
                newFundMe.I_OWNER().balance
        );
    }


    function testWithdrawFromMultipleFundersCheaper() public funded {
        uint256 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // vm.prank(msgSender);
            // vm.deal()

            hoax(address(i), 10e18); // do both prank and deal ,so no need to use seperate
            newFundMe.fund{value: 10e18}();
        }

        uint256 staringOwnerBalance = newFundMe.I_OWNER().balance;
        uint256 staringFundMeBalance = address(newFundMe).balance;

        vm.startPrank(newFundMe.I_OWNER());
        newFundMe.cheaperWithdraw();
        vm.stopPrank();

        assert(address(newFundMe).balance == 0);
        assert(
            staringFundMeBalance + staringOwnerBalance ==
                newFundMe.I_OWNER().balance
        );
    }




    modifier funded() {
        vm.prank(user);
        newFundMe.fund{value: 10e18}();
        _;
    }
}
