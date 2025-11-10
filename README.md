# Commercial Fishing Vessel Buyback Program

## Overview

The Commercial Fishing Vessel Buyback Program is a blockchain-based fishery management platform designed to administer vessel retirement programs aimed at reducing fleet capacity and promoting sustainable fishing practices. This decentralized system provides transparency, efficiency, and accountability in managing buyback applications, vessel appraisals, retirement coordination, and payment distribution.

## Purpose

This smart contract system addresses critical needs in fishery management:

- **Fleet Capacity Management**: Structured approach to reducing fishing fleet size
- **Transparent Application Processing**: Immutable tracking of buyback applications
- **Fair Vessel Appraisal**: Documented valuation methodology
- **Retirement Coordination**: Streamlined vessel decommissioning process
- **Payment Distribution**: Secure and transparent compensation management
- **Sustainability Tracking**: Monitoring capacity reduction goals

## Key Features

### Application Management
- Submit buyback applications with vessel details
- Track application status through entire lifecycle
- Document vessel specifications and fishing history
- Maintain applicant information and eligibility criteria

### Vessel Appraisal
- Record professional vessel valuations
- Document appraisal methodology
- Track market value assessments
- Maintain historical pricing data

### Retirement Coordination
- Manage vessel decommissioning process
- Track retirement milestones
- Document vessel disposal or conversion
- Coordinate with regulatory agencies

### Payment Processing
- Calculate and distribute buyback payments
- Track payment schedules and disbursements
- Maintain payment audit trails
- Handle multi-stage payment releases

### Capacity Tracking
- Monitor fleet capacity reduction progress
- Track total tonnage retired
- Calculate sustainability metrics
- Generate compliance reports

## Technical Architecture

### Smart Contract: vessel-buyback-coordinator

The core contract implements:
- Application submission and status management
- Vessel appraisal recording and validation
- Retirement process coordination
- Payment calculation and distribution
- Capacity reduction tracking
- Access control for program administrators

## Use Cases

1. **Vessel Owners**: Submit applications and track buyback status
2. **Program Administrators**: Review applications and manage approvals
3. **Appraisers**: Record vessel valuations and assessments
4. **Regulatory Agencies**: Monitor program compliance and capacity reduction
5. **Financial Officers**: Process payments and maintain audit trails

## Benefits

- **Transparency**: All stakeholders can view program status and outcomes
- **Accountability**: Immutable records ensure fair treatment of applicants
- **Efficiency**: Streamlined process reduces administrative overhead
- **Sustainability**: Promotes fishery conservation through capacity reduction
- **Economic Impact**: Provides fair compensation to retiring vessel owners
- **Data Integrity**: Blockchain ensures records cannot be altered

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm/yarn
- Git for version control

### Installation

```bash
# Clone the repository
git clone https://github.com/markwilliams6249/Commercial-fishing-vessel-buyback-program.git

# Navigate to project directory
cd Commercial-fishing-vessel-buyback-program

# Install dependencies
npm install
```

### Running Tests

```bash
# Check contract syntax
clarinet check

# Run test suite
clarinet test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Functions

### Public Functions

- `submit-application`: Submit vessel buyback application
- `approve-application`: Approve eligible applications
- `record-appraisal`: Document vessel valuation
- `initiate-retirement`: Begin vessel decommissioning
- `complete-retirement`: Confirm vessel retirement
- `process-payment`: Distribute buyback compensation

### Read-Only Functions

- `get-application-details`: Retrieve application information
- `get-appraisal-value`: View vessel valuation
- `get-retirement-status`: Check retirement progress
- `get-payment-status`: View payment information
- `get-capacity-reduction`: Calculate total capacity retired
- `check-eligibility`: Verify application eligibility

## Program Workflow

1. **Application Submission** - Vessel owner submits buyback application
2. **Eligibility Review** - Program verifies eligibility criteria
3. **Appraisal** - Professional valuation of vessel
4. **Approval** - Application approved with payment amount
5. **Retirement** - Vessel decommissioned or converted
6. **Payment** - Compensation distributed to owner
7. **Verification** - Retirement confirmed and capacity updated

## Data Privacy

The system maintains appropriate data protection:
- Vessel owner financial information protected
- Only authorized administrators can approve applications
- Public interfaces provide transparency while protecting sensitive data
- Audit trails maintain accountability

## Compliance

This platform supports compliance with:
- Magnuson-Stevens Fishery Conservation and Management Act
- Regional fishery management council regulations
- NOAA fisheries guidelines
- State-specific fishing regulations

## Sustainability Impact

The buyback program contributes to:
- Reduced fishing pressure on overfished stocks
- Fleet capacity aligned with sustainable catch limits
- Economic transition support for fishing communities
- Long-term fishery health and recovery

## Roadmap

- [ ] Integration with vessel registration databases
- [ ] Automated eligibility verification
- [ ] Real-time capacity tracking dashboard
- [ ] Integration with fishery stock assessments
- [ ] Multi-program support for different fisheries

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on GitHub or contact the program administrators.

## Acknowledgments

This platform supports the critical work of fishery management in promoting sustainable fishing practices while providing economic support to fishing communities during the transition to reduced fleet capacity.
