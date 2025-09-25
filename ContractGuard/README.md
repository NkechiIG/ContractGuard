# ContractGuard 🛡️

A decentralized smart contract security auditing platform built on the Stacks blockchain using Clarity smart contracts.

## Overview

ContractGuard enables security auditors to register, conduct audits of Clarity smart contracts, and have their work peer-reviewed by authorized experts. The platform maintains a comprehensive database of security audits, vulnerability assessments, and auditor credentials.

## Features

### 🔍 Security Auditing
- Submit comprehensive security audits for any Clarity smart contract
- Track vulnerability scores and identified security issues
- Store audit reports with cryptographic hash verification
- Maintain audit history and timeline for each contract

### 👥 Auditor Management
- Decentralized auditor registration system
- Skill-based ranking and reputation tracking
- Peer review system for quality assurance
- Active/inactive status management

### 🏆 Peer Review System
- Expert peer reviewers validate audit quality
- Skill level progression based on successful reviews
- Self-review prevention mechanisms
- Transparency and accountability features

### 📊 Analytics & Tracking
- Contract-specific audit summaries
- Historical security score tracking
- Auditor performance metrics
- Platform-wide audit statistics

## Smart Contract Structure

### Data Storage
- **security-audits**: Complete audit records with timestamps and scores
- **registered-auditors**: Auditor profiles with skill levels and statistics  
- **contract-audit-tracker**: Per-contract audit history and best scores
- **peer-reviewers**: Authorized expert reviewer addresses

### Key Functions

#### Public Functions
- `register-security-auditor()` - Register as a new auditor
- `submit-security-audit()` - Submit audit for a contract
- `peer-review-audit()` - Peer review an existing audit
- `authorize-peer-reviewer()` - Admin function to add reviewers
- `update-audit-fee()` - Admin function to modify fees

#### Read-Only Functions
- `get-audit-details()` - Retrieve specific audit information
- `get-auditor-profile()` - View auditor statistics and reputation
- `get-contract-audit-summary()` - Contract's complete audit history
- `get-latest-contract-audit()` - Most recent audit for a contract
- `get-total-audit-count()` - Platform audit statistics
- `get-current-audit-fee()` - Current fee for submitting audits

## Economic Model

- **Audit Fee**: 1.5 STX per audit submission (configurable by admin)
- **Revenue Distribution**: Fees go to platform maintenance and development
- **Incentive Structure**: Skill level increases through successful peer reviews

## Getting Started

### Prerequisites
- Stacks wallet with STX for transaction fees and audit submissions
- Understanding of Clarity smart contract security principles

### For Auditors
1. Call `register-security-auditor()` to join the platform
2. Conduct security analysis of target contracts
3. Submit audits using `submit-security-audit()` with:
   - Target contract principal
   - Vulnerability score (0-100, lower is better)
   - Number of vulnerabilities found
   - IPFS hash of detailed audit report

### For Peer Reviewers
1. Must be authorized by platform admin
2. Review submitted audits for quality and accuracy
3. Cannot review own audits (enforced by contract)

### For Contract Developers
1. Use read-only functions to check audit status of any contract
2. View historical security assessments
3. Track improvement over time through multiple audits

## Security Features

- **Access Controls**: Admin-only functions for critical operations
- **Self-Review Prevention**: Auditors cannot peer-review their own work
- **Economic Deterrents**: Audit fees prevent spam submissions
- **Transparency**: All audit data publicly accessible on-chain
- **Immutability**: Audit records cannot be modified after submission

## Contributing

We welcome contributions to improve ContractGuard! 