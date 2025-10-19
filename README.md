# Carbon Calculator Smart Contract

A Clarity smart contract for the Stacks blockchain that enables automated carbon footprint calculation and offset recommendations. This contract allows users to track their carbon emissions across various activities and receive recommendations for carbon offset amounts.

## Overview

The Carbon Calculator smart contract provides a decentralized solution for tracking and calculating carbon emissions. Users can record various activities (transportation, energy consumption, etc.) and the contract automatically calculates the associated carbon footprint based on predefined emission factors.

## Features

- **Multi-Activity Carbon Tracking**: Calculate emissions for multiple activity types including:
  - Car travel (220 kg CO2e per 1000km)
  - Flight travel (250 kg CO2e per 1000km)
  - Train travel (40 kg CO2e per 1000km)
  - Electricity consumption (500 kg CO2e per 1000kWh)
  - Natural gas consumption (200 kg CO2e per 1000kWh)

- **Automated Emission Calculations**: Real-time carbon footprint calculations based on activity amount and emission factors

- **User Footprint History**: Track individual user's total emissions, activity count, and last update timestamp

- **Activity Records**: Store detailed records of each carbon-generating activity

- **Offset Recommendations**: Calculate recommended offset costs in micro-STX (0.1 STX per kg CO2e)

- **Custom Emission Factors**: Contract owner can define custom emission factors for specialized activities

- **Global Statistics**: Track total emissions and total users across the platform

- **User Control**: Users can reset their footprint to start fresh

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Data Structures

#### User Footprints Map
Stores aggregate carbon footprint data per user:
- `total-emissions`: Total kg CO2e emitted by the user
- `last-updated`: Block height of last update
- `activity-count`: Number of activities recorded

#### Activity Records Map
Stores individual activity details:
- `activity-type`: Type of activity (string, max 20 chars)
- `amount`: Quantity of activity (distance in km or energy in kWh)
- `emissions`: Calculated emissions in kg CO2e
- `timestamp`: Block height when recorded

#### Custom Emission Factors Map
Allows contract owner to set custom emission factors for specific activity types.

### Constants

- **Emission Factors**:
  - Car: 220 kg CO2e per 1000km
  - Flight: 250 kg CO2e per 1000km
  - Train: 40 kg CO2e per 1000km
  - Electricity: 500 kg CO2e per 1000kWh
  - Natural Gas: 200 kg CO2e per 1000kWh

- **Offset Cost**: 100,000 micro-STX per kg CO2e (0.1 STX per kg)

### Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Invalid activity type
- `u102`: Invalid amount (must be greater than 0)
- `u103`: User footprint not found

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Node.js](https://nodejs.org/) (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd carbon-calculator
```

2. Navigate to the contract directory:
```bash
cd carbon-calculator_contract
```

3. Install dependencies (if any):
```bash
npm install
```

4. Verify contract integrity:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Calculate Carbon Footprint

Calculate emissions for a car journey of 500 km:

```clarity
(contract-call? .carbon-calculator calculate-footprint "car" u500)
;; Returns: (ok { emissions: u110, activity-id: u0 })
;; Calculation: (500 * 220) / 1000 = 110 kg CO2e
```

Calculate emissions for electricity consumption of 300 kWh:

```clarity
(contract-call? .carbon-calculator calculate-footprint "electricity" u300)
;; Returns: (ok { emissions: u150, activity-id: u1 })
;; Calculation: (300 * 500) / 1000 = 150 kg CO2e
```

### Get Offset Recommendation

Get the recommended offset cost for 150 kg CO2e:

```clarity
(contract-call? .carbon-calculator get-offset-recommendation u150)
;; Returns: (ok u15000000)
;; Cost: 150 * 100000 = 15,000,000 micro-STX (15 STX)
```

### Retrieve User Footprint

Check a user's total carbon footprint:

```clarity
(contract-call? .carbon-calculator get-user-footprint 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (ok (some { total-emissions: u260, last-updated: u12345, activity-count: u2 }))
```

### Get Activity Record

Retrieve a specific activity record:

```clarity
(contract-call? .carbon-calculator get-activity-record 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u0)
;; Returns: (ok (some { activity-type: "car", amount: u500, emissions: u110, timestamp: u12340 }))
```

### View Global Statistics

Get platform-wide statistics:

```clarity
(contract-call? .carbon-calculator get-global-stats)
;; Returns: (ok { total-emissions: u1500000, total-users: u250 })
```

### Calculate Total Offset Cost for User

Calculate the total offset cost for a user's entire footprint:

```clarity
(contract-call? .carbon-calculator calculate-user-offset-cost 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (ok u26000000)
;; If user has 260 kg CO2e total: 260 * 100000 = 26,000,000 micro-STX (26 STX)
```

### Reset User Footprint

Allow users to reset their carbon footprint:

```clarity
(contract-call? .carbon-calculator reset-footprint)
;; Returns: (ok true)
```

### Set Custom Emission Factor (Owner Only)

Contract owner can set custom emission factors:

```clarity
(contract-call? .carbon-calculator set-emission-factor "bus" u80)
;; Returns: (ok true)
;; Sets bus emission factor to 80 kg CO2e per 1000km
```

## Contract Functions Documentation

### Public Functions

#### `calculate-footprint`
```clarity
(define-public (calculate-footprint (activity-type (string-ascii 20)) (amount uint)))
```
Calculates and records carbon emissions for a specific activity.

**Parameters**:
- `activity-type`: Type of activity ("car", "flight", "train", "electricity", "natural-gas", or custom)
- `amount`: Amount of activity in units (km for transport, kWh for energy)

**Returns**: `(ok { emissions: uint, activity-id: uint })` or error

**Effects**:
- Creates activity record
- Updates user footprint
- Increments global statistics

---

#### `get-offset-recommendation`
```clarity
(define-public (get-offset-recommendation (emissions-kg uint)))
```
Calculates the recommended offset cost in micro-STX for a given emission amount.

**Parameters**:
- `emissions-kg`: Amount of emissions in kg CO2e

**Returns**: `(ok uint)` - Cost in micro-STX

---

#### `set-emission-factor`
```clarity
(define-public (set-emission-factor (activity-type (string-ascii 20)) (factor uint)))
```
Sets a custom emission factor for an activity type. **Owner only**.

**Parameters**:
- `activity-type`: Name of the activity type
- `factor`: Emission factor in kg CO2e per 1000 units

**Returns**: `(ok true)` or `err-owner-only`

---

#### `reset-footprint`
```clarity
(define-public (reset-footprint))
```
Resets the calling user's footprint data.

**Returns**: `(ok true)` or `err-not-found`

---

### Read-Only Functions

#### `get-emission-factor`
```clarity
(define-read-only (get-emission-factor (activity-type (string-ascii 20))))
```
Retrieves the emission factor for an activity type (custom or default).

**Returns**: `uint` - Emission factor or `u0` if not found

---

#### `get-user-footprint`
```clarity
(define-read-only (get-user-footprint (user principal)))
```
Retrieves a user's total footprint data.

**Returns**: `(ok (optional { total-emissions: uint, last-updated: uint, activity-count: uint }))`

---

#### `get-activity-record`
```clarity
(define-read-only (get-activity-record (user principal) (activity-id uint)))
```
Retrieves a specific activity record for a user.

**Returns**: `(ok (optional { activity-type: string-ascii, amount: uint, emissions: uint, timestamp: uint }))`

---

#### `get-user-activity-count`
```clarity
(define-read-only (get-user-activity-count (user principal)))
```
Gets the number of activities recorded by a user.

**Returns**: `(ok uint)` - Activity count

---

#### `get-global-stats`
```clarity
(define-read-only (get-global-stats))
```
Retrieves platform-wide statistics.

**Returns**: `(ok { total-emissions: uint, total-users: uint })`

---

#### `calculate-user-offset-cost`
```clarity
(define-read-only (calculate-user-offset-cost (user principal)))
```
Calculates the total offset cost for a user's entire footprint.

**Returns**: `(ok uint)` - Cost in micro-STX or `err-not-found`

---

#### `get-offset-cost-per-kg`
```clarity
(define-read-only (get-offset-cost-per-kg))
```
Returns the offset cost constant.

**Returns**: `(ok u100000)` - Cost per kg in micro-STX

---

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .carbon-calculator calculate-footprint "car" u1000)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p carbon-calculator_contract testnet
```

3. Verify deployment:
```bash
clarinet deployments check testnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production configuration

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply -p carbon-calculator_contract mainnet
```

4. Verify contract on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control
- Only the contract owner (deployer) can set custom emission factors via `set-emission-factor`
- Users can only reset their own footprint data
- All activity calculations are transparent and verifiable on-chain

### Input Validation
- Amount must be greater than 0 (`err-invalid-amount`)
- Emission factor must be greater than 0 (`err-invalid-activity`)
- Activity types are validated against known types or custom factors

### Data Integrity
- All calculations use integer arithmetic to avoid precision issues
- Emission calculations use formula: `(amount * emission-factor) / 1000`
- User activity IDs are automatically incremented to prevent overwrites

### Best Practices
1. **Test thoroughly**: Always test calculations on devnet/testnet before mainnet use
2. **Verify emission factors**: Ensure emission factors align with scientific standards
3. **Monitor gas costs**: Large-scale data retrieval may incur significant read costs
4. **Audit custom factors**: Review custom emission factors set by contract owner
5. **Backup data**: Consider indexing contract data off-chain for analytics

### Known Limitations
- Activity records are stored indefinitely (no automatic cleanup)
- Activity type strings limited to 20 ASCII characters
- No built-in mechanism to prevent duplicate entries for same activity
- Reset function deletes all user data irreversibly

### Recommendations
- Implement off-chain indexing for historical data analysis
- Consider adding activity deduplication logic in application layer
- Monitor contract storage growth for long-term sustainability
- Validate emission factors against recognized carbon accounting standards
- Implement multi-sig for critical owner functions in production

## Contributing

Contributions are welcome! Please ensure:
- All tests pass before submitting PRs
- New features include appropriate test coverage
- Code follows Clarity best practices
- Documentation is updated accordingly

## License

This project is open source. Please refer to the LICENSE file for details.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Acknowledgments

Emission factors are based on standard carbon accounting methodologies. Always verify factors against current scientific data for production use.
