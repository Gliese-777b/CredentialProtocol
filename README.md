# CredentialProtocol

A decentralized skill attestation protocol built on the Stacks blockchain for competency certification and professional capability recognition. The protocol leverages staked validator networks and reputation accumulation scoring to create a trustworthy credential verification system.

## Overview

CredentialProtocol enables organizations and individuals to issue verifiable credentials for specific skills, which are then validated by a network of staked validators. The system incorporates economic incentives through staking requirements and reputation scoring to ensure credential integrity and validator accountability.

## Features

### Validator Network
- Staked validator registration with minimum 100 STX requirement
- Reputation-based scoring system for validators
- Active validator management with stake increase capabilities
- Validator deactivation with stake return mechanism

### Credential Management
- Issue credentials linked to specific skills
- Multi-validator attestation system for credential verification
- Automatic verification after reaching attestation threshold (3 validators)
- Credential revocation by issuer or contract owner
- Immutable credential history with blockchain timestamps

### Skill Registry
- Create and manage skill categories
- Skill name-to-ID mapping for efficient lookup
- Comprehensive skill metadata including descriptions
- Active/inactive skill status management

### Reputation System
- Three-tier reputation levels: Bronze (100+), Silver (500+), Gold (1000+)
- User reputation tracking based on verified credentials
- Validator reputation accumulation through attestations
- Contract owner capability to award bonus reputation

### Security Features
- Stake-based validator registration prevents Sybil attacks
- Multi-validator attestation requirement for credential verification
- Authorization controls for credential revocation
- Error handling with descriptive error codes

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest

### Smart Contract Details
- **Contract Name**: CredentialProtocol
- **Minimum Validator Stake**: 100 STX (100,000,000 micro-STX)
- **Verification Threshold**: 3 validator attestations
- **Reputation Rewards**:
  - +10 reputation per attestation (validators)
  - +50 reputation per verified credential (users)

### Reputation Tiers
| Tier   | Threshold | Description                    |
|--------|-----------|--------------------------------|
| Gold   | 1000+     | Highest reputation level       |
| Silver | 500+      | Intermediate reputation level  |
| Bronze | 100+      | Entry-level reputation         |
| None   | <100      | No tier qualification          |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- Node.js (v14 or higher)
- Stacks wallet for testnet/mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CredentialProtocol
```

2. Navigate to the contract directory:
```bash
cd CredentialProtocol_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract compilation:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register as a Validator

Register as a validator by staking the minimum required amount:

```clarity
(contract-call? .CredentialProtocol register-validator u100000000)
```

### Create a Skill Category

Define a new skill category:

```clarity
(contract-call? .CredentialProtocol create-skill
  "Solidity Development"
  "Expertise in writing smart contracts using Solidity language")
```

### Issue a Credential

Issue a credential to a user for a specific skill:

```clarity
(contract-call? .CredentialProtocol issue-credential
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1)
```

### Attest to a Credential

Validators attest to the validity of a credential:

```clarity
(contract-call? .CredentialProtocol attest-credential u1)
```

### Query User Reputation

Retrieve reputation information for a user:

