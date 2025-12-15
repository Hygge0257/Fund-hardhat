// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract FundMe {
    //记录投资人
    mapping(address => uint256) public fundToAmount;

    uint256 MINU_VALUE = 100 * 10 ** 18;

    uint256 constant TARGET = 1000*10**18;

    address public  owner;

    AggregatorV3Interface internal dataFeed;

    uint256 deploymenntTimeStamp;
    uint256 lockTime;

    constructor(address _priceFeed) {
        dataFeed = AggregatorV3Interface(_priceFeed);
        owner = msg.sender;
        deploymenntTimeStamp = block.timestamp;
        lockTime = 60;
    }

    // 收款函数
    function fundMe() external payable{
        require(convertEthToUsd(msg.value) >= MINU_VALUE, "send more ETH");
        require(block.timestamp <= deploymenntTimeStamp + lockTime,"window is close");
        fundToAmount[msg.sender] = msg.value;
    }

    function getChainlinkDataFeedLatestAnswer() public view returns (int256) {
        // prettier-ignore
        (
      /* uint80 roundId */
      ,
      int256 answer,
      /*uint256 startedAt*/
      ,
      /*uint256 updatedAt*/
      ,
      /*uint80 answeredInRound*/
    ) = dataFeed.latestRoundData();
        return answer;
    }

    function convertEthToUsd(uint256 ethAmount) public  view returns (uint256) {
        uint256 ethPrice = uint256(getChainlinkDataFeedLatestAnswer());
        return (ethAmount * ethPrice) / (10**8);
    }

    //提款
    function getFund() external {
        require(convertEthToUsd(address(this).balance) >= TARGET,"Target is not reached");
        require(owner == msg.sender,"the funnction only be called by owner");
        require(block.timestamp > deploymenntTimeStamp + lockTime,"window is close");
        bool success;
        (success,) = payable(owner).call{ value: address(this).balance}("");
        require(success,"transfer tx failed");
    }

    //退款
    function reFund() external {
        require(convertEthToUsd(address(this).balance) < TARGET,"Target is reached");
        require(fundToAmount[msg.sender] != 0, "there is no fund for you");
        bool success;
        (success,) = payable(msg.sender).call{ value: fundToAmount[msg.sender]}("");
        require(success,"transfer tx failed");
        fundToAmount[msg.sender] = 0;
    }

}
