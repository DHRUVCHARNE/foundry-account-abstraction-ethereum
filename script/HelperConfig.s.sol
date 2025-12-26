//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script,console2} from "lib/forge-std/src/Script.sol";
import {EntryPoint} from "lib/account-abstraction/contracts/core/EntryPoint.sol";

contract HelperConfig is Script {
    error HelperConfig__InvalidChainId();

    struct NetworkConfig {
        address entryPoint;
        address account;
    }

    uint256 constant ETH_SEPOLIA_CHAIN_ID = 11155111;
    uint256 constant ZKSYNC_SEPOLIA_CHAIN_ID = 300;
    uint256 constant LOCAL_CHAIN_ID = 31337;
    address constant BURNER_WALLET = 0x9396d5F5336Bd624455e979889D3d2b7D7bb291d;
    address constant ANVIL_DEFAULT_ACCOUNT =0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;

    NetworkConfig public localNetworkConfig;
    mapping(uint256 chainId => NetworkConfig) public networkConfigs;

    constructor() {
        networkConfigs[ETH_SEPOLIA_CHAIN_ID]=getEthSepoliaConfig();
    }

    function getEthSepoliaConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({entryPoint: 0x0576a174D229E3cFA37253523E645A78A0C91B57
,
        account: BURNER_WALLET});
    }
    function getZKSyncSepoliaConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({entryPoint: address(0),account:BURNER_WALLET});
    }
    function getOrCreateAnvilEthConfig() public returns(NetworkConfig memory) {
        if(localNetworkConfig.account != address(0)){
            return localNetworkConfig;
        }
        //Deploy Mocks
        console2.log("Deploying Mocks...\n");
        vm.startBroadcast(ANVIL_DEFAULT_ACCOUNT);
        EntryPoint entryPoint = new EntryPoint();
        vm.stopBroadcast();
        localNetworkConfig= NetworkConfig({entryPoint: address(entryPoint),account:ANVIL_DEFAULT_ACCOUNT});
        return localNetworkConfig;
    }
    function getConfig() public returns(NetworkConfig memory) {
        return getConfigByChainId(block.chainid);
    }
    function getConfigByChainId(uint256 chainId) public returns(NetworkConfig memory){
        if(chainId == LOCAL_CHAIN_ID){
            return getOrCreateAnvilEthConfig();
        }
        else if(networkConfigs[chainId].account != address(0)){
            return networkConfigs[chainId];
        }
        else {
            revert HelperConfig__InvalidChainId();
        }
    }
}