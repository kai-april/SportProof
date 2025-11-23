# SportProof

A Stacks blockchain smart contract that mints NFTs for sports equipment, providing irrefutable, on-chain authenticity and performance verification. SportProof enables manufacturers to create verifiable digital certificates for sports equipment, track performance data, and maintain transparent ownership and transfer history.

## Overview

SportProof implements the SIP-009 NFT standard to create unique digital certificates for sports equipment. Each NFT contains comprehensive metadata about the equipment including manufacturer details, model information, certification level, and performance metrics. The contract ensures that only authorized manufacturers can mint equipment NFTs and update performance data.

## Features

- **NFT-Based Equipment Authentication**: Each piece of sports equipment receives a unique NFT certificate with immutable metadata
- **Manufacturer Authorization System**: Only verified manufacturers can mint equipment NFTs and update performance data
- **Performance Tracking**: Record and verify usage hours, performance scores, and maintenance history on-chain
- **Transfer History**: Complete audit trail of ownership transfers with timestamps
- **Authenticity Verification**: Query equipment authenticity and verification status at any time
- **SIP-009 Compliance**: Full implementation of the Stacks NFT standard for interoperability
- **Burn Mechanism**: Equipment owners can burn NFTs when equipment is retired

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Standard**: SIP-009 NFT Trait
- **Contract Owner**: Deployer address (has administrative privileges)

### Data Structures

#### Equipment Metadata
```clarity
{
  equipment-type: (string-ascii 50),      // Type of sports equipment
  manufacturer: principal,                 // Manufacturer's wallet address
  model: (string-ascii 100),              // Equipment model name
  serial-number: (string-ascii 100),      // Unique serial number
  manufacture-date: uint,                  // Manufacturing date (block height)
  certification-level: (string-ascii 20)   // Certification standard
}
```

#### Performance Data
```clarity
{
  last-verified: uint,           // Last verification block height
  usage-hours: uint,             // Total usage hours
  performance-score: uint,       // Performance rating (0-100)
  maintenance-records: uint      // Number of maintenance updates
}
```

#### Transfer History
```clarity
{
  from: principal,      // Previous owner
  to: principal,        // New owner
  timestamp: uint       // Transfer block height
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) v18 or higher
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SportProof
```

