# Minimal Ethereum Account Abstraction (ERC-4337) – Foundry

A **minimal Account Abstraction (AA)** implementation built using **Foundry**, demonstrating how a smart contract wallet allows **both the owner and the ERC-4337 EntryPoint** to execute transactions.

This project focuses on clarity and correctness rather than feature bloat.

---

## ✨ Features

- ✅ ERC-4337–style **Account Abstraction**
- 🔐 **Owner-controlled execution**
- ⚙️ **EntryPoint-authorized execution**
- 🧪 Fully tested using **Foundry**
- 🌍 Deployed and verified on **Sepolia testnet**

---

## 📜 Deployed Contract

- **Network:** Sepolia  
- **Account Contract Address:**  
  `0x49cf85468B729c154548eb592b21C2f98A643CB7`  
- **Etherscan:**  
  https://sepolia.etherscan.io/address/0x49cf85468B729c154548eb592b21C2f98A643CB7

---

## 🧠 How It Works

This smart contract wallet follows the **ERC-4337 Account Abstraction** pattern:

- The wallet **does not rely on `msg.sender == EOA`**
- Transactions can be executed by:
  - The **owner** (direct execution)
  - The **EntryPoint contract** (via `UserOperation`)
- Signature validation ensures only authorized calls are executed

### Execution Flow

1. A `UserOperation` is created off-chain
2. EntryPoint validates the operation
3. EntryPoint calls the wallet contract
4. Wallet verifies:
   - Signature
   - Caller is EntryPoint
5. Transaction is executed

---

## 🧩 Core Components

- **MinimalAccount.sol**
  - Owner-based smart account
  - Implements validation logic
  - Allows execution from owner or EntryPoint

- **EntryPoint (ERC-4337)**
  - Handles UserOperations
  - Calls into the account contract

- **Foundry Scripts**
  - Deployment
  - Testing
  - Broadcasting

---

## 🧪 Tests

Tests cover:
- Owner can execute transactions
- EntryPoint can execute transactions
- Unauthorized callers are rejected
- Signature validation correctness

Run tests:

```bash
forge test
