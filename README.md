# GreenGrants

A decentralized grant platform for sustainability research projects with evaluation mechanisms and transparent funding distribution on the Stacks blockchain.

## Overview

GreenGrants is a smart contract protocol that facilitates the submission, evaluation, and funding of sustainability research projects. The platform provides a transparent and decentralized mechanism for researchers to request funding, evaluators to assess project merit, and funders to support approved initiatives.

## Features

- **Project Submission**: Researchers can submit grant proposals with detailed project information
- **Multi-Criteria Evaluation**: Projects are evaluated across four key dimensions:
  - Sustainability Score (0-100)
  - Innovation Score (0-100)
  - Feasibility Score (0-100)
  - Impact Score (0-100)
- **Role-Based Access Control**: Separate permissions for contract owner, evaluators, and researchers
- **Transparent Funding**: On-chain tracking of all funding transactions and grant distributions
- **Project Status Management**: Clear workflow from submission through evaluation to funding
- **Researcher Portfolio Tracking**: Track all projects submitted by individual researchers
- **Configurable Approval Threshold**: Adjustable minimum score requirements for project approval

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: GreenGrants
- **Version**: 1.0.0

### Project Status Lifecycle

1. **Submitted** (status: 1) - Initial project submission
2. **Under Review** (status: 2) - Project is being evaluated
3. **Approved** (status: 3) - Project meets evaluation criteria
4. **Rejected** (status: 4) - Project does not meet evaluation criteria
5. **Funded** (status: 5) - Project has received funding

### Evaluation Criteria

Projects are evaluated on a 0-100 scale across four dimensions:
- **Sustainability Score**: Environmental impact and long-term sustainability
- **Innovation Score**: Novelty and innovative approach
- **Feasibility Score**: Practicality and likelihood of successful implementation
- **Impact Score**: Potential positive impact on sustainability research

The total score is calculated as the average of all four criteria. Projects must achieve a minimum total score of 70 (configurable) to be approved.

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GreenGrants
```

2. Navigate to the contract directory:
```bash
cd GreenGrants_contract
```

3. Install dependencies (if any):
```bash
npm install
```

4. Run Clarinet console:
```bash
clarinet console
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Submit a Research Project

```clarity
(contract-call? .GreenGrants submit-project
  "Carbon Capture Innovation Study"
  "Research project exploring novel carbon capture technologies using bio-engineered algae systems"
  u50000000  ;; 50 STX in microSTX
  "Carbon Capture"
)
```

### Add an Evaluator (Owner Only)

```clarity
(contract-call? .GreenGrants add-evaluator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Evaluate a Project (Evaluators Only)

```clarity
(contract-call? .GreenGrants evaluate-project
  u1  ;; project-id
  u85  ;; sustainability-score
  u78  ;; innovation-score
  u82  ;; feasibility-score
  u90  ;; impact-score
  "Excellent proposal with strong potential for environmental impact. Feasibility plan is well-structured."
)
```

### Fund an Approved Project

```clarity
(contract-call? .GreenGrants fund-project u1)
```

### Query Project Information

```clarity
;; Get project details
(contract-call? .GreenGrants get-project u1)

;; Get evaluation details
(contract-call? .GreenGrants get-evaluation u1)

;; Get funding information
(contract-call? .GreenGrants get-funding u1)

