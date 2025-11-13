# NexCore Creator

## Description

NexCore Creator is a decentralized patronage ecosystem built on the Stacks blockchain that revolutionizes how creators monetize their work through dynamic value-sharing smart contracts and cryptographic intellectual property protection. The platform introduces Temporal Revenue Streams where patrons purchase time-locked support contracts that automatically distribute payments based on creator performance metrics, engagement rates, and milestone achievements.

Unlike traditional subscription models, patrons become stakeholders in creator success through Patronage Equity Tokens (PET) that appreciate based on creator growth and content performance. The contract implements a Proof of Creative Work mechanism that validates original content through on-chain fingerprinting, cross-reference verification, and community validation. Smart contracts feature graduated royalty distribution where original creators maintain primary ownership while derivative works generate shared revenue streams.

The platform serves digital artists, musicians, writers, and content creators who struggle with platform dependency and unfair revenue splits. The system includes tier-based patronage (Bronze, Silver, Gold, Platinum), Creator DAOs, emergency creator funds, and supports fractional ownership of creative works while maintaining creator control over artistic direction.

## Features

- **Creator Registration & Profiles**: Register as a creator with name, bio, reputation scoring, and comprehensive tracking of patrons, revenue, and activity status
- **Temporal Patronage Contracts**: Time-locked support contracts with customizable tiers (Bronze/Silver/Gold/Platinum), periodic payments, and performance multipliers
- **Patronage Equity Tokens (PET)**: Patrons receive equity tokens (1000 PET per STX) that appreciate with creator growth, creating stakeholder alignment
- **Content Registration & IP Protection**: Register creative works with cryptographic fingerprints and content hashes for provenance verification
- **Community Content Verification**: Decentralized verification system where community validates content authenticity with scoring mechanisms
- **Derivative Works Tracking**: Register derivative works with automated royalty splits (up to 50%) between original and derivative creators
- **Tier-Based Pricing**: Dynamic pricing with Bronze (1x), Silver (2x), Gold (4x), and Platinum (8x) multipliers
- **Creator Milestones**: Set and track performance milestones with automated reward distribution upon completion
- **Reputation System**: Creator reputation scores (0-1000) that affect eligibility for emergency funds and influence equity token value
- **Emergency Creator Fund**: Community-funded safety net for creators with high reputation scores (500+)
- **Automated Revenue Distribution**: 5% platform fee with automatic payment splitting between creators and platform
- **Contract Management**: Patrons can cancel contracts, process periodic payments, and manage their patronage portfolio

## Contract Functions

### Read-Only Functions

**get-creator** `(creator-id uint) -> (optional creator-data)`
Retrieves complete creator profile including address, name, bio, reputation score, total patrons, revenue, and activity status.

**get-creator-id-by-address** `(creator-address principal) -> (optional uint)`
Returns creator ID for a given principal address.

**get-content** `(content-id uint) -> (optional content-data)`
Fetches content details including creator, title, hashes, fingerprint, verification status, royalties, earnings, and derivative count.

**get-patronage-contract** `(contract-id uint) -> (optional contract-data)`
Returns patronage contract details with patron, creator, tier, amounts, duration, payment history, and active status.

**get-patronage-equity** `(patron principal, creator-id uint) -> (optional equity-data)`
Retrieves Patronage Equity Token holdings showing tokens owned, initial investment, current value, and acquisition time.

**get-content-verification** `(content-id uint, verifier principal) -> (optional verification-data)`
Returns verification record with verification status, score, and timestamp.

**get-derivative-work** `(derivative-id uint) -> (optional derivative-data)`
Fetches derivative work information including original content ID, derivative ID, royalty split percentage, and total distributed.

**get-milestone** `(creator-id uint, milestone-id uint) -> (optional milestone-data)`
Returns milestone details with description, target metrics, current progress, reward amount, and completion status.

**get-creator-dao** `(dao-id uint) -> (optional dao-data)`
Retrieves Creator DAO information including associated creator, name, members, governance tokens, and treasury balance.

**calculate-equity-value** `(initial-investment uint, initial-reputation uint, current-reputation uint) -> (response uint)`
Calculates current value of Patronage Equity Tokens based on creator reputation growth.

**get-tier-price** `(tier uint, base-price uint) -> (response uint)`
Computes tier pricing with multipliers: Bronze (1x), Silver (2x), Gold (4x), Platinum (8x).

### Public Functions

**register-creator** `(name string-ascii, bio string-utf8) -> (response uint)`
Registers a new creator profile with initial reputation score of 100. Returns creator-id.

**register-content** `(creator-id uint, title string-ascii, content-hash buff, fingerprint buff, royalty-percentage uint) -> (response uint)`
Registers creative work with cryptographic proof of ownership. Royalty percentage must be ≤100%. Returns content-id.

**create-patronage-contract** `(creator-id uint, tier uint, amount-per-period uint, duration-blocks uint) -> (response uint)`
Creates temporal patronage contract with tier selection (1-4), periodic payment amount, and duration. Transfers initial payment, issues PET tokens, and updates creator patron count. Returns contract-id.

**process-patronage-payment** `(contract-id uint) -> (response uint)`
Processes periodic payment for active patronage contract. Deducts 5% platform fee, distributes remainder to creator, and updates payment records.

**verify-content** `(content-id uint, verification-score uint) -> (response bool)`
Community members verify content authenticity with scores 0-100. Scores ≥80 mark content as verified.

