# Dealer Rewards Program Smart Contract

A fungible token-based loyalty rewards program built with Clarity for the Stacks blockchain. This smart contract enables dealerships to mint reward points for customers, who can then redeem them for services or transfer them to other users.

## 🌟 Features

- **Fungible Token Implementation**: Full SIP-010 compatible fungible token
- **Reward Minting**: Dealership can award points to customers
- **Point Redemption**: Customers can redeem points for services
- **Point Transfers**: Users can transfer points to family members or friends
- **Metadata Management**: Dynamic token metadata updates
- **Owner-Only Controls**: Administrative functions restricted to contract owner

## 📋 Contract Details

- **Token Name**: Dealer Rewards Token
- **Token Symbol**: DLR-RWD
- **Decimals**: 2 (100 units = 1.00 token)
- **Version**: 1.1.0
- **Clarinet Compatibility**: 0.31.1+

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) 0.31.1 or higher
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository or add the contract to your Clarinet project:
```bash
clarinet new my-rewards-project
cd my-rewards-project
```

2. Copy the contract file to the `contracts` directory:
```bash
cp dealer-rewards-program.clar contracts/
```

3. Verify the contract:
```bash
clarinet check
```

## 📖 Usage

### Administrative Functions

#### Award Points
Mint new reward tokens and award them to customers (owner only).

```clarity
(contract-call? .dealer-rewards-program award-points u10000 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Parameters:**
- `amount` (uint): Number of tokens to mint
- `recipient` (principal): Customer's wallet address

**Returns:** `(response bool uint)`

#### Update Token Metadata
Update token name, symbol, or URI (owner only).

```clarity
(contract-call? .dealer-rewards-program update-token-metadata 
  "Premium Rewards Token" 
  "PRM-RWD" 
  "https://dealership.com/premium/metadata.json")
```

**Parameters:**
- `new-name` (string-ascii 32): New token name
- `new-symbol` (string-ascii 10): New token symbol
- `new-uri` (string-ascii 256): New metadata URI

**Returns:** `(response bool uint)`

### Customer Functions

#### Redeem Points
Redeem reward points by transferring them back to the dealership.

```clarity
(contract-call? .dealer-rewards-program redeem-points u5000)
```

**Parameters:**
- `amount` (uint): Number of points to redeem

**Returns:** `(response bool uint)`

#### Transfer Points
Transfer points to another user (e.g., family member).

```clarity
(contract-call? .dealer-rewards-program transfer-points 
  u2000 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

**Parameters:**
- `amount` (uint): Number of points to transfer
- `recipient` (principal): Recipient's wallet address

**Returns:** `(response bool uint)`

#### Standard Transfer
Standard transfer function for wallet compatibility.

```clarity
(contract-call? .dealer-rewards-program transfer 
  u1000 
  tx-sender 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

**Parameters:**
- `amount` (uint): Number of tokens to transfer
- `sender` (principal): Sender's address (must be tx-sender)
- `recipient` (principal): Recipient's address

**Returns:** `(response bool uint)`

### Read-Only Functions

#### Get Balance
```clarity
(contract-call? .dealer-rewards-program get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Total Supply
```clarity
(contract-call? .dealer-rewards-program get-total-supply)
```

#### Get Token Name
```clarity
(contract-call? .dealer-rewards-program get-name)
```

#### Get Token Symbol
```clarity
(contract-call? .dealer-rewards-program get-symbol)
```

#### Get Token Decimals
```clarity
(contract-call? .dealer-rewards-program get-decimals)
```

#### Get Token URI
```clarity
(contract-call? .dealer-rewards-program get-token-uri)
```

## 🔒 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u101 | ERR-NOT-AUTHORIZED | Caller is not authorized for this action |
| u102 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| u103 | ERR-INVALID-AMOUNT | Amount must be greater than zero |
| u104 | ERR-SAME-SENDER-RECIPIENT | Sender and recipient cannot be the same |

## 🏗️ Architecture

### Token Supply Tracking
Since `ft-get-total-supply` is not available in Clarinet 0.31.1, this contract manually tracks the total supply using a data variable that updates on minting operations.

### Redemption Mechanism
Points are redeemed by transferring them back to the contract owner rather than burning them, keeping them within the ecosystem for potential re-distribution.

## 🧪 Testing

Create a test file `tests/dealer-rewards-program_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v0.31.1/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "Owner can award points to customer",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const customer = accounts.get('wallet_1')!;

        let block = chain.mineBlock([
            Tx.contractCall('dealer-rewards-program', 'award-points', 
                [types.uint(10000), types.principal(customer.address)], 
                deployer.address)
        ]);

        assertEquals(block.receipts[0].result, '(ok true)');
    }
});
```

Run tests:
```bash
clarinet test
```

## 🔐 Security Considerations

- **Owner Privileges**: Only the contract deployer can mint new tokens
- **Input Validation**: All functions validate inputs to prevent invalid operations
- **Balance Checks**: Transfer functions verify sufficient balance before execution
- **Self-Transfer Prevention**: Users cannot transfer tokens to themselves
- **Zero-Amount Protection**: All transfer functions reject zero-amount transactions

## 🛠️ Development

### Building
```bash
clarinet check
```

### Console Testing
```bash
clarinet console
```

### Deployment
```bash
clarinet deploy --testnet
```

## 📝 License

This project is licensed under the MIT License.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📧 Support

For questions or issues, please open an issue in the repository.

## 🗺️ Roadmap

- [ ] Add tiered reward levels
- [ ] Implement expiration dates for points
- [ ] Add point multipliers for special promotions
- [ ] Create admin dashboard interface
- [ ] Add event emission for better transaction tracking
- [ ] Implement point burning mechanism

## 📚 Additional Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [SIP-010 Fungible Token Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-010/sip-010-fungible-token-standard.md)

---

**Built with ❤️ for the Stacks ecosystem**