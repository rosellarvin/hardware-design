# Hardware Design IP Registry

A Clarity smart contract for registering, protecting, and managing intellectual property rights for electronic hardware designs and component layouts on the Stacks blockchain.

## Overview

The Hardware Design IP Registry enables hardware designers and engineers to establish verifiable ownership of their electronic component designs, circuit layouts, and hardware architectures. This contract provides immutable proof of creation, ownership tracking, and transfer capabilities for hardware intellectual property.

## Features

- **Design Registration**: Register hardware designs with comprehensive metadata including name, description, design hash, and component count
- **Ownership Verification**: Cryptographically verifiable ownership records stored on-chain
- **Design Metadata Management**: Track design categories, versions, and custom tags
- **Ownership Transfer**: Securely transfer design ownership with complete audit trail
- **Transfer History**: Complete provenance tracking for all ownership changes
- **Design Locking**: Permanently lock designs to prevent unauthorized transfers
- **Multi-Design Portfolio**: Each owner can manage up to 100 registered designs
- **Hash-based Integrity**: Design integrity verification using cryptographic hashes

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Maximum Designs per Owner**: 100
- **Maximum Transfer History per Design**: 50 records
- **Maximum Tags per Design**: 10

### Data Structures

#### Design Record
- `owner`: Principal address of the design owner
- `name`: ASCII string (max 100 characters)
- `description`: UTF-8 string (max 500 characters)
- `design-hash`: 32-byte buffer for design integrity verification
- `component-count`: Number of components in the design
- `registered-at`: Block height at registration time
- `is-locked`: Boolean flag indicating transfer lock status

#### Design Metadata
- `category`: ASCII string (max 50 characters)
- `version`: ASCII string (max 20 characters)
- `tags`: List of up to 10 tags (max 30 characters each)

#### Transfer History Entry
- `from`: Previous owner principal
- `to`: New owner principal
- `transferred-at`: Block height of transfer

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for TypeScript integration)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd hardware-design
```

2. Navigate to the contract directory:
```bash
cd hardware-design_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering a Hardware Design

```clarity
(contract-call? .hardware-design register-design
    "PCB-2024-001"
    u"High-performance power supply circuit with advanced thermal management"
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
    u45
    "Power Supply"
    "v1.0.0"
    (list "power" "thermal" "high-efficiency"))
```

### Transferring Design Ownership

```clarity
(contract-call? .hardware-design transfer-design
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Locking a Design

```clarity
(contract-call? .hardware-design lock-design u1)
```

### Updating Design Metadata

```clarity
(contract-call? .hardware-design update-design-metadata
    u1
    "Power Supply"
    "v1.1.0"
    (list "power" "thermal" "high-efficiency" "updated"))
```

### Querying Design Information

```clarity
;; Get design details
(contract-call? .hardware-design get-design u1)

;; Get design metadata
(contract-call? .hardware-design get-design-metadata u1)

;; Get all designs owned by a principal
(contract-call? .hardware-design get-designs-by-owner tx-sender)

;; Get transfer history
(contract-call? .hardware-design get-transfer-history u1)

;; Check ownership
(contract-call? .hardware-design is-design-owner u1 tx-sender)

;; Check if design is locked
(contract-call? .hardware-design is-design-locked u1)

