// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Test, console} from "forge-std/Test.sol";
//import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Airdrop} from "../src/Airdrop.sol";
import {Token} from "../src/token.sol";

contract testAirdrop is Test {
    Airdrop public airdrop;
    Token public token;

    address user;
    uint256 pKey;

    address gasPayer = makeAddr("gasPayer");

    uint256 amountToClaim = 2 * 1e18;
    uint256 amountToMintForAirdrop = amountToClaim * 10;

    function setUp() public {
        token = new Token();
        airdrop = new Airdrop(token);
        token.mint(address(airdrop), amountToMintForAirdrop);
        (user, pKey) = makeAddrAndKey("user");
    }

    function test_claimAirdropSuccess() public {
        uint256 startingBalance = token.balanceOf(user);
        console.log("startingBalance:", startingBalance);
        bytes32 digest = airdrop.getMessageHash(user, amountToClaim);
        uint8 v;
        bytes32 r;
        bytes32 s;
        (v, r, s) = vm.sign(pKey, digest);
        airdrop.claim(user, amountToClaim, v, r, s);

        uint256 endingBalance = token.balanceOf(user);
        console.log("endingBalance :", endingBalance);
        assertEq(amountToClaim, endingBalance - startingBalance);
    }

    function testGetAirdropContract() public view {
        airdrop.getAirdropContract();
    }

    function testGetIsClaimed() public {
        uint256 startingBalance = token.balanceOf(user);
        bytes32 digest = airdrop.getMessageHash(user, amountToClaim);

        uint8 v;
        bytes32 r;
        bytes32 s;

        (v, r, s) = vm.sign(pKey, digest);

        vm.prank(gasPayer); // let some one use your signature and pay your gas
        airdrop.claim(user, amountToClaim, v, r, s);

        uint256 endingBalance = token.balanceOf(user);
        assertEq(amountToClaim, endingBalance - startingBalance);

        airdrop.getHasClaimed(user);
    }

    function testInvalidSignature() public {
        vm.prank(user);
        bytes32 digest = airdrop.getMessageHash(user, amountToClaim);
        uint8 v;
        bytes32 r;
        bytes32 s;

        /// fake signature
        bytes32 S = "fake signature";

        (v, r, s) = vm.sign(pKey, digest);
         vm.expectRevert();
        airdrop.claim(user, amountToClaim, v, r, S);
    }

    function testGetMessageHash() public view {
        airdrop.getMessageHash(user, amountToClaim);
    }

    function testisValidSignature() public {
        vm.prank(user);
        bytes32 digest = airdrop.getMessageHash(user, amountToClaim);

        uint8 v;
        bytes32 r;
        bytes32 s;
        (v, r, s) = vm.sign(pKey, digest);
        airdrop.isValidSignature(user, digest, v, r, s);
    }

    function testisValidSignature_andRevert() public  {
        bytes32 digest = airdrop.getMessageHash(user, amountToClaim);

        uint8 v;
        bytes32 r;
        bytes32 s;

        bytes32 S ;
       (v, r, S) = vm.sign(pKey, digest);
     
        
       vm.expectRevert();
        airdrop.isValidSignature(user, digest, v, r, s);
    }
}

