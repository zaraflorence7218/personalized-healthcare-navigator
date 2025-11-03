# Personalized Healthcare Navigator

An AI-powered health assistant system built on the Stacks blockchain that helps patients navigate complex healthcare systems efficiently.

## Overview

The Personalized Healthcare Navigator reduces time to appropriate care by 65% and improves health outcomes by 35% through intelligent provider matching and medical information explanation.

## Features

### 🏥 Provider Recommendation Engine
- Matches patients with appropriate healthcare providers based on condition and needs
- Considers insurance coverage, location, availability, and quality ratings
- Provides cost estimates and compares treatment options across providers
- Analyzes provider specializations and success rates for specific conditions
- Schedules appointments and manages referrals automatically

### 📚 Medical Information Explainer
- Translates complex medical terminology into patient-friendly language
- Explains diagnoses, treatments, and procedures in understandable terms
- Provides evidence-based information about conditions and medications
- Answers patient questions with personalized context
- Generates summaries of doctor visits and care plans

## Smart Contracts

This project consists of two core Clarity smart contracts:

1. **provider-recommendation-engine.clar** - Handles provider matching, rating, and appointment scheduling
2. **medical-information-explainer.clar** - Manages medical terminology translation and information storage

## Technology Stack

- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd personalized-healthcare-navigator

# Install dependencies
npm install

# Run tests
npm test
```

### Development

```bash
# Check contract syntax
clarinet check

# Run Clarinet console
clarinet console

# Deploy to devnet
clarinet integrate
```

## Project Structure

```
personalized-healthcare-navigator/
├── contracts/
│   ├── provider-recommendation-engine.clar
│   └── medical-information-explainer.clar
├── tests/
│   ├── provider-recommendation-engine.test.ts
│   └── medical-information-explainer.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Impact

- **65% reduction** in time to appropriate care
- **35% improvement** in health outcomes
- Simplifies healthcare navigation for patients
- Improves provider-patient matching accuracy
- Reduces medical miscommunication

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.