```clarity
(contract-call? .CredentialProtocol get-user-reputation
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Check Credential Status

View details of a specific credential:

```clarity
(contract-call? .CredentialProtocol get-credential u1)
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-validator (validator principal)`
Returns validator information including stake, reputation, and attestation count.

**Returns**: `(optional { stake: uint, reputation: uint, total-attestations: uint, active: bool, joined-at: uint })`

#### `get-skill (skill-id uint)`
Retrieves skill details by skill ID.

**Returns**: `(optional { name: string-ascii 50, description: string-ascii 200, created-by: principal, active: bool })`

#### `get-credential (credential-id uint)`
Fetches credential information by credential ID.

**Returns**: `(optional { holder: principal, skill-id: uint, issuer: principal, attestations: uint, issued-at: uint, verified: bool })`

#### `get-user-reputation (user principal)`
Returns reputation data for a specific user.

**Returns**: `{ total-credentials: uint, verified-credentials: uint, reputation-score: uint }`

#### `get-attestation (credential-id uint) (validator principal)`
Checks if a validator has attested to a specific credential.

**Returns**: `(optional { attested: bool, timestamp: uint })`

#### `is-validator (address principal)`
Verifies if an address is an active validator.

**Returns**: `bool`

#### `get-total-validators`
Returns the total number of active validators.

**Returns**: `uint`

#### `get-credential-nonce`
Returns the current credential ID counter.

**Returns**: `uint`

#### `get-skill-by-name (skill-name string-ascii 50)`
Looks up skill information by name.

**Returns**: `(optional { name: string-ascii 50, description: string-ascii 200, created-by: principal, active: bool })`

#### `get-reputation-tier (reputation uint)`
Determines reputation tier based on score.

**Returns**: `string-ascii` ("Gold", "Silver", "Bronze", or "None")

### Public Functions

#### `register-validator (stake-amount uint)`
Registers the caller as a validator with specified stake amount.

**Requirements**:
- Stake amount must meet minimum requirement (100 STX)
- Address must not already be a validator

**Returns**: `(response bool uint)`

#### `increase-stake (additional-stake uint)`
Increases the stake amount for an existing validator.

**Requirements**:
- Caller must be a registered validator

**Returns**: `(response bool uint)`

#### `deactivate-validator`
Deactivates validator status and returns stake.

**Requirements**:
- Caller must be a registered validator

**Returns**: `(response bool uint)`

#### `create-skill (skill-name string-ascii 50) (description string-ascii 200)`
Creates a new skill category.

**Requirements**:
- Skill name must be unique

**Returns**: `(response uint uint)` - Returns skill ID on success

#### `issue-credential (holder principal) (skill-id uint)`
Issues a new credential to a user for a specific skill.

**Requirements**:
- Skill must exist and be active

**Returns**: `(response uint uint)` - Returns credential ID on success

#### `attest-credential (credential-id uint)`
Allows validators to attest to a credential's validity.

**Requirements**:
- Caller must be an active validator
- Validator must not have already attested to this credential
- Credential must exist

**Returns**: `(response bool uint)`

**Side Effects**:
- Increases credential attestation count
- Marks credential as verified after 3 attestations
- Awards +10 reputation to validator
- Awards +50 reputation to credential holder upon verification

#### `revoke-credential (credential-id uint)`
Revokes a credential, removing its verified status.

**Requirements**:
- Caller must be the credential issuer or contract owner

**Returns**: `(response bool uint)`

#### `award-reputation (user principal) (amount uint)`
Awards bonus reputation points to a user (admin function).

**Requirements**:
- Caller must be contract owner

**Returns**: `(response bool uint)`

## Error Codes

| Code | Constant                     | Description                              |
|------|------------------------------|------------------------------------------|
| 100  | err-owner-only               | Action restricted to contract owner      |
| 101  | err-not-validator            | Caller is not an active validator        |
| 102  | err-insufficient-stake       | Stake amount below minimum requirement   |
| 103  | err-credential-not-found     | Credential ID does not exist             |
| 104  | err-already-attested         | Validator already attested to credential |
| 105  | err-invalid-skill            | Skill does not exist or is inactive      |
| 106  | err-not-authorized           | Caller lacks authorization               |
| 107  | err-already-validator        | Address already registered as validator  |
| 108  | err-validator-not-found      | Validator does not exist                 |
| 109  | err-insufficient-reputation  | User lacks required reputation           |

## Deployment Guide

### Development Network (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .CredentialProtocol <function-name> <args>)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure sufficient STX for deployment transaction fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify deployment on [Stacks Explorer (Mainnet)](https://explorer.stacks.co/)

### Post-Deployment Steps

1. Verify contract functions are accessible
2. Register initial validators
3. Create foundational skill categories
4. Monitor validator network growth
5. Track credential issuance and attestations

## Security Considerations

### Smart Contract Security

1. **Stake Slashing**: Current implementation does not include stake slashing for malicious validators. Consider implementing penalties for false attestations in production.

2. **STX Transfer Implementation**: The contract includes placeholder comments for STX transfers. Implement actual `stx-transfer?` calls before mainnet deployment:
```clarity
(stx-transfer? stake-amount tx-sender (as-contract tx-sender))
```

3. **Reentrancy Protection**: Clarity's design prevents reentrancy attacks by default.

4. **Access Controls**: All administrative functions properly check authorization.

### Operational Security

1. **Validator Verification**: Implement off-chain processes to verify validator credentials and identity.

2. **Skill Category Management**: Consider implementing a governance mechanism for skill category creation in production.

3. **Reputation Manipulation**: Monitor for coordinated attestation patterns that could indicate reputation farming.

4. **Credential Revocation**: Establish clear policies for credential revocation to prevent abuse.

### Best Practices

1. Conduct thorough testing on testnet before mainnet deployment
2. Implement monitoring for unusual attestation patterns
3. Establish a validator onboarding process with identity verification
4. Create clear documentation for credential issuers
5. Implement regular security audits
6. Consider bug bounty programs for responsible disclosure
7. Maintain emergency pause functionality for critical issues

## Architecture

### Data Structure Overview

```
Validators
├── Stake Amount
├── Reputation Score
├── Total Attestations
├── Active Status
└── Join Timestamp

Skills
├── Name
├── Description
├── Creator
└── Active Status

Credentials
├── Holder Address
├── Skill ID
├── Issuer Address
├── Attestation Count
├── Issue Timestamp
└── Verified Status

User Reputation
├── Total Credentials
├── Verified Credentials
└── Reputation Score
```

### Workflow

1. **Validator Registration**: Users stake STX to become validators
2. **Skill Creation**: Community members create skill categories
3. **Credential Issuance**: Issuers grant credentials to users
4. **Attestation Process**: Validators review and attest to credentials
5. **Verification**: Credentials become verified after threshold attestations
6. **Reputation Accumulation**: Users and validators earn reputation through participation

## Development

### Project Structure

```
CredentialProtocol/
├── CredentialProtocol_contract/
│   ├── contracts/
│   │   └── CredentialProtocol.clar
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── tests/
│   ├── Clarinet.toml
│   └── package.json
└── README.md
```

### Running Tests

Execute the test suite:
```bash
clarinet test
```

### Local Development

Start a local Clarity REPL:
```bash
clarinet console
```

### Code Quality

Check contract for issues:
```bash
clarinet check
```

## Roadmap

### Phase 1: Core Protocol (Current)
- Validator network establishment
- Credential issuance and attestation
- Basic reputation system

### Phase 2: Enhanced Features
- Stake slashing for malicious behavior
- Advanced reputation algorithms
- Credential expiration and renewal
- Multi-signature credential issuance

### Phase 3: Ecosystem Integration
- Web interface for credential management
- API for third-party integrations
- Mobile wallet integration
- Credential verification widgets

### Phase 4: Governance
- Decentralized governance for protocol upgrades
- Community-driven skill category proposals
- Validator performance metrics dashboard

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

This project is licensed under the MIT License. See LICENSE file for details.

## Contact

For questions, suggestions, or security concerns, please open an issue on the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Special thanks to the Stacks community for tooling and support.
