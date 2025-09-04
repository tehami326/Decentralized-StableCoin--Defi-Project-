//SPDX-License-Identifier:MIT

pragma solidity ^0.8.19;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

/**
 * @title Oracle
 * @author Muhammad Tehami
 * @notice This library is used to check the Chainlink Oracle for stale data.
 * If a price is stale, the function will revert , and render the DscEngine unusable - this is by Design.
 * We want the Dsc engine to freeze if price becomes stale.
 *
 * So if the Chainlink network brokes and you have a lot of money locked in the protocol the its too bad...
 *
 */
library OracleLib {
    error OracleLib__stalePrice();

    uint256 private constant TIMEOUT = 3 hours;

    function staleCheckLatestRoundData(
        AggregatorV3Interface priceFeed
    ) public view returns (uint80, int256, uint256, uint256, uint80) {
        (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = priceFeed.latestRoundData();

        uint256 secondSince = block.timestamp - updatedAt;

        if (secondSince > TIMEOUT) revert OracleLib__stalePrice();
        return (roundId, answer, startedAt, updatedAt, answeredInRound);
    }
}