2. Install dependencies:
```bash
cd SportProof_contract
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### For Contract Owner

#### 1. Add Authorized Manufacturer
```clarity
(contract-call? .SportProof add-authorized-manufacturer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### 2. Remove Authorized Manufacturer
```clarity
(contract-call? .SportProof remove-authorized-manufacturer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### For Authorized Manufacturers

#### 3. Mint Equipment NFT
```clarity
(contract-call? .SportProof mint-equipment
  'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE    ;; recipient
  "Tennis Racket"                                ;; equipment-type
  "Pro Elite 2024"                               ;; model
  "SN-20240001"                                  ;; serial-number
  u1234567                                       ;; manufacture-date
  "ITF-Approved"                                 ;; certification-level
)
```

#### 4. Update Performance Data
```clarity
(contract-call? .SportProof update-performance-data
  u1              ;; token-id
  u150            ;; usage-hours
  u95             ;; performance-score
)
```

### For Equipment Owners

#### 5. Transfer Equipment NFT
```clarity
(contract-call? .SportProof transfer
  u1                                           ;; token-id
  tx-sender                                    ;; sender
  'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE  ;; recipient
)
```

#### 6. Burn Equipment NFT
```clarity
(contract-call? .SportProof burn u1)  ;; token-id
```

### Read-Only Queries

#### 7. Get Equipment Metadata
```clarity
(contract-call? .SportProof get-equipment-metadata u1)
```

#### 8. Get Performance Data
```clarity
(contract-call? .SportProof get-performance-data u1)
```

#### 9. Check Equipment Authenticity
```clarity
(contract-call? .SportProof get-equipment-authenticity u1)
```

#### 10. Get Transfer History
```clarity
(contract-call? .SportProof get-transfer-count u1)
(contract-call? .SportProof get-transfer-record u1 u1)
```

#### 11. Check Manufacturer Authorization
```clarity
(contract-call? .SportProof is-authorized-manufacturer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### 12. Get Last Token ID
```clarity
(contract-call? .SportProof get-last-token-id)
```

#### 13. Get Token Owner
```clarity
(contract-call? .SportProof get-owner u1)
```

#### 14. Get Token URI
```clarity
(contract-call? .SportProof get-token-uri u1)
```

## Contract Functions Documentation

### Administrative Functions

#### `add-authorized-manufacturer`
Adds a manufacturer to the authorized list. Only the contract owner can call this function.

- **Parameters**: `manufacturer` (principal)
- **Returns**: `(response bool uint)`
- **Authorization**: Contract owner only
- **Error Codes**: `u100` (err-owner-only)

#### `remove-authorized-manufacturer`
Removes a manufacturer from the authorized list. Only the contract owner can call this function.

- **Parameters**: `manufacturer` (principal)
- **Returns**: `(response bool uint)`
- **Authorization**: Contract owner only
- **Error Codes**: `u100` (err-owner-only)

### Core Functions

#### `mint-equipment`
Mints a new equipment NFT with metadata and initial performance data.

- **Parameters**:
  - `recipient` (principal) - NFT recipient address
  - `equipment-type` (string-ascii 50) - Type of equipment
  - `model` (string-ascii 100) - Equipment model
  - `serial-number` (string-ascii 100) - Unique serial number
  - `manufacture-date` (uint) - Manufacturing date
  - `certification-level` (string-ascii 20) - Certification standard
- **Returns**: `(response uint uint)` - Token ID
- **Authorization**: Authorized manufacturers only
- **Error Codes**: `u104` (err-invalid-manufacturer)

#### `update-performance-data`
Updates performance metrics for an equipment NFT. Only the original manufacturer can update.

- **Parameters**:
  - `token-id` (uint) - NFT identifier
  - `usage-hours` (uint) - Total usage hours
  - `performance-score` (uint) - Performance rating
- **Returns**: `(response bool uint)`
- **Authorization**: Equipment manufacturer only
- **Error Codes**: `u103` (err-token-not-found), `u105` (err-not-authorized)

#### `transfer`
Transfers an equipment NFT to a new owner. Records transfer in history.

- **Parameters**:
  - `token-id` (uint) - NFT identifier
  - `sender` (principal) - Current owner
  - `recipient` (principal) - New owner
- **Returns**: `(response bool uint)`
- **Authorization**: Current owner only
- **Error Codes**: `u101` (err-not-token-owner)

#### `burn`
Burns (destroys) an equipment NFT. Only the owner can burn their NFT.

- **Parameters**: `token-id` (uint)
- **Returns**: `(response bool uint)`
- **Authorization**: Current owner only
- **Error Codes**: `u101` (err-not-token-owner), `u103` (err-token-not-found)

### Read-Only Functions

#### `get-equipment-metadata`
Retrieves equipment metadata for a given token ID.

- **Parameters**: `token-id` (uint)
- **Returns**: `(response (optional {metadata}) uint)`

#### `get-performance-data`
Retrieves performance data for a given token ID.

- **Parameters**: `token-id` (uint)
- **Returns**: `(response (optional {performance-data}) uint)`

#### `is-authorized-manufacturer`
Checks if a principal is an authorized manufacturer.

- **Parameters**: `manufacturer` (principal)
- **Returns**: `bool`

#### `get-transfer-count`
Gets the total number of transfers for a token.

- **Parameters**: `token-id` (uint)
- **Returns**: `(response uint uint)`

#### `get-transfer-record`
Retrieves a specific transfer record.

- **Parameters**: `token-id` (uint), `transfer-index` (uint)
- **Returns**: `(response (optional {transfer-record}) uint)`

#### `get-equipment-authenticity`
Comprehensive authenticity check including metadata, performance data, and verification status.

- **Parameters**: `token-id` (uint)
- **Returns**: `(response {exists, metadata, performance, verified} uint)`

#### `get-last-token-id`
Returns the most recently minted token ID.

- **Returns**: `(response uint uint)`

#### `get-owner`
Returns the owner of a specific token ID.

- **Parameters**: `token-id` (uint)
- **Returns**: `(response (optional principal) uint)`

#### `get-token-uri`
Returns the metadata URI for a token ID.

- **Parameters**: `token-id` (uint)
- **Returns**: `(response (optional (string-ascii 256)) uint)`

## Deployment Guide

### Local Deployment (Development)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contracts:
```clarity
::deploy_contract nft-trait
::deploy_contract SportProof
```

### Testnet Deployment

1. Configure your Clarinet.toml with testnet settings:
```toml
[network]
name = "testnet"
```

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Configure mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully
4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Steps

1. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)
2. Add initial authorized manufacturers using `add-authorized-manufacturer`
3. Test minting functionality with a sample equipment NFT
4. Document the deployed contract address for frontend integration

## Security Notes

### Access Control

- **Contract Owner Privileges**: The deployer address has exclusive rights to add/remove authorized manufacturers
- **Manufacturer Authorization**: Only authorized manufacturers can mint equipment NFTs and update performance data
- **Owner Rights**: Only NFT owners can transfer or burn their tokens
- **Immutable Metadata**: Equipment metadata cannot be modified after minting to ensure authenticity

### Best Practices

1. **Manufacturer Vetting**: Carefully verify manufacturer identities before authorization
2. **Serial Number Uniqueness**: Ensure serial numbers are unique to prevent duplicate equipment certificates
3. **Performance Score Validation**: Implement off-chain validation for performance scores (0-100 range)
4. **Private Key Security**: Protect manufacturer and owner private keys using hardware wallets
5. **Transfer Verification**: Always verify recipient addresses before transferring equipment NFTs

### Known Limitations

- The `uint-to-ascii` helper function is simplified and only handles single-digit numbers (0-9)
- Token URIs are generated with a basic IPFS template and may require custom implementation
- No built-in mechanism to prevent duplicate serial numbers across different token IDs
- Performance scores are not range-validated in the contract (should be 0-100)

### Error Codes Reference

- `u100`: `err-owner-only` - Only contract owner can perform this action
- `u101`: `err-not-token-owner` - Caller is not the token owner
- `u102`: `err-token-exists` - Token already exists (not currently used)
- `u103`: `err-token-not-found` - Token does not exist
- `u104`: `err-invalid-manufacturer` - Caller is not an authorized manufacturer
- `u105`: `err-not-authorized` - Caller is not authorized for this action

### Audit Recommendations

Before mainnet deployment, consider:
- Professional smart contract audit
- Stress testing with high transaction volumes
- Edge case testing for all transfer scenarios
- Review of manufacturer authorization workflows
- Gas cost optimization analysis

## Testing

Run the test suite:
```bash
npm test
```

Run tests with coverage:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## Project Structure

```
SportProof/
├── SportProof_contract/
│   ├── contracts/
│   │   ├── SportProof.clar      # Main NFT contract
│   │   └── nft-trait.clar       # SIP-009 trait definition
│   ├── tests/                   # Contract tests
│   ├── settings/                # Clarinet settings
│   ├── Clarinet.toml           # Clarinet configuration
│   ├── package.json            # Node dependencies
│   └── vitest.config.js        # Test configuration
└── README.md                   # This file
```

## Use Cases

- **Athletic Equipment Certification**: Tennis rackets, golf clubs, running shoes
- **Professional Sports Gear**: Team equipment with verified specifications
- **Safety Equipment**: Helmets, protective gear with compliance certification
- **Performance Monitoring**: Track equipment degradation and maintenance needs
- **Resale Market**: Verify authenticity when buying/selling used equipment
- **Insurance Claims**: Provide proof of equipment ownership and condition
- **Warranty Tracking**: Link warranties to equipment NFTs
- **Counterfeit Prevention**: Verify genuine products from authorized manufacturers

## Contributing

Contributions are welcome. Please ensure:
- All tests pass before submitting pull requests
- Code follows Clarity best practices
- New features include comprehensive tests
- Documentation is updated accordingly

## License

ISC

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem. Implements the SIP-009 NFT standard for maximum compatibility with Stacks wallets and marketplaces.
