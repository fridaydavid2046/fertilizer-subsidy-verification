
A blockchain-based platform built on Clarity that enables governments to verify farmer subsidy claims with complete transparency and accountability. This system tokenizes fertilizer subsidies, tracks distribution, validates eligibility, and maintains an immutable audit trail of all subsidy operations.

## Overview

Agricultural subsidies are critical for supporting farmers, but traditional systems often suffer from fraud, double-claiming, and lack of transparency. This smart contract provides a decentralized solution where:

- Government administrators can create and manage subsidy programs
- Farmers register and submit claims with supporting documentation
- Verification officers review claims against eligibility criteria
- Approved subsidies are tokenized and tracked on-chain
- Complete transparency prevents fraud and ensures fair distribution

## Core Features

### Program Management
- Create fertilizer subsidy programs with specific budgets, eligibility criteria, and timeframes
- Set per-farmer claim limits and total program caps
- Pause/resume programs as needed
- Track remaining budget in real-time

### Farmer Registration
- Farmers register with verified farm details (land size, crop type, location)
- Each farmer receives a unique on-chain identity
- Registration status tracked and verified by administrators

### Claim Submission
- Farmers submit claims specifying fertilizer type, quantity, and purchase details
- Claims link to documentation hashes for audit purposes
- Automatic validation against program rules and farmer eligibility

### Verification Workflow
- Designated verifiers review pending claims
- Multi-stage approval process (pending → approved/rejected)
- Rejection reasons recorded on-chain
- Approved claims receive tokenized subsidy allocation

### Disbursement Tracking
- Approved subsidies marked as disbursed once payment processed
- Complete history of all transactions maintained
- Real-time statistics on claims, approvals, and fund utilization

### Audit Trail
- Immutable record of every action (registration, claim, approval, disbursement)
- Query capabilities for compliance and reporting
- Prevent duplicate claims and fraud

## Smart Contract Architecture

The system uses a single comprehensive contract with the following data structures:

- **Programs**: Subsidy program definitions with budgets and rules
- **Farmers**: Registered farmer profiles with farm details
- **Claims**: Individual subsidy claim records with full lifecycle tracking
- **Verifiers**: Authorized personnel who can approve/reject claims
- **Statistics**: Aggregate data for program monitoring

## Key Functions

### Administrative
- `create-program`: Launch new subsidy programs
- `add-verifier`: Authorize claim verification officers
- `pause-program` / `resume-program`: Control program status

### Farmer Operations
- `register-farmer`: Onboard with farm details
- `submit-claim`: Request subsidy for fertilizer purchase
- `get-farmer-claims`: View claim history

### Verification
- `approve-claim`: Validate and approve legitimate claims
- `reject-claim`: Deny fraudulent or ineligible claims
- `mark-disbursed`: Record successful payment

### Queries
- `get-program-stats`: View program utilization metrics
- `get-claim-details`: Access full claim information
- `check-eligibility`: Validate farmer qualification

## Security Features

- Role-based access control (admin, verifier, farmer)
- Budget enforcement prevents overspending
- Duplicate claim prevention
- Input validation on all parameters
- Immutable audit log

## Use Cases

1. **Government Agencies**: Deploy transparent subsidy programs, reduce fraud, streamline verification
2. **Agricultural Departments**: Monitor fertilizer distribution, track program effectiveness
3. **Farmers**: Submit claims easily, track approval status, receive timely payments
4. **Auditors**: Access complete transaction history for compliance reviews

## Benefits

- **Transparency**: All operations visible on blockchain
- **Efficiency**: Automated validation reduces processing time
- **Fraud Prevention**: Duplicate claims and ineligible requests blocked automatically
- **Accountability**: Every action attributed to specific actors
- **Cost Savings**: Reduced administrative overhead and fraud losses

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet new fertilizer-subsidy-verification
cd fertilizer-subsidy-verification
```

### Testing

```bash
clarinet check
clarinet test
```

### Deployment

Deploy to testnet or mainnet using Clarinet deployment plans.

## Technical Specifications

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Contract Size**: ~200+ lines
- **Data Storage**: On-chain maps and variables
- **No external dependencies**: Self-contained contract logic

## Future Enhancements

- Integration with agricultural databases
- Mobile app for farmer claim submission
- Automated payment processing
- Multi-region support
- Analytics dashboard

## License

MIT License

## Support

For questions or issues, please refer to the documentation in the `/docs` directory.
