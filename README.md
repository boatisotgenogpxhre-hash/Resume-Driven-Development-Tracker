# Resume-Driven Development Tracker

> *Choosing technologies based on job postings, not actual project needs. Blockchain todo app anyone?*

## Overview

The Resume-Driven Development Tracker is a blockchain-based system built on the Stacks blockchain using Clarity smart contracts. This project satirically tracks the phenomenon of selecting technologies based on their resume value rather than technical merit, measuring buzzword density and technology adoption regret cycles.

## Project Description

This smart contract suite provides a decentralized ledger for tracking:
- **Buzzword Density Per Commit**: Quantifying how many trendy technologies are crammed into projects that don't need them (e.g., "AI-powered serverless ML pipeline—for a contact form")
- **Technology Adoption Regret Timeline**: Recording the inevitable moment when developers realize that hot new framework was a mistake (typically around 3 weeks)

## Smart Contracts

### 1. buzzword-density-per-commit.clar
Tracks and scores commits based on their buzzword content. This contract:
- Records commits with associated buzzword counts
- Maintains a leaderboard of the most buzzword-dense projects
- Calculates density scores based on trendy technology mentions
- Provides analytics on buzzword usage patterns

### 2. technology-adoption-regret-timeline.clar
Chronicles the journey from excitement to regret in technology adoption. This contract:
- Records technology adoption decisions with timestamps
- Tracks the time elapsed until regret is expressed
- Maintains statistics on average regret timelines by technology category
- Provides a historical record of technology hype cycles

## Architecture

The system is built with two independent smart contracts that operate on the Stacks blockchain:
- **No cross-contract dependencies**: Each contract functions independently
- **Immutable records**: All entries are permanently recorded on-chain
- **Public transparency**: Anyone can query buzzword metrics and regret timelines
- **Decentralized tracking**: No central authority controls the data

## Features

### Buzzword Density Tracking
- Submit commits with buzzword analysis
- Query individual commit scores
- View project-wide buzzword statistics
- Leaderboard of most "innovative" projects

### Regret Timeline Analysis
- Log technology adoption decisions
- Record regret milestones
- Calculate average time-to-regret metrics
- Historical analysis of technology trends

## Technology Stack

- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet unit tests

## Getting Started

### Prerequisites
- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm (for testing framework)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Resume-Driven-Development-Tracker

# Check contracts
clarinet check

# Run tests
clarinet test
```

### Contract Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Usage Examples

### Recording a Buzzword-Dense Commit
```clarity
(contract-call? .buzzword-density-per-commit submit-commit 
  "feat: Added AI-powered blockchain ML microservices" 
  u42)
```

### Logging Technology Adoption
```clarity
(contract-call? .technology-adoption-regret-timeline record-adoption 
  "NextJS 15 Turbopack React Server Components" 
  u1730000000)
```

### Recording Regret
```clarity
(contract-call? .technology-adoption-regret-timeline record-regret 
  u1 
  u1731800000)
```

## Project Structure

```
Resume-Driven-Development-Tracker/
├── contracts/
│   ├── buzzword-density-per-commit.clar
│   └── technology-adoption-regret-timeline.clar
├── tests/
│   ├── buzzword-density-per-commit_test.ts
│   └── technology-adoption-regret-timeline_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

### Running Tests
```bash
npm test
```

### Checking Contract Syntax
```bash
clarinet check
```

### Interactive Console
```bash
clarinet console
```

## Contributing

This project satirically documents real industry patterns. Contributions welcome that:
- Add new buzzword tracking categories
- Enhance regret timeline analytics
- Improve scoring algorithms
- Add documentation and examples

## Satirical Disclaimer

This project is a humorous commentary on industry trends and should be taken with a grain of salt. We all make technology choices we later regret—this just makes it blockchain-official.

## License

MIT License - Because even satirical projects need proper licensing on your resume.

## Contact

For questions, improvements, or to report your own technology regrets, please open an issue.

---

*Built with Clarity, tested with regret, deployed with blockchain—because regular databases are so 2019.*
