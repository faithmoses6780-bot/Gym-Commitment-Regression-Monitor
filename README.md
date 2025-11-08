# Gym Commitment Regression Monitor

## Overview

The Gym Commitment Regression Monitor is a blockchain-based accountability system built on the Stacks blockchain using Clarity smart contracts. This project tracks the inevitable decline from enthusiastic gym membership to sporadic attendance, providing transparent metrics on fitness commitment decay.

## Description

Maps the journey from 'six days a week' to 'walked past the gym once' through two specialized smart contracts that monitor athletic wear usage patterns and calculate the true cost of gym memberships when accounting for actual attendance.

## Smart Contracts

### 1. Athleisure to Activity Ratio Guard

**Purpose:** Ensures leggings are used for more than lounging and existential dread

This contract tracks the ratio between athleisure wear purchases and actual athletic activities. It maintains records of:
- Athletic wear purchases (leggings, sports bras, tank tops, etc.)
- Actual workout sessions logged
- Activity-to-purchase ratios
- Commitment score based on usage patterns

**Key Features:**
- Track athleisure purchases with timestamps
- Log actual workout activities
- Calculate usage efficiency ratios
- Issue accountability alerts when ratio falls below thresholds
- Maintain user commitment histories

### 2. Membership ROI Illusion Bursting Service

**Purpose:** Calculates real cost per workout including motivational speeches to self

This contract provides brutal honesty about gym membership value by tracking:
- Monthly membership costs
- Actual gym visits and workout sessions
- Cost per workout calculations
- Hidden costs (parking, protein shakes, motivational podcasts)
- ROI analysis and reality checks

**Key Features:**
- Record membership payments and fees
- Track individual gym visits with check-in timestamps
- Calculate true cost per workout
- Monitor membership utilization percentages
- Generate detailed ROI reports
- Track supplementary costs (equipment, supplements, etc.)

## Technical Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Testing Framework:** Vitest
- **Package Manager:** npm

## Project Structure

```
Gym-Commitment-Regression-Monitor/
├── contracts/
│   ├── athleisure-to-activity-ratio-guard.clar
│   └── membership-ROI-illusion-bursting-service.clar
├── tests/
│   ├── athleisure-to-activity-ratio-guard.test.ts
│   └── membership-ROI-illusion-bursting-service.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── tsconfig.json
├── vitest.config.js
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/installation) installed
- Node.js (v16 or higher)
- npm or yarn

### Installation

1. Clone the repository:
```bash
git clone https://github.com/faithmoses6780-bot/Gym-Commitment-Regression-Monitor.git
cd Gym-Commitment-Regression-Monitor
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
npm test
```

Start local development console:
```bash
clarinet console
```

## Usage Examples

### Athleisure Activity Ratio Guard

Track your athleisure purchases vs actual workouts:

```clarity
;; Register new athleisure purchase
(contract-call? .athleisure-to-activity-ratio-guard log-purchase "Leggings" u5000)

;; Log actual workout
(contract-call? .athleisure-to-activity-ratio-guard log-activity "Gym Workout" u60)

;; Check your ratio
(contract-call? .athleisure-to-activity-ratio-guard get-activity-ratio)
```

### Membership ROI Service

Track gym membership value:

```clarity
;; Record monthly membership payment
(contract-call? .membership-ROI-illusion-bursting-service pay-membership u50000)

;; Check in for workout
(contract-call? .membership-ROI-illusion-bursting-service check-in)

;; Calculate cost per workout
(contract-call? .membership-ROI-illusion-bursting-service calculate-cost-per-workout)
```

## Contract Features

### Data Privacy
- User data is stored on-chain with principal-based access control
- Only users can access their own fitness and financial data
- Aggregate statistics available for transparency

### Accountability Mechanisms
- Automated ratio calculations
- Threshold-based alerts
- Historical tracking for progress monitoring
- Reality-check notifications

## Testing

Run the complete test suite:
```bash
npm test
```

Run specific contract tests:
```bash
npm test athleisure-to-activity-ratio-guard
npm test membership-ROI-illusion-bursting-service
```

## Deployment

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy contracts:
```bash
clarinet deployment generate --testnet
clarinet deployment apply --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`
2. Generate deployment plan:
```bash
clarinet deployment generate --mainnet
```
3. Apply deployment (after thorough testing):
```bash
clarinet deployment apply --mainnet
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Security Considerations

- All monetary calculations use unsigned integers to prevent overflow
- Access control enforces user data privacy
- Contract functions include proper error handling
- Input validation on all public functions

## Future Enhancements

- Social accountability features (share progress with friends)
- Gamification with achievement badges
- Integration with fitness trackers
- Predictive analytics for commitment decay
- Multi-gym membership tracking
- Group challenges and leaderboards

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Built with Clarinet by Hiro
- Powered by Stacks blockchain
- Inspired by the universal struggle of gym commitment

## Contact

- GitHub: [@faithmoses6780-bot](https://github.com/faithmoses6780-bot)
- Project Link: [https://github.com/faithmoses6780-bot/Gym-Commitment-Regression-Monitor](https://github.com/faithmoses6780-bot/Gym-Commitment-Regression-Monitor)

---

*Remember: The real workout is the accountability we tracked along the way.* 💪