**register-derivative** `(original-content-id uint, derivative-title string-ascii, derivative-hash buff, derivative-fingerprint buff, royalty-split-percentage uint) -> (response uint)`
Registers derivative work based on original content. Royalty split capped at 50%. Tracks relationship and updates original content derivative count.

**update-creator-reputation** `(creator-id uint, new-score uint) -> (response bool)`
Admin-only function to update creator reputation score (0-1000).

**create-milestone** `(creator-id uint, milestone-id uint, description string-utf8, target-metric uint, reward-amount uint) -> (response bool)`
Creator sets performance milestone with target metrics and reward pool.

**complete-milestone** `(creator-id uint, milestone-id uint) -> (response bool)`
Completes milestone when target metric is reached, releasing reward funds to creator.

**contribute-to-emergency-fund** `(amount uint) -> (response bool)`
Contribute STX to the emergency creator fund pool.

**request-emergency-assistance** `(creator-id uint, amount uint) -> (response bool)`
Creators with reputation ≥500 can request emergency fund disbursement.

**cancel-patronage-contract** `(contract-id uint) -> (response bool)`
Patron cancels active patronage contract, stopping future payments.

**update-platform-fee** `(new-fee-percentage uint) -> (response bool)`
Admin-only function to adjust platform fee (max 20%).

## Usage Examples

### Register as Creator

```clarity
;; Register as a digital artist
(contract-call? .nexcore-creator register-creator
  "Alice Digital"
  u"Digital artist specializing in generative art and NFT collections. Creating unique blockchain-native experiences.")

;; Returns: (ok u1) - creator-id
```

### Register Creative Content

```clarity
;; Register artwork with cryptographic proof
(contract-call? .nexcore-creator register-content
  u1 ;; creator-id
  "Quantum Dreams Collection #001"
  0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890 ;; content hash
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef ;; fingerprint
  u15) ;; 15% royalty on derivatives

;; Returns: (ok u1) - content-id
```

### Create Patronage Contract

```clarity
;; Patron supports creator with Gold tier patronage
(contract-call? .nexcore-creator create-patronage-contract
  u1 ;; creator-id
  u3 ;; Gold tier
  u5000000 ;; 5 STX per period
  u52560) ;; ~1 year duration (assuming ~10 min blocks)

;; Returns: (ok u1) - contract-id
;; Patron receives 5,000,000 PET tokens (5 STX * 1000)
```

### Process Patronage Payments

```clarity
;; Patron makes periodic payment
(contract-call? .nexcore-creator process-patronage-payment u1)

;; Deducts 5% platform fee (0.25 STX)
;; Transfers 4.75 STX to creator
;; Returns: (ok u5000000)
```

### Community Content Verification

```clarity
;; Community member verifies content authenticity
(contract-call? .nexcore-creator verify-content
  u1 ;; content-id
  u85) ;; verification score

;; Score ≥80 marks content as verified
;; Returns: (ok true)
```

### Register Derivative Work

```clarity
;; Artist creates remix/derivative of original work
(contract-call? .nexcore-creator register-derivative
  u1 ;; original-content-id
  "Quantum Dreams Remix #001"
  0xfedcba0987654321fedcba0987654321fedcba0987654321fedcba0987654321
  0x9876543210fedcba9876543210fedcba9876543210fedcba9876543210fedcba
  u20) ;; 20% royalty split to original creator

;; Returns: (ok u2) - new content-id for derivative
```

### Create and Complete Milestones

```clarity
;; Creator sets milestone for 1000 patrons
(contract-call? .nexcore-creator create-milestone
  u1 ;; creator-id
  u1 ;; milestone-id
  u"Reach 1000 active patrons"
  u1000 ;; target metric
  u100000000) ;; 100 STX reward

;; Later, when target is reached
(contract-call? .nexcore-creator complete-milestone u1 u1)
;; Releases 100 STX reward to creator
;; Returns: (ok true)
```

### Patronage Equity Value Calculation

```clarity
;; Check equity appreciation based on creator growth
(contract-call? .nexcore-creator calculate-equity-value
  u5000000 ;; initial investment (5 STX)
  u100 ;; initial reputation
  u750) ;; current reputation

;; Returns: (ok u37500000) - 7.5x growth
;; Original 5 STX investment now worth 37.5 STX
```

### Emergency Fund Support

```clarity
;; Community contributes to emergency fund
(contract-call? .nexcore-creator contribute-to-emergency-fund u10000000) ;; 10 STX

;; Creator with high reputation requests assistance
(contract-call? .nexcore-creator request-emergency-assistance
  u1 ;; creator-id
  u5000000) ;; 5 STX request

;; Returns: (ok true) if reputation ≥500
```

### Tier Pricing

```clarity
;; Calculate Gold tier pricing
(contract-call? .nexcore-creator get-tier-price
  u3 ;; Gold tier
  u1000000) ;; 1 STX base price

;; Returns: (ok u4000000) - 4 STX (4x multiplier)
```

## Testing

To run tests for the NexCore Creator contract:

```bash
# Install dependencies
npm install

# Run test suite
npm test

# Run clarinet check for contract validation
clarinet check

# Run specific test file
npm test -- nexcore-creator.test.ts
```

### Test Coverage Areas

- Creator registration and profile management
- Content registration with cryptographic fingerprinting
- Patronage contract creation and lifecycle
- Patronage Equity Token issuance and value calculation
- Periodic payment processing with platform fees
- Community content verification mechanisms
- Derivative work registration and royalty splits
- Tier-based pricing calculations
- Milestone creation and completion
- Reputation score updates and impacts
- Emergency fund contributions and disbursements
- Contract cancellation flows
- Edge cases and authorization checks
