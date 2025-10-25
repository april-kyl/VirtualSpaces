# VirtualSpaces

A Clarity smart contract for purchasing and managing digital storefronts in virtual shopping centers with integrated foot-traffic analytics on the Stacks blockchain.

## Overview

VirtualSpaces enables users to create virtual shopping centers, purchase individual storefronts, and track visitor analytics. The contract provides a complete marketplace for digital real estate with ownership management, resale functionality, and comprehensive foot-traffic monitoring.

## Features

- **Shopping Center Creation**: Contract owner can create virtual shopping centers with configurable storefront capacity
- **Storefront Purchase**: Users can purchase available storefronts in any shopping center
- **Ownership Management**: Full ownership rights with transfer capabilities
- **Secondary Market**: List and sell storefronts to other users
- **Foot Traffic Analytics**: Track daily, weekly, monthly, and total visitor counts for each storefront
- **Storefront Customization**: Update storefront names and descriptions
- **User Portfolio**: Track all storefronts owned by each user
- **Location-based Lookup**: Find storefronts by shopping center and storefront number

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Contract Version**: 1.0.0
- **Maximum Storefronts per User**: 100

### Data Structures

#### Shopping Centers
- Name (max 100 characters)
- Location (max 200 characters)
- Total storefront capacity
- Creator information
- Creation block height

#### Storefronts
- Center ID and storefront number
- Owner principal
- Purchase price
- Name (max 100 characters)
- Description (max 500 characters)
- Purchase block height
- Sale status and price

