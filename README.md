# Career Path Decision Tree Maze

Maps your options into an elegant labyrinth with no exits.

## Overview

The Career Path Decision Tree Maze is a blockchain-based system built on the Stacks blockchain using Clarity smart contracts. This project transforms the overwhelming complexity of career decisions into a structured, immutable decision-making framework where every choice leads to more questions, perfectly capturing the essence of modern career planning.

## Architecture

This project consists of two core smart contracts that work independently to provide comprehensive career guidance infrastructure:

### 1. Mentor Advice Normalizer (`mentor-advice-normalizer.clar`)

Aggregates conflicting wisdom into actionable confusion.

**Key Features:**
- Stores mentor advice with confidence scores
- Normalizes contradictory career guidance
- Tracks advice quality and relevance metrics
- Provides consensus mechanisms for conflicting opinions
- Maintains historical advice records for pattern analysis

**Use Cases:**
- Recording career advice from multiple mentors
- Comparing different perspectives on career choices
- Building a repository of professional wisdom
- Quantifying the certainty of career recommendations

### 2. Title Inflation Adjuster (`title-inflation-adjuster.clar`)

Converts Senior++ to feelings of junior curiosity.

**Key Features:**
- Maps inflated job titles to realistic experience levels
- Tracks title inflation trends across industries
- Provides normalization scores for position names
- Maintains a registry of equivalent titles
- Calculates actual seniority based on multiple factors

**Use Cases:**
- Understanding what job titles actually mean
- Comparing positions across different companies
- Setting realistic career expectations
- Navigating the landscape of title inflation

## Technical Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Testing Framework:** Vitest
- **Configuration:** TOML

## Smart Contract Features

Both contracts are designed with the following principles:

- **Immutability:** All decisions and advice are permanently recorded on-chain
- **Transparency:** Public verification of all career-related data
- **Decentralization:** No single authority controls the narrative
- **Simplicity:** Clean, logical implementations without cross-contract dependencies
- **Security:** Built-in Clarity safety features prevent common vulnerabilities

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Career-Path-Decision-Tree-Maze

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy to devnet
clarinet integrate
```

## Project Structure

```
Career-Path-Decision-Tree-Maze/
├── contracts/
│   ├── mentor-advice-normalizer.clar
│   └── title-inflation-adjuster.clar
├── tests/
│   ├── mentor-advice-normalizer.test.ts
│   └── title-inflation-adjuster.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contract Interactions

### Mentor Advice Normalizer

```clarity
;; Submit advice
(contract-call? .mentor-advice-normalizer submit-advice "Always negotiate" u85)

;; Query advice
(contract-call? .mentor-advice-normalizer get-advice u1)

;; Calculate consensus
(contract-call? .mentor-advice-normalizer calculate-consensus)
```

### Title Inflation Adjuster

```clarity
;; Register title
(contract-call? .title-inflation-adjuster register-title "Senior Principal Staff Architect" u3)

;; Get normalized level
(contract-call? .title-inflation-adjuster get-normalized-level "Senior Principal Staff Architect")

;; Compare titles
(contract-call? .title-inflation-adjuster compare-titles "Senior Engineer" "Engineer II")
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Acknowledgments

Built with confusion, maintained with uncertainty, deployed with hope.

---

*"The only way out of the labyrinth is to get lost deeper within it."*
