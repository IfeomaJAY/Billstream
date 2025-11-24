# Billstream

**Automated invoice settlement protocol on Stacks blockchain**

Billstream is a decentralized invoicing platform that enables seamless creation, tracking, and settlement of invoices using Bitcoin-backed smart contracts. Automate your billing workflow with transparent, trustless payments secured by the Stacks blockchain.

## 🚀 Features

- **Issue Invoices**: Create professional invoices with amounts, details, and due dates
- **Bitcoin Security**: Built on Stacks Layer 2 with Bitcoin's security model
- **Instant Completion**: Fast payment processing with smart contract automation
- **Client Assignment**: Optional client specification for targeted invoicing
- **Invoice Tracking**: Monitor active, completed, and voided invoices in real-time
- **Due Date Management**: Automatic enforcement with revision capabilities
- **Void Support**: Issuers can void outstanding invoices as needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain operations

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/IfeomaJAY/billstream.git
cd billstream

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run test suite
clarinet test

# Validate contract syntax
clarinet check

# Launch interactive console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `issue-invoice`
Issue a new invoice with specified parameters.

```clarity
(contract-call? .billstream issue-invoice 
  u6000000  ;; total in microSTX (6 STX = 6,000,000 microSTX)
  "Web development - Phase 2"  ;; details
  u2000  ;; due (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional client
```

#### `complete-invoice`
Complete an active invoice by transferring STX to the issuer.

```clarity
(contract-call? .billstream complete-invoice u1)  ;; invoice-id
```

#### `void-invoice`
Void an active invoice (issuer only).

```clarity
(contract-call? .billstream void-invoice u1)  ;; invoice-id
```

#### `revise-due-date`
Revise the due date of an active invoice (issuer only).

```clarity
(contract-call? .billstream revise-due-date u1 u2500)  ;; invoice-id, new-due
```

### Read-Only Functions

#### `fetch-invoice`
Retrieve complete invoice information by ID.

```clarity
(contract-call? .billstream fetch-invoice u1)
```

#### `check-completed`
Check completion status of an invoice.

```clarity
(contract-call? .billstream check-completed u1)
```

#### `check-overdue`
Verify if an invoice has passed its due date.

```clarity
(contract-call? .billstream check-overdue u1)
```

## 🏗️ Architecture

Billstream is structured around three layers:

1. **Smart Contract Core** (`billstream.clar`) - On-chain invoicing logic and state management
2. **Web Dashboard** (Coming Soon) - User interface for invoice management
3. **Backend Platform** (Coming Soon) - Notification engine and analytics system

### Data Model

Each invoice contains:
- Issuer address (principal)
- Optional client address (principal)
- Total amount in microSTX (uint)
- Invoice details (string)
- Status (active/completed/voided)
- Issue timestamp
- Due date
- Completion details (timestamp, payer)

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet deployment configuration
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment configuration
clarinet deployments generate --mainnet

# Deploy to mainnet (ensure sufficient STX balance)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Freelance Work**: Issue professional invoices to clients with clear payment terms
- **Consulting Services**: Manage project-based billing with automated tracking
- **Agency Billing**: Track multiple client invoices across different projects
- **SaaS Revenue**: Automate subscription and usage-based invoicing
- **E-commerce**: Generate invoices for B2B transactions
- **International Business**: Accept cross-border payments without banking delays
- **Professional Services**: Law firms, accountants, and consultants can streamline billing
- **Contract Work**: Milestone-based invoicing for large projects

## 🔐 Security

- Smart contract automation eliminates payment intermediaries
- Atomic STX transfers ensure secure fund movement
- Authorization controls restrict invoice modifications
- Due date enforcement prevents late payment acceptance
- Immutable blockchain audit trail for all transactions
- Non-custodial design—direct peer-to-peer transfers

## 🗺️ Roadmap

- [x] Core smart contract functionality
- [ ] Modern web dashboard for invoice management
- [ ] Email notifications for invoice events
- [ ] Customizable invoice templates and branding
- [ ] Multi-currency display and conversion
- [ ] sBTC integration for native Bitcoin payments
- [ ] Mobile applications (iOS and Android)
- [ ] API for accounting software integrations
- [ ] Recurring invoice automation
- [ ] Advanced analytics and financial reporting
- [ ] Bulk invoice generation
- [ ] Partial payment support
- [ ] Multi-party invoice splitting
- [ ] Late fee calculation and automation
