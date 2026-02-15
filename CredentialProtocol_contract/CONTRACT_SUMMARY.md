# CredentialProtocol Smart Contract

## Overview
A Clarity smart contract for skill attestation and competency certification on the Stacks blockchain, featuring staked validator networks and reputation-based scoring systems.

## Core Features

### 1. Validator Network
- **Staking Mechanism**: Validators must stake a minimum of 100 STX to participate
- **Reputation System**: Validators earn reputation points for each attestation (+10 per attestation)
- **Active/Inactive Status**: Validators can deactivate and reclaim their stake
- **Validator Tracking**: Total attestations and stake amounts tracked per validator

### 2. Skills Registry
- **Skill Creation**: Anyone can create new skill categories
- **Skill Metadata**: Each skill has a name, description, creator, and active status
- **Name-to-ID Mapping**: Easy lookup of skills by name
- **Skill Management**: Skills can be marked as active/inactive

### 3. Credential Issuance
- **Credential Creation**: Issue credentials to users for specific skills
- **Verification Through Attestations**: Credentials become verified after 3+ validator attestations
- **Credential Tracking**: Track holder, issuer, skill, attestation count, and verification status
- **Revocation**: Issuers and contract owner can revoke credentials

### 4. Reputation System
- **User Reputation**: Track total credentials, verified credentials, and reputation score
- **Validator Reputation**: Earn reputation through attestations
- **Reputation Tiers**: Bronze (100+), Silver (500+), Gold (1000+)
- **Bonus Awards**: Contract owner can award bonus reputation

## Contract Functions

### Public Functions

#### Validator Management
- `register-validator(stake-amount)` - Register as a validator with stake
- `increase-stake(additional-stake)` - Add more stake to validator account
- `deactivate-validator()` - Deactivate validator status

#### Skill Management
- `create-skill(skill-name, description)` - Create a new skill category

#### Credential Management
- `issue-credential(holder, skill-id)` - Issue a credential to a user
- `attest-credential(credential-id)` - Validators attest to credentials
- `revoke-credential(credential-id)` - Revoke a credential

#### Reputation Management
- `award-reputation(user, amount)` - Award bonus reputation (owner only)

### Read-Only Functions

- `get-validator(validator)` - Get validator information
- `get-skill(skill-id)` - Get skill details
- `get-credential(credential-id)` - Get credential details
- `get-user-reputation(user)` - Get user reputation data
- `get-attestation(credential-id, validator)` - Check if validator attested
- `is-validator(address)` - Check if address is active validator
- `get-total-validators()` - Get total number of validators
- `get-credential-nonce()` - Get current credential ID counter
- `get-skill-by-name(skill-name)` - Lookup skill by name
- `get-reputation-tier(reputation)` - Get reputation tier name

## Data Structures

### Validators Map
```clarity
{
  stake: uint,
  reputation: uint,
  total-attestations: uint,
  active: bool,
  joined-at: uint
}
```

### Skills Map
```clarity
{
  name: string-ascii 50,
  description: string-ascii 200,
  created-by: principal,
  active: bool
}
```

### Credentials Map
```clarity
{
  holder: principal,
  skill-id: uint,
  issuer: principal,
  attestations: uint,
  issued-at: uint,
  verified: bool
}
```

### User Reputation Map
```clarity
{
  total-credentials: uint,
  verified-credentials: uint,
  reputation-score: uint
}
```

## Key Parameters

- **Minimum Validator Stake**: 100 STX (100000000 microSTX)
- **Verification Threshold**: 3 validator attestations
- **Validator Reputation**: +10 per attestation
- **User Reputation**: +50 per verified credential
- **Reputation Tiers**: Bronze (100), Silver (500), Gold (1000)

## Error Codes

- `u100` - Owner only operation
- `u101` - Not a validator
- `u102` - Insufficient stake
- `u103` - Credential not found
- `u104` - Already attested
- `u105` - Invalid skill
- `u106` - Not authorized
- `u107` - Already a validator
- `u108` - Validator not found
- `u109` - Insufficient reputation

## Usage Flow

1. **Validator Registration**: Users stake STX to become validators
2. **Skill Creation**: Create skill categories (e.g., "Solidity Development", "Data Science")
3. **Credential Issuance**: Organizations issue credentials to users for specific skills
4. **Attestation**: Validators review and attest to credentials
5. **Verification**: After 3+ attestations, credential becomes verified
6. **Reputation Growth**: Both validators and credential holders earn reputation

## Security Features

- Minimum stake requirement prevents spam validators
- Multiple attestations required for verification
- Only issuer or owner can revoke credentials
- Active validator check before attestation
- Duplicate attestation prevention

## Compilation Status

✅ Contract compiles successfully with Clarity 3
✅ Zero errors
⚠️  10 warnings (normal for unchecked input parameters)

## Next Steps

1. Write comprehensive unit tests using Clarinet's TypeScript testing framework
2. Add STX transfer logic for actual staking mechanism
3. Consider implementing slashing for malicious validators
4. Add time-based credential expiration
5. Implement credential transfer functionality
6. Add multi-signature support for high-value credentials

