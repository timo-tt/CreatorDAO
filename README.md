# CreatorDAO

A decentralized platform for tracking and indexing creator economy metrics on the Stacks blockchain, including platform performance, content tool adoption, and social commerce revenue.

## Overview

CreatorDAO is a comprehensive smart contract system designed to create a transparent, decentralized index of the creator economy. It tracks influencer platforms, content tools, and social commerce infrastructure, providing verifiable on-chain data about creator monetization, platform performance, and tool adoption across the creator ecosystem.

## Features

- **Platform Registry**: Track and index influencer platforms and social commerce tools with detailed metrics
- **Creator Profiles**: Decentralized creator identity with follower counts, earnings, and verification status
- **Platform-Creator Relationships**: Monitor individual creator performance across multiple platforms
- **Content Tools Index**: Track adoption rates and ratings of creator economy tools
- **Revenue Metrics**: Aggregate and record revenue data across platforms and time periods
- **Verification System**: Contract owner can verify legitimate creators
- **Multi-Platform Support**: Creators can join and track performance across unlimited platforms
- **Transparent Analytics**: All metrics are stored on-chain and publicly accessible

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: CreatorDAO

### Data Structures

The contract maintains five primary data maps:

1. **Platforms**: Registry of influencer platforms and social commerce tools
2. **Creators**: Individual creator profiles and aggregate statistics
3. **Platform-Creators**: Relationship tracking between creators and platforms
4. **Content-Tools**: Index of creator economy tools and their adoption metrics
5. **Revenue-Metrics**: Time-series revenue data for platforms

### Key Constants

- `contract-owner`: The deployer of the contract
- `err-owner-only` (u100): Owner-only function error
- `err-not-found` (u101): Resource not found error
- `err-already-exists` (u102): Duplicate entry error
- `err-unauthorized` (u103): Unauthorized access error
- `err-invalid-value` (u104): Invalid input value error

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CreatorDAO
```

2. Navigate to the contract directory:
```bash
cd CreatorDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a Platform

```clarity
(contract-call? .CreatorDAO register-platform "TikTok" "social-media")
;; Returns: (ok u1) - platform ID
```

### Register as a Creator

```clarity
(contract-call? .CreatorDAO register-creator "jane-creator")
;; Returns: (ok true)
```

### Join a Platform

```clarity
(contract-call? .CreatorDAO join-platform
    u1          ;; platform-id
    u10000      ;; follower-count
    u350        ;; engagement-rate (3.5% stored as 350 basis points)
)
;; Returns: (ok true)
```

### Update Creator Revenue

```clarity
(contract-call? .CreatorDAO update-creator-revenue
    u1                                      ;; platform-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; creator-address
    u5000000                                ;; revenue in micro-STX
)
;; Returns: (ok true)
```

### Register a Content Tool

```clarity
(contract-call? .CreatorDAO register-content-tool
    u1
    "VideoEditor Pro"
    "video-editing"
)
;; Returns: (ok true)
```

### Record Revenue Metrics

