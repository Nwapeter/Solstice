# ArenaVault & Solstice

A comprehensive blockchain gaming portfolio management ecosystem built on Stacks, featuring automated staking strategies and advanced analytics for CryptoColosseum integration.

## Project Overview

ArenaVault & Solstice consists of two interconnected smart contracts designed to revolutionize portfolio management in blockchain gaming:

- **ArenaVault**: Multi-game portfolio management with automated staking capabilities
- **Solstice**: Advanced analytics and automated rebalancing subsidiary contract

## Core Features

### ArenaVault (Main Contract)

**Portfolio Management**
- Create and manage multiple gaming portfolios with customizable risk profiles
- Set maximum stake amounts per game and portfolio-wide limits
- Track comprehensive performance metrics including ROI, win rates, and net profits

**Automated Staking System**
- Deposit STX to vault for automated portfolio management
- Create sophisticated staking strategies (fixed, percentage, Kelly criterion, Martingale)
- Automated execution based on predefined conditions and risk parameters

**CryptoColosseum Integration**
- Direct integration with CryptoColosseum gaming platform
- Automated staking on players and games through portfolio system
- Seamless claiming of winnings with portfolio performance tracking

**Risk Management**
- Comprehensive risk assessment framework with configurable tolerance levels
- Real-time risk scoring for games and players
- Automated risk limit enforcement to protect portfolio value

**Vault System**
- Secure STX deposit and withdrawal functionality
- Reserved balance tracking for pending automated stakes
- Emergency withdrawal capabilities with proper authorization

### Solstice (Analytics Contract)

**Seasonal Analytics**
- Track portfolio performance across astronomical seasons (winter/summer solstices, spring/autumn equinoxes)
- Calculate advanced metrics including Sharpe ratios, maximum drawdown, and volatility scores
- Trend analysis with bullish/bearish/neutral classifications

**Automated Rebalancing**
- Create and execute portfolio rebalancing operations with safety constraints
- Time-based restrictions to prevent excessive rebalancing
- Configurable rebalancing triggers based on performance thresholds

**Performance Forecasting**
- Generate ROI predictions with confidence ratings and risk assessments
- Season-specific forecasting based on historical correlations
- Multiple forecasting models with accuracy tracking

**Risk Analytics**
- Comprehensive risk metrics including VaR, CVaR, Beta, Alpha, and Sortino ratios
- Real-time volatility monitoring and drawdown analysis
- Portfolio efficiency scoring based on risk-adjusted returns

**Market Cycle Detection**
- Track and analyze market phases (bull, bear, sideways, recovery)
- Sentiment scoring and cycle strength measurements
- Automated turning point detection for optimal portfolio adjustments

## Contract Architecture

### Data Structures

**ArenaVault Core Maps:**
- `portfolios`: Complete portfolio information and settings
- `portfolio-positions`: Individual game/player positions within portfolios
- `strategies`: Automated staking strategy configurations
- `risk-assessments`: Risk analysis data for games and players
- `vault-balances`: User STX balances for automated staking

**Solstice Analytics Maps:**
- `season-data`: Seasonal performance analytics across astronomical periods
- `rebalance-operations`: Automated rebalancing operation tracking
- `performance-forecasts`: ROI predictions and accuracy measurements
- `risk-analysis`: Advanced risk metrics and volatility analysis
- `cycle-tracking`: Market cycle identification and phase analysis

### Integration Pattern

Both contracts use trait-based integration for secure inter-contract communication:

```clarity
(define-trait vault-interface
  (
    (get-portfolio (uint) (response (optional {...}) uint))
  )
)
```

This ensures type safety and prevents unauthorized access while maintaining flexibility for future enhancements.

## Key Functions

### ArenaVault Primary Functions

**Portfolio Operations:**
- `create-portfolio`: Initialize new portfolio with risk parameters
- `portfolio-stake`: Execute stakes through portfolio management
- `portfolio-claim`: Claim winnings and update portfolio metrics
- `update-portfolio`: Modify portfolio settings and risk tolerance

**Vault Management:**
- `deposit-to-vault`: Add STX for automated staking
- `withdraw-from-vault-v2`: Secure STX withdrawal with safety checks
- `toggle-auto-stake`: Enable/disable automated staking features

**Strategy Creation:**
- `create-strategy`: Define automated staking strategies
- `toggle-strategy`: Activate/deactivate strategy execution

### Solstice Analytics Functions

**Analytics Recording:**
- `record-season-analytics`: Capture seasonal performance data
- `record-risk-analysis`: Store comprehensive risk metrics
- `create-performance-forecast`: Generate ROI predictions

**Rebalancing Operations:**
- `create-rebalance-operation`: Queue portfolio rebalancing
- `execute-rebalance-operation`: Execute pending rebalancing operations
- `get-rebalance-recommendation`: Get AI-driven rebalancing suggestions

**Market Analysis:**
- `start-market-cycle`: Begin tracking new market phases
- `calculate-portfolio-score`: Generate efficiency ratings
- `get-current-cycle`: Retrieve active market cycle information

## Security Features

