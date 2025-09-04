# Decentralized Stablecoin (DSC) Protocol

A minimal, overcollateralized stablecoin system built on Ethereum, inspired by MakerDAO's DAI but without governance, fees, and backed exclusively by WETH and WBTC.

## Overview

The DSC Protocol maintains a 1:1 USD peg through algorithmic stability mechanisms and overcollateralization. The system ensures that the total value of collateral always exceeds the value of minted DSC tokens.

### Key Features

- **Exogenous Collateralization**: Backed by external crypto assets (WETH, WBTC)
- **Dollar Pegged**: Maintains 1 DSC = $1 USD target
- **Algorithmic Stability**: No governance required for stability mechanisms
- **Overcollateralized**: Minimum 200% collateralization ratio (50% liquidation threshold)
- **Liquidation System**: Automated liquidations with 10% bonus incentive

## Architecture

### Core Contracts

#### 1. DecentralizedStableCoin.sol

- **Type**: ERC20 token with controlled minting/burning
- **Purpose**: The actual DSC stablecoin token
- **Key Features**:
  - Only DSCEngine can mint/burn tokens
  - Standard ERC20 functionality with burn capability
  - Owner-controlled minting prevents unauthorized token creation

#### 2. DSCEngine.sol

- **Type**: Main protocol engine
- **Purpose**: Handles all protocol logic and user interactions
- **Key Functions**:
  - Collateral deposit/withdrawal
  - DSC minting/burning
  - Health factor calculations
  - Liquidation mechanisms
  - Price feed integration

#### 3. OracleLib.sol

- **Type**: Chainlink integration library
- **Purpose**: Provides stale price protection
- **Features**:
  - 3-hour staleness check
  - Automatic protocol freeze on stale data
  - Chainlink V3 Aggregator interface

## Protocol Mechanics

### Collateralization

**Supported Collateral:**

- WETH (Wrapped Ethereum)
- WBTC (Wrapped Bitcoin)

**Collateralization Requirements:**

- Minimum: 200% (50% liquidation threshold)
- Health Factor: Must remain above 1.0
- Formula: `Health Factor = (Collateral Value * 0.5) / DSC Minted`

### Health Factor System

```solidity
Health Factor = (Collateral USD Value × Liquidation Threshold) / Total DSC Minted
```

- **Healthy**: Health Factor ≥ 1.0
- **Liquidatable**: Health Factor < 1.0
- **Liquidation Threshold**: 50% (LIQUIDATION_THRESHOLD = 50)

### User Actions

#### Deposit Collateral & Mint DSC

```solidity
// Single transaction: deposit collateral and mint DSC
depositCollateralAndMintDsc(tokenAddress, collateralAmount, dscAmount)

// Separate transactions
depositCollateral(tokenAddress, amount)
mintDsc(amount)
```

#### Redeem Collateral & Burn DSC

```solidity
// Single transaction: burn DSC and redeem collateral
redeemCollateralForDsc(tokenAddress, collateralAmount, dscAmount)

// Separate transactions
burnDsc(amount)
redeemCollateral(tokenAddress, amount)
```

#### Liquidation

```solidity
liquidate(collateralToken, user, debtToCover)
```

- Available when user's health factor < 1.0
- Liquidator receives 10% bonus on collateral
- Helps maintain protocol solvency

## Project Structure

```
foundry-defi-stablecoin/
├── src/
│   ├── DSCEngine.sol              # Main protocol engine
│   ├── DecentralizedStableCoin.sol # ERC20 stablecoin token
│   └── libraries/
│       └── OracleLib.sol          # Chainlink oracle integration
├── script/
│   ├── DeployDSC.s.sol           # Main deployment script
│   └── HelperConfig.s.sol        # Network configuration helper
├── test/
│   ├── fuzz/
│   │   ├── Handler.t.sol         # Fuzzing handler
│   │   ├── Invariant.t.sol       # Invariant testing
│   │   └── OpenInvariant.t.sol   # Open invariant testing
│   ├── mocks/
│   │   └── MockV3Aggregator.sol  # Mock price feed for testing
│   └── unit/
│       └── DSCEngineTest.t.sol   # Unit tests
└── README.md
```

