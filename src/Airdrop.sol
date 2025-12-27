// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {IERC20, SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract Airdrop is EIP712, ReentrancyGuard {
    error already_claimed();
    error invalid_signature();
    error InvalidSignature();

    using SafeERC20 for IERC20;
    using ECDSA for bytes32;
    IERC20 private immutable I_AIRDROP;

    mapping(address => bool) private hasClaimed;
    mapping(address => uint256) private nonce;
    event Claimed(address indexed account, uint256 indexed amount);

    struct AirdropDetails {
        address account;
        uint256 amount;
    }

    bytes32 private constant MESSAGE_HASH = keccak256("AirdropDetails(address account, uint256 amount)");

    constructor(IERC20 airdropAddress) EIP712("Airdrop", "1") {
        I_AIRDROP = airdropAddress;
    }

    function claim(address account, uint256 amount, uint8 v, bytes32 r, bytes32 s) external nonReentrant {
        if (hasClaimed[account]) {
            revert already_claimed();
        }

        bytes32 digest = getMessageHash(account, amount);

        if (!isValidSignature(account, digest, v, r, s)) {
            revert invalid_signature();
        }

        hasClaimed[account] = true;
        nonce[account]++;
        emit Claimed(account, amount);
        I_AIRDROP.safeTransfer(account, amount);
    }

    function getMessageHash(address account, uint256 amount) public view returns (bytes32) {
        return _hashTypedDataV4(keccak256(abi.encode(MESSAGE_HASH, AirdropDetails({account: account, amount: amount}))));
    }

    function isValidSignature(address account, bytes32 digest, uint8 v, bytes32 r, bytes32 s)
        public
        pure
        returns (bool)
    {
        address actualSigner = ECDSA.recover(digest, v, r, s);
         if(actualSigner != account){
            revert InvalidSignature();
         }

         return true;
    }

    function getHasClaimed(address account) public view returns (bool) {
        return hasClaimed[account];
    }

    function getAirdropContract() public view returns (IERC20) {
        return I_AIRDROP;
    }
}
