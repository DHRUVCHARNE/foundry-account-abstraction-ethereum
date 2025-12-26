// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "lib/forge-std/src/Script.sol";
import {PackedUserOperation} from "lib/account-abstraction/contracts/interfaces/PackedUserOperation.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {IEntryPoint} from "lib/account-abstraction/contracts/interfaces/IEntryPoint.sol";
import {MessageHashUtils} from "lib/openzeppelin-contracts/contracts/utils/cryptography/MessageHashUtils.sol";
import {IERC20} from "lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {MinimalAccount} from "../src/ethereum/MinimalAccount.sol";

contract SendPackedUserOp is Script {
    using MessageHashUtils for bytes32;

    function run() public {
    HelperConfig helperConfig = new HelperConfig();
    address dest = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;
    uint256 value = 0;
    bytes memory functionData = abi.encodeWithSelector(IERC20.approve.selector,0x337c6Cc82221266B951f773E1AbD81eA0354ff25,1e3);
    bytes memory executeCallData = abi.encodeWithSelector(MinimalAccount.execute.selector,dest, value, functionData);
    PackedUserOperation memory userOp = generateSignedUserOperation(executeCallData, helperConfig.getConfig(),0x49cf85468B729c154548eb592b21C2f98A643CB7);
    PackedUserOperation[] memory ops = new PackedUserOperation[](1);
    ops[0]=userOp;
    vm.startBroadcast();
    IEntryPoint(helperConfig.getConfig().entryPoint).handleOps(ops,payable(helperConfig.getConfig().account));
    vm.stopBroadcast();
    }

    function generateSignedUserOperation(
        bytes memory callData, HelperConfig.NetworkConfig memory config
    , address minimalAccount) public view returns(PackedUserOperation memory){
        //Generate the unsigned data
        uint256 nonce = vm.getNonce(minimalAccount)-1;
        PackedUserOperation memory userOp = _generateuserOperation(callData,minimalAccount, nonce);
        //Get the userOp hash
        bytes32 userOpHash = IEntryPoint(config.entryPoint).getUserOpHash(userOp);
        bytes32 digest = userOpHash.toEthSignedMessageHash();

        //Sign it and return it
        uint8 v;bytes32 r;bytes32 s;
        uint256 ANVIL_DEFAULT_KEY =0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

        if(block.chainid==31337){
        (v,r,s)=vm.sign(ANVIL_DEFAULT_KEY,digest);
        }
        else{
            (v,r,s)=vm.sign(config.account,digest);
        } 
        userOp.signature = abi.encodePacked(r,s,v); //Order is key
        return userOp;
    }

    function _generateuserOperation(bytes memory callData,
    address sender,
    uint256 nonce
    ) internal pure returns (PackedUserOperation memory){
        uint128 maxPriorityFeePerGas = 256;
        uint128 maxFeePerGas = maxPriorityFeePerGas;
        uint128 verificationGasLimit = 16777216;
        uint128 callGasLimit = verificationGasLimit;
        return PackedUserOperation({
        sender:sender,
        nonce:nonce,
        initCode:hex"",
        callData:callData,
        accountGasLimits: bytes32(uint256(verificationGasLimit) << 128 | callGasLimit),
        preVerificationGas:verificationGasLimit,
        gasFees:bytes32(uint256(maxPriorityFeePerGas) << 128 | maxFeePerGas),
        paymasterAndData: hex"",
        signature: hex""
        });

    }

}