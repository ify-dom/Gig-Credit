# GigCredit Smart Contract

A decentralized credit delegation system built on the Stacks blockchain that enables platforms to provide credit lines to gig workers for equipment purchases and emergency funds.

## Overview

GigCredit solves the problem of financial accessibility for gig workers by allowing trusted platforms to allocate credit that workers can use for essential purchases. The system tracks credit usage, repayments, and maintains a complete transaction history.

## Features

- **Platform Registration**: Secure platform onboarding by contract owner
- **Credit Allocation**: Platforms can delegate credit to workers
- **Credit Usage**: Workers can spend allocated credit with purpose tracking
- **Repayment System**: Flexible credit repayment mechanism
- **Transaction History**: Complete audit trail of all credit activities
- **Worker Management**: Platform controls for activating/deactivating workers

## Smart Contract Architecture

### Data Structures

**Platforms Map**
```clarity
platforms: principal -> bool
```
Tracks registered platforms authorized to allocate credit.

**Worker Credits Map**
```clarity
worker-credits: principal -> {
  total-credit: uint,
  used-credit: uint,
  platform: principal,
  active: bool
}
```
Stores each worker's credit information and status.

**Credit History Map**
```clarity
credit-history: {worker: principal, id: uint} -> {
  amount: uint,
  purpose: string-ascii 50,
  timestamp: uint,
  tx-type: string-ascii 20
}
```
Records all credit transactions for transparency.

## Functions

### Public Functions

#### `register-platform`
```clarity
(register-platform (platform principal))
```
**Access**: Contract owner only  
**Purpose**: Registers a trusted platform that can allocate credit to workers.

**Example**:
```clarity
(contract-call? .gig-credit register-platform 'SP2XXXXXXXXXXXXXX)
```

---

#### `allocate-credit`
```clarity
(allocate-credit (worker principal) (amount uint))
```
**Access**: Registered platforms only  
**Purpose**: Allocates credit to a gig worker. Can be called multiple times to increase credit limit.

**Example**:
```clarity
(contract-call? .gig-credit allocate-credit 'SP3YYYYYYYYYYYYYY u1000000)
```

---

#### `use-credit`
```clarity
(use-credit (amount uint) (purpose (string-ascii 50)))
```
**Access**: Workers with allocated credit  
**Purpose**: Allows workers to use their available credit for purchases.

**Example**:
```clarity
(contract-call? .gig-credit use-credit u50000 "Camera equipment")
```

---

#### `repay-credit`
```clarity
(repay-credit (amount uint))
```
**Access**: Workers with used credit  
**Purpose**: Enables workers to repay their used credit.

**Example**:
```clarity
(contract-call? .gig-credit repay-credit u25000)
```

---

#### `deactivate-worker`
```clarity
(deactivate-worker (worker principal))
```
**Access**: Registered platforms only  
**Purpose**: Deactivates a worker's credit account (prevents further usage).

**Example**:
```clarity
(contract-call? .gig-credit deactivate-worker 'SP3YYYYYYYYYYYYYY)
```

---

### Read-Only Functions

#### `get-worker-credit`
```clarity
(get-worker-credit (worker principal))
```
Returns complete credit information for a worker.

**Example**:
```clarity
(contract-call? .gig-credit get-worker-credit 'SP3YYYYYYYYYYYYYY)
```

---

#### `get-available-credit`
```clarity
(get-available-credit (worker principal))
```
Returns the available credit balance (total credit - used credit).

**Example**:
```clarity
(contract-call? .gig-credit get-available-credit 'SP3YYYYYYYYYYYYYY)
```

---

#### `is-platform`
```clarity
(is-platform (address principal))
```
Checks if an address is a registered platform.

---

#### `get-total-credit-issued`
```clarity
(get-total-credit-issued)
```
Returns the total amount of credit issued across all workers.

---

#### `get-credit-history`
```clarity
(get-credit-history (worker principal) (id uint))
```
Retrieves a specific transaction from a worker's credit history.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner privileges |
| u101 | err-not-platform | Caller is not a registered platform |
| u102 | err-insufficient-credit | Worker has insufficient available credit |
| u103 | err-worker-not-found | Worker does not have a credit account |
| u104 | err-already-exists | Resource already exists |
| u105 | err-invalid-amount | Amount must be greater than zero |

## Usage Workflow

### 1. Platform Setup
```clarity
;; Contract owner registers a platform
(contract-call? .gig-credit register-platform 'SP2PLATFORM)
```

### 2. Credit Allocation
```clarity
;; Platform allocates credit to a worker
(contract-call? .gig-credit allocate-credit 'SP3WORKER u500000)
```

### 3. Worker Uses Credit
```clarity
;; Worker purchases equipment
(contract-call? .gig-credit use-credit u100000 "Laptop for work")
```

### 4. Check Available Credit
```clarity
;; Check remaining credit
(contract-call? .gig-credit get-available-credit 'SP3WORKER)
;; Returns: (ok u400000)
```

### 5. Credit Repayment
```clarity
;; Worker repays credit
(contract-call? .gig-credit repay-credit u50000)
```

## Deployment

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment

### Steps

1. **Clone and Setup**
```bash
git clone <repository-url>
cd gig-credit
clarinet check
```

2. **Test the Contract**
```bash
clarinet test
```

3. **Deploy to Testnet**
```bash
clarinet deploy --testnet
```

4. **Deploy to Mainnet**
```bash
clarinet deploy --mainnet
```

## Security Considerations

- **Access Control**: Only the contract owner can register platforms
- **Platform Verification**: All credit allocations require registered platform status
- **Credit Limits**: Workers cannot spend more than their available credit
- **Audit Trail**: All transactions are permanently recorded on-chain
- **Deactivation**: Platforms can deactivate workers to prevent further credit usage

## Use Cases

1. **Equipment Purchases**: Delivery drivers buying insulated bags, mechanics purchasing tools
2. **Emergency Funds**: Quick access to funds for medical emergencies or urgent repairs
3. **Vehicle Maintenance**: Rideshare drivers maintaining their vehicles
4. **Professional Development**: Workers investing in skills training or certifications
5. **Business Expansion**: Freelancers purchasing software or equipment to take on bigger projects

## Future Enhancements

- Interest rate mechanisms
- Credit scoring based on repayment history
- Multi-platform support for single workers
- Automated credit limit adjustments
- Integration with STX token payments for repayments

## Testing

Run the test suite:
```bash
npm install
npm test
```

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## License

MIT License

## Support

For questions or issues, please open a GitHub issue or contact the development team.