## Setup & Installation

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Git](https://git-scm.com/)

### Installation

```bash
git clone <repository-url>
cd foundry-defi-stablecoin
forge install
forge build
```

### Environment Setup

Create `.env` file:

```bash
PRIVATE_KEY=your_private_key_here
SEPOLIA_RPC_URL=your_sepolia_rpc_url
ETHERSCAN_API_KEY=your_etherscan_api_key
```

## Deployment

### Local Deployment (Anvil)

```bash
# Start local blockchain
anvil

# Deploy contracts
forge script script/DeployDSC.s.sol --rpc-url http://localhost:8545 --private-key <ANVIL_PRIVATE_KEY> --broadcast
```

### Sepolia Testnet

```bash
forge script script/DeployDSC.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast --verify
```

## Testing

### Run All Tests

```bash
forge test
```

### Specific Test Categories

```bash
# Unit tests
forge test --match-path "test/unit/*"

# Fuzz testing
forge test --match-path "test/fuzz/*"

# Invariant testing
forge test --match-contract "InvariantTest"
```

### Test Coverage

```bash
forge coverage
```

## Security Features

### Oracle Protection

- **Stale Price Protection**: 3-hour timeout on price feeds
- **Protocol Freeze**: System stops functioning with stale prices
- **Chainlink Integration**: Uses Chainlink's battle-tested price feeds

### Overcollateralization

- **Minimum 200% Ratio**: Ensures protocol solvency
- **Health Factor Monitoring**: Continuous solvency checking
- **Automatic Liquidations**: Maintains system health

### Reentrancy Protection

- **OpenZeppelin ReentrancyGuard**: Prevents reentrancy attacks
- **CEI Pattern**: Checks-Effects-Interactions pattern implementation

### Access Control

- **Controlled Minting**: Only DSCEngine can mint DSC tokens
- **Proper Ownership**: DSC token owned by DSCEngine contract

## Network Configuration

### Sepolia Testnet

- **WETH Price Feed**: `0x694AA1769357215DE4FAC081bf1f309aDC325306`
- **WBTC Price Feed**: `0x1b44F3514812d835EB1BDB0acB33d3fA3351Ee43`
- **WETH Token**: `0xdd13E55209Fd76AfE204dBda4007C227904f0a81`
- **WBTC Token**: `0x8f3Cf7ad23Cd3CaDbD9735AFf958023239c6A063`

### Local Development

- Mock price feeds and ERC20 tokens are automatically deployed
- ETH/USD: $2000
- BTC/USD: $1000

## Key Constants

```solidity
LIQUIDATION_THRESHOLD = 50        // 50% threshold
LIQUIDATION_PRECISION = 100       // Precision denominator
MIN_HEALTH_FACTOR = 1e18         // Minimum health factor (1.0)
LIQUIDATION_BONUS = 10           // 10% liquidation bonus
PRECISION = 1e18                 // 18 decimal precision
ADDITIONAL_FEED_PRECISION = 1e10 // Chainlink price feed adjustment
```

## Invariants

The protocol maintains these critical invariants:

1. **Overcollateralization**: Total collateral value ≥ Total DSC supply
2. **Health Factor**: All users maintain health factor ≥ 1.0 or face liquidation
3. **Price Freshness**: All price feeds must be updated within 3 hours
4. **Token Supply**: DSC can only be minted through proper collateralization

## Risks & Limitations

### Known Risks

- **Oracle Dependency**: Complete reliance on Chainlink price feeds
- **Collateral Volatility**: Crypto collateral subject to high volatility
- **Liquidation Cascade**: Rapid price drops could trigger mass liquidations
- **Smart Contract Risk**: Bugs or vulnerabilities in contract code

### Intentional Limitations

- **No Governance**: System parameters are immutable by design
- **Limited Collateral**: Only WETH and WBTC supported
- **Oracle Failure Freeze**: System becomes unusable if oracles fail

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

**Muhammad Tehami** - Protocol Development & Implementation

## Acknowledgments

- Inspired by MakerDAO's DAI stablecoin
- Built using OpenZeppelin contracts
- Chainlink oracle integration
- Foundry development framework

---

**⚠️ DISCLAIMER**: This is experimental software. Use at your own risk. Not audited for production use.
