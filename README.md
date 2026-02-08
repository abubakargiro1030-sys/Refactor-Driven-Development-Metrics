# Refactor-Driven Development Metrics

A blockchain-based metrics tracking system that measures development patterns and environmental impact of modern software development practices.

## Overview

This project provides two smart contracts designed to track and analyze software development metrics on the Stacks blockchain:

1. **npm-install-carbon-footprint-calculator** - Tracks and calculates the environmental impact of npm package installations
2. **architecture-astronaut-altitude-monitor** - Monitors the relationship between architectural complexity and actual feature delivery

## Purpose

Counts how many times you've rewritten the same project in different frameworks while providing insights into development efficiency and environmental consciousness.

## Smart Contracts

### npm-install-carbon-footprint-calculator

Estimates the environmental impact of node_modules installations by tracking:
- Number of installations per developer
- Package counts and sizes
- Estimated carbon footprint based on computation and storage
- Historical tracking for trend analysis

**Key Features:**
- Record individual npm installations with metadata
- Calculate cumulative carbon footprint
- Query installation history by developer
- Generate environmental impact reports

### architecture-astronaut-altitude-monitor

Measures the correlation between abstraction layers and actual feature implementation by monitoring:
- Number of abstraction layers added
- Actual features implemented
- Ratio analysis (typically inversely correlated)
- Architectural complexity metrics

**Key Features:**
- Track architectural decisions and their impact
- Record feature implementations
- Calculate abstraction-to-feature ratios
- Historical comparison of architectural approaches

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Tool:** Clarinet
- **Testing Framework:** Clarinet Testing

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/abubakargiro1030-sys/Refactor-Driven-Development-Metrics.git

# Navigate to project directory
cd Refactor-Driven-Development-Metrics

# Check contracts syntax
clarinet check

# Run tests
clarinet test
```

## Usage

### Deploy Contracts

```bash
# Check contract validity
clarinet check

# Run in console for testing
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

### Interact with Contracts

#### Recording an npm Installation

```clarity
(contract-call? .npm-install-carbon-footprint-calculator 
  record-installation 
  u100 
  u50000 
  "My Project")
```

#### Tracking Architecture Metrics

```clarity
(contract-call? .architecture-astronaut-altitude-monitor 
  record-architecture-change 
  u5 
  u2 
  "Microservices refactor")
```

## Project Structure

```
Refactor-Driven-Development-Metrics/
├── contracts/
│   ├── npm-install-carbon-footprint-calculator.clar
│   └── architecture-astronaut-altitude-monitor.clar
├── tests/
│   ├── npm-install-carbon-footprint-calculator.test.ts
│   └── architecture-astronaut-altitude-monitor.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

### Adding New Features

1. Create a new branch from `development`
2. Implement changes in the appropriate contract
3. Add comprehensive tests
4. Run `clarinet check` to validate syntax
5. Submit a pull request

### Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/npm-install-carbon-footprint-calculator.test.ts
```

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Metrics Tracked

### Carbon Footprint Calculator
- Installation count per developer
- Total packages installed
- Estimated energy consumption (kWh)
- CO2 equivalent emissions
- Monthly/yearly trends

### Architecture Monitor
- Abstraction layer count
- Feature implementation count
- Abstraction-to-feature ratio
- Refactoring frequency
- Framework switching patterns

## Use Cases

- **Development Teams:** Track and optimize development patterns
- **Environmental Reporting:** Measure and report on digital carbon footprint
- **Architecture Audits:** Analyze the efficiency of architectural decisions
- **Academic Research:** Study software development patterns and their impacts

## License

This project is open source and available under the MIT License.

## Contact

- **GitHub:** [@abubakargiro1030-sys](https://github.com/abubakargiro1030-sys)
- **Project Repository:** [Refactor-Driven-Development-Metrics](https://github.com/abubakargiro1030-sys/Refactor-Driven-Development-Metrics)

## Acknowledgments

Built with Clarinet and deployed on the Stacks blockchain. Special thanks to the Stacks and Clarity communities for their excellent documentation and support.

---

*"Measure what matters, refactor with purpose, deploy with conscience."*