```clarity
(contract-call? .CreatorDAO record-revenue-metric
    u1          ;; metric-id
    u1          ;; platform-id
    "2024-01"   ;; period
    u10000000   ;; total-revenue
    u500        ;; transaction-count
)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### `register-platform`
```clarity
(register-platform (name (string-ascii 100)) (platform-type (string-ascii 50)))
```
Registers a new platform in the ecosystem. Platform types include "social-media", "content-tool", or "commerce".

**Parameters**:
- `name`: Platform name (max 100 characters)
- `platform-type`: Category of platform (max 50 characters)

**Returns**: `(ok uint)` - The newly created platform ID

**Access**: Public

---

#### `register-creator`
```clarity
(register-creator (username (string-ascii 50)))
```
Registers a new creator profile.

**Parameters**:
- `username`: Creator's username (max 50 characters)

**Returns**: `(ok true)` on success

**Access**: Public

**Errors**:
- `err-already-exists`: Creator already registered
- `err-invalid-value`: Empty username

---

#### `join-platform`
```clarity
(join-platform (platform-id uint) (follower-count uint) (engagement-rate uint))
```
Associates a creator with a platform and records their metrics.

**Parameters**:
- `platform-id`: ID of the platform to join
- `follower-count`: Number of followers on the platform
- `engagement-rate`: Engagement rate in basis points (100 = 1%)

**Returns**: `(ok true)` on success

**Access**: Registered creators only

**Errors**:
- `err-not-found`: Platform or creator not found
- `err-already-exists`: Already joined this platform
- `err-invalid-value`: Platform is inactive

---

#### `update-creator-revenue`
```clarity
(update-creator-revenue (platform-id uint) (creator-address principal) (revenue uint))
```
Updates revenue for a creator on a specific platform. Only callable by platform owner or contract owner.

**Parameters**:
- `platform-id`: Platform identifier
- `creator-address`: Creator's principal address
- `revenue`: Revenue amount to add

**Returns**: `(ok true)` on success

**Access**: Platform creator or contract owner

**Errors**:
- `err-not-found`: Platform or creator not found
- `err-unauthorized`: Caller not authorized

---

#### `register-content-tool`
```clarity
(register-content-tool (tool-id uint) (name (string-ascii 100)) (category (string-ascii 50)))
```
Registers a new content creation tool in the index.

**Parameters**:
- `tool-id`: Unique identifier for the tool
- `name`: Tool name (max 100 characters)
- `category`: Tool category (e.g., "video-editing", "analytics", "monetization")

**Returns**: `(ok true)` on success

**Access**: Public

**Errors**:
- `err-already-exists`: Tool ID already registered
- `err-invalid-value`: Empty name

---

#### `record-revenue-metric`
```clarity
(record-revenue-metric (metric-id uint) (platform-id uint) (period (string-ascii 20)) (revenue uint) (transaction-count uint))
```
Records aggregated revenue metrics for a platform during a specific period.

**Parameters**:
- `metric-id`: Unique identifier for this metric entry
- `platform-id`: Platform identifier
- `period`: Time period (e.g., "2024-01")
- `revenue`: Total revenue for the period
- `transaction-count`: Number of transactions

**Returns**: `(ok true)` on success

**Access**: Platform creator or contract owner

**Errors**:
- `err-not-found`: Platform not found
- `err-unauthorized`: Caller not authorized

---

#### `update-tool-adoption`
```clarity
(update-tool-adoption (tool-id uint) (adoption-delta uint))
```
Increments the adoption count for a content tool.

**Parameters**:
- `tool-id`: Tool identifier
- `adoption-delta`: Amount to increase adoption count

**Returns**: `(ok true)` on success

**Access**: Tool creator only

**Errors**:
- `err-not-found`: Tool not found
- `err-unauthorized`: Caller is not the tool creator

---

#### `verify-creator`
```clarity
(verify-creator (creator-address principal))
```
Marks a creator as verified. Only callable by contract owner.

**Parameters**:
- `creator-address`: Principal address of creator to verify

**Returns**: `(ok true)` on success

**Access**: Contract owner only

**Errors**:
- `err-not-found`: Creator not found
- `err-owner-only`: Caller is not contract owner

---

### Read-Only Functions

#### `get-platform`
```clarity
(get-platform (platform-id uint))
```
Retrieves platform details by ID.

**Returns**: Platform data or none if not found

---

#### `get-creator`
```clarity
(get-creator (creator-address principal))
```
Retrieves creator profile by address.

**Returns**: Creator data or none if not found

---

#### `get-platform-creator`
```clarity
(get-platform-creator (platform-id uint) (creator-address principal))
```
Retrieves the relationship data between a platform and creator.

**Returns**: Platform-creator relationship data or none if not found

---

#### `get-content-tool`
```clarity
(get-content-tool (tool-id uint))
```
Retrieves content tool details by ID.

**Returns**: Tool data or none if not found

---

#### `get-revenue-metric`
```clarity
(get-revenue-metric (metric-id uint))
```
Retrieves revenue metric data by ID.

**Returns**: Revenue metric data or none if not found

---

#### `get-total-platforms`
```clarity
(get-total-platforms)
```
Returns the total number of registered platforms.

**Returns**: `(ok uint)` - Total platform count

---

#### `get-total-creators`
```clarity
(get-total-creators)
```
Returns the total number of registered creators.

**Returns**: `(ok uint)` - Total creator count

---

#### `get-total-revenue`
```clarity
(get-total-revenue)
```
Returns the aggregate revenue across all platforms.

**Returns**: `(ok uint)` - Total revenue

---

#### `get-contract-owner`
```clarity
(get-contract-owner)
```
Returns the contract owner's principal.

**Returns**: `(ok principal)` - Contract owner address

---

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Save the contract address and transaction ID for reference

### Post-Deployment Steps

1. Verify the contract on a Stacks explorer
2. Test read-only functions to confirm deployment
3. Document the deployed contract address
4. Set up monitoring for contract interactions
5. Create initial platform and creator entries if needed

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to verify creators
- **Platform Creators**: Can update revenue for creators on their platforms
- **Tool Creators**: Can update adoption metrics for their tools
- **Public Access**: Platform and creator registration is open to all users

### Best Practices

1. **Input Validation**: All user inputs are validated for non-empty strings and valid IDs
2. **Existence Checks**: Functions verify entity existence before operations
3. **Authorization**: Revenue updates and verification require appropriate permissions
4. **No Reentrancy**: Contract uses Clarity's built-in protection against reentrancy
5. **Integer Overflow**: Clarity provides automatic overflow protection

### Known Limitations

1. **No Platform Removal**: Once created, platforms cannot be deleted (only deactivated)
2. **Fixed IDs**: Platform and tool IDs must be managed carefully to avoid conflicts
3. **No Native Token**: Contract tracks revenue in external units, not a native token
4. **Engagement Rate Format**: Stored as basis points (350 = 3.5%) to avoid decimals

### Recommendations

- Regularly verify creator authenticity before verification
- Monitor platform registration for spam or duplicate entries
- Implement off-chain verification for revenue data accuracy
- Consider rate limiting for high-frequency operations
- Maintain off-chain backups of critical platform and creator data
- Use multi-signature wallets for contract owner operations in production

### Audit Status

This contract has not been formally audited. Users should:
- Review the source code thoroughly before deployment
- Test extensively on testnet before mainnet deployment
- Consider engaging a professional security audit for production use
- Monitor contract interactions for unusual activity

## License

This project is provided as-is without a specified license. Please contact the project maintainers for licensing information before use in production environments.

## Contributing

Contributions are welcome. Please ensure all changes include:
- Comprehensive tests
- Updated documentation
- Security considerations
- Backward compatibility notes

## Support

For questions, issues, or feature requests, please open an issue in the project repository.