;; Get total design count
(contract-call? .hardware-design get-design-count)
```

## Contract Functions

### Public Functions

#### `register-design`
Registers a new hardware design with complete metadata.

**Parameters:**
- `name` (string-ascii 100): Design name
- `description` (string-utf8 500): Detailed description
- `design-hash` (buff 32): Cryptographic hash of design files
- `component-count` (uint): Number of components
- `category` (string-ascii 50): Design category
- `version` (string-ascii 20): Version identifier
- `tags` (list 10 (string-ascii 30)): Searchable tags

**Returns:** `(ok uint)` with the new design ID, or error code

**Errors:**
- `u102`: Design registration limit reached

#### `transfer-design`
Transfers design ownership to another principal.

**Parameters:**
- `design-id` (uint): ID of the design to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success, or error code

**Errors:**
- `u101`: Design not found
- `u103`: Caller is not the owner
- `u104`: Invalid transfer (e.g., transferring to self)
- `u105`: Design is locked

#### `lock-design`
Permanently locks a design to prevent future transfers.

**Parameters:**
- `design-id` (uint): ID of the design to lock

**Returns:** `(ok true)` on success, or error code

**Errors:**
- `u101`: Design not found
- `u103`: Caller is not the owner

#### `update-design-metadata`
Updates the metadata for an owned design.

**Parameters:**
- `design-id` (uint): ID of the design
- `category` (string-ascii 50): Updated category
- `version` (string-ascii 20): Updated version
- `tags` (list 10 (string-ascii 30)): Updated tags

**Returns:** `(ok true)` on success, or error code

**Errors:**
- `u101`: Design not found
- `u103`: Caller is not the owner

### Read-Only Functions

#### `get-design`
Retrieves complete design information by ID.

**Parameters:**
- `design-id` (uint): Design identifier

**Returns:** `(optional design-record)` or `none`

#### `get-design-metadata`
Retrieves design metadata by ID.

**Parameters:**
- `design-id` (uint): Design identifier

**Returns:** `(optional metadata-record)` or `none`

#### `get-designs-by-owner`
Returns list of all design IDs owned by a principal.

**Parameters:**
- `owner` (principal): Owner address

**Returns:** `(list uint)` of design IDs

#### `get-transfer-history`
Returns complete transfer history for a design.

**Parameters:**
- `design-id` (uint): Design identifier

**Returns:** `(list transfer-record)` of all transfers

#### `get-design-count`
Returns the total number of registered designs.

**Returns:** `uint` - Total design count

#### `is-design-owner`
Checks if a principal owns a specific design.

**Parameters:**
- `design-id` (uint): Design identifier
- `principal-check` (principal): Address to check

**Returns:** `bool` - true if owner, false otherwise

#### `is-design-locked`
Checks if a design is locked against transfers.

**Parameters:**
- `design-id` (uint): Design identifier

**Returns:** `bool` - true if locked, false otherwise

## Deployment Guide

### Local Development (Devnet)

1. Start local Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the console.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

## Security Notes

### Best Practices

1. **Design Hash Verification**: Always store the cryptographic hash of your design files off-chain and register the hash on-chain for integrity verification

2. **Lock Critical Designs**: Use the `lock-design` function for designs that should never be transferred to prevent accidental or unauthorized transfers

3. **Verify Before Transfer**: Always verify the recipient address before transferring design ownership, as transfers cannot be reversed (especially for locked designs)

4. **Metadata Accuracy**: Keep design metadata up-to-date to maintain accurate records of design versions and categories

5. **Transfer History**: Regularly review transfer history to ensure no unauthorized ownership changes have occurred

### Security Considerations

- **Immutability**: All design registrations are permanent and cannot be deleted
- **Owner-Only Operations**: Only the current design owner can transfer or lock their designs
- **Design Locking**: Locking is irreversible - once locked, a design cannot be unlocked or transferred
- **Hash Integrity**: The design hash is immutable after registration, ensuring design integrity
- **Transfer Limits**: Maximum 50 transfers per design to prevent history overflow
- **Portfolio Limits**: Maximum 100 designs per owner to prevent storage issues

### Error Codes

- `u100`: Owner-only operation (reserved for contract owner functions)
- `u101`: Design not found
- `u102`: Design already registered or limit reached
- `u103`: Unauthorized - caller is not the owner
- `u104`: Invalid transfer operation
- `u105`: Design is locked and cannot be transferred

## Use Cases

1. **PCB Design Protection**: Register printed circuit board layouts and component placements
2. **ASIC IP Registry**: Protect application-specific integrated circuit designs
3. **FPGA Configurations**: Register field-programmable gate array configurations
4. **Component Libraries**: Catalog and protect custom electronic component designs
5. **Hardware Module IP**: Protect modular hardware designs for licensing
6. **Design Portfolio Management**: Maintain a verifiable portfolio of hardware designs
7. **Collaborative Design**: Track design ownership in multi-party development scenarios
8. **IP Licensing**: Facilitate hardware design licensing with verifiable ownership

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## License

Review the license file in the repository for usage terms and conditions.

## Support

For issues, questions, or contributions, please open an issue in the repository.