;; Check if address is an evaluator
(contract-call? .GreenGrants is-evaluator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get researcher's projects
(contract-call? .GreenGrants get-researcher-projects tx-sender)

;; Get total grants distributed
(contract-call? .GreenGrants get-total-grants-distributed)
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-project`
Returns project details for a given project ID.
- **Parameters**: `project-id` (uint)
- **Returns**: Project object or none

#### `get-evaluation`
Returns evaluation details for a given project ID.
- **Parameters**: `project-id` (uint)
- **Returns**: Evaluation object or none

#### `get-funding`
Returns funding details for a given project ID.
- **Parameters**: `project-id` (uint)
- **Returns**: Funding object or none

#### `is-evaluator`
Checks if an address is an authorized evaluator.
- **Parameters**: `address` (principal)
- **Returns**: Boolean

#### `get-total-grants-distributed`
Returns the total amount of grants distributed.
- **Returns**: uint (amount in microSTX)

#### `get-project-nonce`
Returns the current project counter/nonce.
- **Returns**: uint

#### `get-min-evaluation-score`
Returns the minimum evaluation score required for approval.
- **Returns**: uint (default: 70)

#### `get-researcher-projects`
Returns list of project IDs submitted by a researcher.
- **Parameters**: `researcher` (principal)
- **Returns**: List of project IDs

### Public Functions

#### `submit-project`
Submit a new research project for grant consideration.
- **Parameters**:
  - `title` (string-ascii 100): Project title
  - `description` (string-ascii 500): Detailed project description
  - `requested-amount` (uint): Funding amount in microSTX
  - `category` (string-ascii 50): Project category
- **Returns**: Project ID (uint)
- **Access**: Anyone

#### `add-evaluator`
Add a new evaluator to the platform.
- **Parameters**: `evaluator` (principal)
- **Returns**: Boolean
- **Access**: Contract owner only

#### `remove-evaluator`
Remove an evaluator from the platform.
- **Parameters**: `evaluator` (principal)
- **Returns**: Boolean
- **Access**: Contract owner only

#### `evaluate-project`
Evaluate a submitted project across four criteria.
- **Parameters**:
  - `project-id` (uint): ID of project to evaluate
  - `sustainability-score` (uint): Score 0-100
  - `innovation-score` (uint): Score 0-100
  - `feasibility-score` (uint): Score 0-100
  - `impact-score` (uint): Score 0-100
  - `feedback` (string-ascii 300): Evaluation feedback
- **Returns**: Total score (uint)
- **Access**: Authorized evaluators only
- **Note**: Each project can only be evaluated once

#### `fund-project`
Fund an approved project by transferring STX to the researcher.
- **Parameters**: `project-id` (uint)
- **Returns**: Boolean
- **Access**: Anyone (funder pays from their wallet)
- **Requirements**: Project must be approved and not already funded

#### `update-min-evaluation-score`
Update the minimum evaluation score required for approval.
- **Parameters**: `new-score` (uint): New minimum score (0-100)
- **Returns**: Boolean
- **Access**: Contract owner only

#### `set-project-under-review`
Update project status to "under review".
- **Parameters**: `project-id` (uint)
- **Returns**: Boolean
- **Access**: Authorized evaluators only

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract (automatically deployed in console)

3. Test contract functions in the REPL

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment on [Stacks Explorer Testnet](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

## Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Project or resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized access
- `u104`: Invalid amount provided
- `u105`: Insufficient funds
- `u106`: Project already evaluated
- `u107`: Project not approved for funding
- `u108`: Project already funded
- `u109`: Invalid score (must be 0-100)

## Security Notes

### Access Control
- Contract owner has exclusive rights to add/remove evaluators and update system parameters
- Only authorized evaluators can evaluate projects and change project status
- Any address can submit projects and fund approved projects

### Best Practices
- Each project can only be evaluated once to prevent manipulation
- Projects must be approved before funding can occur
- Funds are transferred directly from funder to researcher using `stx-transfer?`
- All state changes are recorded on-chain for transparency

### Audit Considerations
- The contract does not hold funds; it facilitates direct transfers
- No emergency withdrawal mechanism (by design for transparency)
- Evaluator authorization is centralized through contract owner
- Consider implementing multi-evaluator consensus for production use
- Review and test all edge cases before mainnet deployment

### Known Limitations
- Single evaluator model (one evaluation per project)
- Projects cannot be re-evaluated after rejection
- Researchers can submit up to 50 projects (list limit)
- String fields have fixed maximum lengths
- No dispute resolution mechanism

## Data Structures

### Project Object
```clarity
{
  title: (string-ascii 100),
  description: (string-ascii 500),
  researcher: principal,
  requested-amount: uint,
  status: uint,
  submission-block: uint,
  category: (string-ascii 50)
}
```

### Evaluation Object
```clarity
{
  evaluator: principal,
  sustainability-score: uint,
  innovation-score: uint,
  feasibility-score: uint,
  impact-score: uint,
  total-score: uint,
  feedback: (string-ascii 300),
  evaluation-block: uint
}
```

### Funding Object
```clarity
{
  amount-funded: uint,
  funding-block: uint,
  funder: principal
}
```

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## License

Review the license file in the repository for terms of use.

## Support

For issues, questions, or contributions, please open an issue in the repository.
