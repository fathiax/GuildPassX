# Gas-Optimized Cross-Chain NFT-based Gaming Guild Membership System

A comprehensive smart contract solution built in Clarity for the Stacks blockchain that enables gaming guilds to manage memberships through NFT badges with cross-chain functionality.

##  Overview

This smart contract provides a decentralized membership management system for gaming guilds. Members can join different membership tiers, receive NFT badges as proof of membership, and even claim memberships from other blockchain networks through a bridge oracle system.

##  Key Features

###  Tiered Membership System
- **Flexible Tiers**: Guild masters can create custom membership tiers with unique names, fees, and validity periods
- **NFT Badges**: Each membership is represented by a unique NFT badge that serves as proof of membership
- **Expiration Management**: Memberships have configurable expiration periods based on block height

###  Cross-Chain Bridge Functionality
- **Multi-Realm Support**: Accept membership proofs from other blockchain networks
- **Oracle-Based Verification**: Secure bridge oracle system prevents double-claiming
- **Claim Tracking**: Comprehensive tracking of cross-chain membership claims

###  Payment & Sponsorship
- **STX Payments**: Membership fees paid in STX tokens
- **Sponsorship System**: Existing members can sponsor new member registrations
- **Automated Collection**: Fees automatically transferred to guild treasury

###  Badge Management
- **Transferable NFTs**: Members can transfer their membership badges to others
- **Ownership Tracking**: Real-time tracking of badge ownership and membership status
- **Metadata Support**: Built-in metadata URI support for badge customization

##  Contract Functions

### Public Functions

#### Guild Management
- **`establish-membership-tier`**: Create new membership tiers (Guild Master only)
- **`update-bridge-oracle`**: Update the cross-chain bridge oracle address (Guild Master only)

#### Membership Operations
- **`join-guild`**: Join the guild by purchasing a membership tier
- **`sponsor-membership`**: Sponsor another user's membership
- **`bridge-realm-membership`**: Claim membership from another blockchain (Oracle only)
- **`transfer-badge`**: Transfer your membership badge to another user

#### Read-Only Functions
- **`get-membership-info`**: Retrieve membership details by ID
- **`get-tier-details`**: Get information about specific membership tiers
- **`is-realm-token-claimed`**: Check if a cross-chain token has been claimed
- **`get-badge-owner`**: Get the current owner of a membership badge
- **`get-latest-membership-id`**: Get the most recent membership ID
- **`get-badge-metadata`**: Retrieve badge metadata URI

##  Contract Architecture

### Data Structures

#### Membership Tiers
```clarity
{
  tier-name: (string-ascii 50),
  membership-fee: uint,
  validity-period: uint
}
```

#### Guild Memberships
```clarity
{
  member: principal,
  tier-id: uint,
  expiry-block: uint
}
```

#### Cross-Realm Claims
```clarity
{
  realm: (string-ascii 20),
  token-id: (string-ascii 66)
}
```

### Error Codes
- `u100`: Not authorized
- `u102`: Not found
- `u103`: Invalid input
- `u104`: Already claimed
- `u105`: Invalid principal
- `u106`: Insufficient funds

##  Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for membership fees and gas
- Access to a Stacks blockchain node or service

### Deployment
1. Deploy the contract to the Stacks blockchain
2. The deployer automatically becomes the Guild Master
3. Create initial membership tiers using `establish-membership-tier`
4. Configure bridge oracle if cross-chain functionality is needed

### Usage Examples

#### Creating a Membership Tier
```clarity
;; Create a "Gold" tier with 1000 STX fee, valid for 144 blocks (~24 hours)
(contract-call? .guild-membership establish-membership-tier "Gold" u1000000 u144)
```

#### Joining the Guild
```clarity
;; Join tier 1 (pay the required fee automatically)
(contract-call? .guild-membership join-guild u1)
```

#### Sponsoring a Member
```clarity
;; Sponsor a new member for tier 1
(contract-call? .guild-membership sponsor-membership u1 'SP1234567890ABCDEF...)
```

#### Transferring a Badge
```clarity
;; Transfer badge #1 from current owner to new member
(contract-call? .guild-membership transfer-badge u1 tx-sender 'SP1234567890ABCDEF...)
```

##  Security Features

### Access Control
- **Guild Master Privileges**: Only deployer can create tiers and update oracle
- **Ownership Verification**: Badge transfers require sender authorization
- **Oracle Authentication**: Cross-chain claims restricted to authorized oracle

### Anti-Fraud Measures
- **Double-Claim Prevention**: Cross-chain tokens can only be claimed once
- **Input Validation**: Comprehensive validation of all user inputs
- **Balance Checks**: Ensures sufficient funds before processing payments

### Gas Optimization
- **Efficient Data Structures**: Optimized mappings reduce gas costs
- **Minimal State Changes**: Functions designed to minimize blockchain writes
- **Batch Operations**: Where possible, multiple operations combined

##  Cross-Chain Integration

The bridge system allows users to claim guild memberships by proving ownership of NFTs or tokens on other blockchains:

1. **Oracle Setup**: Guild master configures trusted bridge oracle
2. **Claim Submission**: Oracle verifies external blockchain proof
3. **Membership Issuance**: Valid claims result in new membership badges
4. **Claim Tracking**: System prevents duplicate claims across chains

##  Use Cases

### Gaming Guilds
- **Tournament Entry**: Use badges as entry tickets for guild tournaments
- **Resource Access**: Gate guild resources behind membership tiers
- **Governance Rights**: Different tiers could have varying voting power

### DAO Governance
- **Proposal Rights**: Membership tiers determine proposal creation rights
- **Voting Weight**: Higher tiers receive more voting power
- **Treasury Access**: Multi-tier access to guild treasury funds

### Community Building
- **Social Status**: Visible membership tiers create community hierarchy
- **Rewards Distribution**: Tier-based reward distribution systems
- **Event Access**: Exclusive events for premium tier members

## 🔧 Development & Testing

### Local Development
1. Install Clarinet for local Clarity development
2. Clone and set up the project
3. Run local tests using Clarinet
4. Deploy to testnet before mainnet

### Testing Checklist
- [ ] Membership tier creation and validation
- [ ] Payment processing and fee collection
- [ ] NFT minting and transfer functionality
- [ ] Cross-chain claim prevention
- [ ] Access control and authorization
- [ ] Error handling and edge cases

## Future Enhancements

### Planned Features
- **Membership Renewal**: Automatic or manual membership renewal system
- **Bulk Operations**: Batch membership operations for gas efficiency
- **Advanced Metadata**: Dynamic metadata based on member achievements
- **Integration APIs**: RESTful APIs for easier dApp integration

### Potential Upgrades
- **Multi-Guild Support**: Support for multiple guilds in single contract
- **Reward Systems**: Built-in reward distribution mechanisms
- **Social Features**: Member communication and interaction features
- **Analytics Dashboard**: Comprehensive membership analytics