### Access Control
- Owner-only administrative functions with proper authorization checks
- Portfolio-specific permissions ensuring only owners can modify their assets
- Emergency pause mechanisms for critical situations

### Safety Mechanisms
- Parameter validation on all user inputs to prevent invalid operations
- Time-based constraints to prevent abuse of automated systems
- Balance verification before executing any financial operations
- Rebalancing locks during high volatility periods

### Error Handling
- Comprehensive error codes for precise debugging and user feedback
- Safe arithmetic operations to prevent overflow/underflow conditions
- Graceful failure modes with detailed error reporting

## Advanced Analytics

### Performance Metrics
- **ROI Calculation**: Precise return on investment tracking across all positions
- **Sharpe Ratio**: Risk-adjusted return measurements for portfolio comparison
- **Maximum Drawdown**: Peak-to-trough decline analysis for risk assessment
- **Volatility Scoring**: Standard deviation-based volatility measurements

### Risk Assessment
- **Value at Risk (VaR)**: Statistical risk measurement for potential losses
- **Conditional VaR**: Expected loss beyond VaR threshold
- **Beta Coefficient**: Market correlation and systematic risk analysis
- **Alpha Generation**: Excess return measurement above market performance

### Seasonal Analysis
- **Astronomical Periods**: Performance tracking across natural cycles
- **Trend Classification**: Automated bullish/bearish/neutral trend detection
- **Confidence Scoring**: Statistical confidence in performance predictions
- **Historical Correlation**: Past performance influence on future predictions

## Deployment Information

### Contract Constants
- Maximum portfolio games: 50 per portfolio
- Platform fee: 2% (configurable by owner)
- Performance tracking: 2,016 blocks (~2 weeks)
- Minimum rebalancing interval: 144 blocks (~1 day)
- Maximum rebalancing percentage: 20% per operation

### Gas Optimization
- Efficient data structures to minimize storage costs
- Batch operations where possible to reduce transaction overhead
- Lazy evaluation patterns for expensive calculations
- Optimized arithmetic operations using safe division helpers

## Integration Guide

### CryptoColosseum Integration

The contracts integrate seamlessly with CryptoColosseum through trait-based interfaces:

```clarity
(define-trait colosseum-trait
  (
    (get-game (uint) (response ...))
    (stake-on-player (uint uint uint) (response bool uint))
    (claim-winnings (uint uint) (response uint uint))
  )
)
```

### External System Integration

Both contracts expose comprehensive read-only functions for external system integration:
- Portfolio performance queries for dashboards
- Risk metric retrieval for external analysis tools
- Seasonal analytics export for reporting systems
- Real-time market cycle data for trading algorithms

## Usage Examples

### Creating a Portfolio
```clarity
(contract-call? .ArenaVault create-portfolio 
  "Gaming Portfolio" 
  "High-risk gaming strategy" 
  u800  ;; 8% risk tolerance
  u1000000  ;; 1M STX max per game
  u25)  ;; Max 25 games
```

### Recording Seasonal Analytics
```clarity
(contract-call? .Solstice record-season-analytics
  u1  ;; portfolio-id
  "winter"  ;; season
  u2024  ;; year
  u1000000  ;; initial value
  u1200000  ;; final value
  u1300000  ;; peak value
  u950000   ;; trough value
  u150      ;; transaction count
  u6500     ;; 65% success rate
  u800      ;; volatility measure
  .ArenaVault)  ;; vault contract reference
```

### Creating Automated Rebalancing
```clarity
(contract-call? .Solstice create-rebalance-operation
  u1  ;; target portfolio
  "seasonal"  ;; operation type
  u500000     ;; rebalance amount
  u300        ;; expected 3% gain
  .ArenaVault)  ;; vault contract reference
```

## Administrative Functions

### ArenaVault Administration
- `set-platform-fee`: Adjust platform fee percentage (owner only)
- `set-max-portfolio-games`: Configure maximum games per portfolio
- `set-emergency-pause`: Enable/disable emergency pause mode
- `emergency-withdraw`: Emergency STX withdrawal during pause

### Solstice Administration
- `update-active-season`: Change current astronomical season
- `toggle-analytics`: Enable/disable analytics recording
- `set-contract-pause`: Emergency pause for analytics contract
- `set-rebalance-lock`: Lock/unlock rebalancing operations

## Error Codes Reference

### ArenaVault Errors
- `u200`: Owner-only function access denied
- `u201`: Requested resource not found
- `u202`: Resource already exists
- `u203`: Insufficient balance for operation
- `u204`: Invalid parameter provided
- `u205`: Unauthorized access attempt
- `u206`: Strategy inactive or disabled
- `u207`: Risk limit exceeded
- `u208`: Invalid allocation percentage
- `u209`: CryptoColosseum call failed
- `u210`: Insufficient vault balance

### Solstice Errors
- `u300`: Owner-only function access denied
- `u301`: Requested resource not found
- `u302`: Resource already exists
- `u303`: Insufficient balance for operation
- `u304`: Invalid parameter provided
- `u305`: Unauthorized access attempt
- `u306`: Rebalancing operations locked
- `u307`: Insufficient time passed since last operation
- `u309`: Portfolio inactive or disabled
