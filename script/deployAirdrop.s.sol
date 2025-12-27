// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {Token} from "../src/token.sol";
import {Airdrop} from "../src/Airdrop.sol";

contract deployAirdrop is Script {
    Token public token;
    Airdrop public airdrop;

    uint256 initialMint = 50000 * 1e18;
    uint256 airdropAmount = 40000 * 1e18;

    function run() public {
        vm.startBroadcast();
        token = new Token();
        airdrop = new Airdrop(token);

        token.mint(token.owner(), initialMint);
       bool success = token.transfer(address(airdrop), airdropAmount);
        require (success);
        vm.stopBroadcast();
    }
}