#### Foot Traffic Analytics
- Daily visitor count
- Weekly visitor count
- Monthly visitor count
- Total cumulative visitors
- Last update block height

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Stacks CLI](https://docs.stacks.co/docs/nodes-and-miners/stacks-node-configuration) (optional for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd VirtualSpaces
```

2. Navigate to the contract directory:
```bash
cd VirtualSpaces_contract
```

3. Check the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Creating a Shopping Center

Only the contract owner can create shopping centers:

```clarity
(contract-call? .VirtualSpaces create-shopping-center
    "Downtown Digital Mall"
    "Virtual District 1, Block A"
    u50)
```

### Purchasing a Storefront

Any user can purchase an available storefront:

```clarity
(contract-call? .VirtualSpaces purchase-storefront
    u1                              ;; center-id
    u5                              ;; storefront-number
    u1000000                        ;; price in micro-STX
    "Coffee Shop"                   ;; storefront name
    "Premium coffee and pastries")  ;; description
```

### Listing a Storefront for Sale

Storefront owners can list their properties for sale:

```clarity
(contract-call? .VirtualSpaces list-storefront-for-sale
    u1          ;; storefront-id
    u1500000)   ;; sale-price
```

### Buying a Listed Storefront

Purchase a storefront from another user:

```clarity
(contract-call? .VirtualSpaces buy-storefront u1)
```

### Updating Storefront Details

Owners can update their storefront information:

```clarity
(contract-call? .VirtualSpaces update-storefront
    u1                                    ;; storefront-id
    "Premium Coffee Shop"                 ;; new name
    "Specialty coffee, tea, and baked goods")  ;; new description
```

### Updating Foot Traffic Analytics

Only the contract owner can update analytics:

```clarity
(contract-call? .VirtualSpaces update-foot-traffic
    u1      ;; storefront-id
    u250    ;; daily visitors
    u1750   ;; weekly visitors
    u7500)  ;; monthly visitors
```

## Contract Functions Documentation

### Public Functions

#### `create-shopping-center`
**Access**: Contract owner only
**Parameters**:
- `name` (string-ascii 100): Shopping center name
- `location` (string-ascii 200): Location description
- `total-storefronts` (uint): Maximum number of storefronts

**Returns**: `(response uint uint)` - Shopping center ID on success

**Description**: Creates a new virtual shopping center with specified capacity.

---

#### `purchase-storefront`
**Access**: Any user
**Parameters**:
- `center-id` (uint): Shopping center identifier
- `storefront-number` (uint): Storefront position in center
- `price` (uint): Purchase price
- `storefront-name` (string-ascii 100): Storefront name
- `description` (string-ascii 500): Storefront description

**Returns**: `(response uint uint)` - Storefront ID on success

**Description**: Purchases an available storefront and initializes its analytics.

**Validations**:
- Price must be greater than 0
- Storefront number must be within center capacity
- Storefront must not already be occupied

---

#### `list-storefront-for-sale`
**Access**: Storefront owner
**Parameters**:
- `storefront-id` (uint): Storefront identifier
- `sale-price` (uint): Listing price

**Returns**: `(response bool uint)`

**Description**: Lists a storefront for sale on the secondary market.

---

#### `unlist-storefront`
**Access**: Storefront owner
**Parameters**:
- `storefront-id` (uint): Storefront identifier

**Returns**: `(response bool uint)`

**Description**: Removes a storefront from sale listings.

---

#### `buy-storefront`
**Access**: Any user (except current owner)
**Parameters**:
- `storefront-id` (uint): Storefront identifier

**Returns**: `(response bool uint)`

**Description**: Purchases a listed storefront from another user. Transfers ownership and updates user portfolios.

**Note**: Payment transfer functionality is commented out in current version.

---

#### `update-storefront`
**Access**: Storefront owner
**Parameters**:
- `storefront-id` (uint): Storefront identifier
- `storefront-name` (string-ascii 100): New name
- `description` (string-ascii 500): New description

**Returns**: `(response bool uint)`

**Description**: Updates storefront name and description.

---

#### `update-foot-traffic`
**Access**: Contract owner only
**Parameters**:
- `storefront-id` (uint): Storefront identifier
- `daily` (uint): Daily visitor count
- `weekly` (uint): Weekly visitor count
- `monthly` (uint): Monthly visitor count

**Returns**: `(response bool uint)`

**Description**: Updates foot traffic analytics for a storefront. Automatically accumulates total visitors.

---

### Read-Only Functions

#### `get-shopping-center`
**Parameters**: `center-id` (uint)
**Returns**: Shopping center details or none

---

#### `get-storefront`
**Parameters**: `storefront-id` (uint)
**Returns**: Storefront details or none

---

#### `get-storefront-by-location`
**Parameters**: `center-id` (uint), `storefront-number` (uint)
**Returns**: Storefront ID or none

---

#### `get-foot-traffic`
**Parameters**: `storefront-id` (uint)
**Returns**: Foot traffic analytics or none

---

#### `get-user-storefronts`
**Parameters**: `user` (principal)
**Returns**: List of storefront IDs owned by user

---

#### `get-shopping-center-count`
**Returns**: Total number of shopping centers created

---

#### `get-storefront-count`
**Returns**: Total number of storefronts purchased

---

#### `get-contract-owner`
**Returns**: Contract owner principal

---

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Audit the contract thoroughly before deployment

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment Steps

1. Verify contract deployment on the Stacks Explorer
2. Create initial shopping centers
3. Document contract address for frontend integration
4. Set up analytics update automation (if applicable)

## Security Notes

### Current Limitations

1. **Payment Transfer**: The STX transfer functionality in `buy-storefront` is currently commented out. This must be implemented before production use.

2. **Filter Function**: The `is-not-target` helper function in `remove-storefront-from-user` is simplified and needs full implementation for proper storefront removal.

3. **Access Control**: Only the contract owner can:
   - Create shopping centers
   - Update foot traffic analytics

### Best Practices

1. **Testing**: Thoroughly test all functions on devnet and testnet before mainnet deployment
2. **Price Validation**: Always validate prices are greater than zero before transactions
3. **Ownership Verification**: The contract enforces ownership checks for sensitive operations
4. **Storefront Limits**: Maximum 100 storefronts per user (configurable in contract)

### Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Not the owner
- `u104`: Insufficient funds
- `u105`: Invalid price
- `u106`: Storefront already occupied
- `u107`: Invalid shopping center

### Audit Recommendations

Before production deployment:
- Implement and test STX transfer functionality
- Complete the storefront removal filter logic
- Add comprehensive unit tests
- Conduct professional security audit
- Test edge cases (maximum capacity, concurrent purchases, etc.)
- Implement rate limiting if needed
- Consider adding pause/emergency stop functionality

## License

[Specify your license here]

## Contributing

[Add contribution guidelines here]

## Support

[Add support contact information here]
