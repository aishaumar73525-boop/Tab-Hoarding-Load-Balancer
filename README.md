# Tab-Hoarding-Load-Balancer

Distributes 147 tabs across three browsers and two monitors

## Overview

The Tab-Hoarding-Load-Balancer is a Clarity smart contract system designed to manage browser tab distribution efficiently. This decentralized solution helps users organize their overwhelming number of open tabs across multiple browsers and monitors, while implementing intelligent policies for tab management.

## Contracts

### guilt-aware-pin-policy

This contract implements a sophisticated tab pinning mechanism that tracks tabs you feel guilty about closing but realistically will never read. It provides:

- **Guilt Score Tracking**: Assigns and manages guilt scores for tabs based on how long they've been open
- **Pin Management**: Automatically pins tabs that exceed guilt thresholds
- **Tab Metadata Storage**: Maintains comprehensive records of tab URLs, titles, and timestamps
- **User Preferences**: Customizable guilt thresholds and pinning policies

### memory-leak-emulator

This contract authentically recreates the chrome.exe experience by simulating memory consumption patterns. Features include:

- **Memory Tracking**: Monitors simulated memory usage per tab
- **Resource Allocation**: Distributes memory load across virtual browser instances
- **Performance Metrics**: Tracks and reports on memory consumption patterns
- **Browser Instance Management**: Handles multiple browser profiles and their memory footprints

## Architecture

The system is built on the Stacks blockchain using Clarity smart contracts. Each contract operates independently without cross-contract calls, ensuring simplicity and gas efficiency.

### Data Structures

Both contracts utilize maps and data variables to maintain state:
- Tab registries with unique identifiers
- User-specific configuration settings
- Historical tracking data
- Performance metrics

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v16 or higher)
- Git

### Setup

```bash
git clone https://github.com/aishaumar73525-boop/Tab-Hoarding-Load-Balancer.git
cd Tab-Hoarding-Load-Balancer
npm install
```

## Usage

### Running Tests

```bash
clarinet test
```

### Checking Contracts

```bash
clarinet check
```

### Deploying

```bash
clarinet deploy
```

## Development

This project follows a standard Clarity development workflow:

1. Write contract logic in `.clar` files
2. Test thoroughly using Clarinet's testing framework
3. Deploy to testnet for integration testing
4. Deploy to mainnet when ready

## Contract Functions

### guilt-aware-pin-policy

- `register-tab`: Register a new tab with guilt tracking
- `update-guilt-score`: Modify guilt score for a tab
- `pin-tab`: Manually pin a tab
- `unpin-tab`: Remove tab from pinned status
- `get-tab-info`: Retrieve tab metadata
- `set-guilt-threshold`: Configure user's guilt threshold

### memory-leak-emulator

- `allocate-memory`: Simulate memory allocation for a tab
- `deallocate-memory`: Free memory when tab closes
- `get-memory-usage`: Query current memory consumption
- `create-browser-instance`: Initialize new browser profile
- `get-instance-metrics`: Retrieve performance data
- `simulate-leak`: Gradually increase memory usage over time

## Technical Details

### Clarity Version

Built with Clarity 2.0, optimized for Stacks 2.0 blockchain.

### Security Considerations

- All functions include proper authorization checks
- Input validation prevents invalid state transitions
- Integer overflow protection via Clarity's safe math operations
- No external dependencies or trait implementations

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

MIT License

## Support

For issues, questions, or suggestions, please open an issue on GitHub.

## Roadmap

- [ ] Multi-monitor distribution algorithm
- [ ] Browser compatibility matrix
- [ ] Tab grouping strategies
- [ ] Performance optimization tools
- [ ] Analytics dashboard
- [ ] Export/import configurations

## Acknowledgments

Special thanks to the Stacks community and Clarinet developers for providing excellent tooling and documentation.
