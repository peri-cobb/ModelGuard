# ModelGuard

IP registry for minting business model patents and process protection as on-chain assets.

## Overview

ModelGuard is a Clarity smart contract built on the Stacks blockchain that enables users to register and mint intellectual property rights such as business models and processes as unique on-chain assets. The contract provides immutable ownership records, licensing capabilities, and royalty management for IP assets stored as NFTs.

## Features

- **IP Asset Minting**: Register business models and processes as NFT-based on-chain assets
- **Ownership Management**: Immutable ownership records with transfer capabilities
- **Duplicate Prevention**: Content hash verification to prevent duplicate IP registrations
- **Licensing System**: Grant and revoke licenses to IP assets with expiry tracking
- **Royalty Management**: Set and track royalty information for IP assets
- **Status Tracking**: Update and monitor the status of registered IP assets
- **Registry Control**: Emergency pause/unpause functionality for contract owner
- **Multi-Category Support**: Organize IP assets by customizable categories

## Technical Specifications

### Blockchain
- **Network**: Stacks
- **Language**: Clarity 3
- **Token Standard**: Non-Fungible Token (NFT)

### Contract Details
- **Contract Name**: ModelGuard
- **Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Data Structures

#### IP Asset Properties
- **Title**: ASCII string (max 100 characters)
- **Description**: UTF-8 string (max 500 characters)
- **Category**: ASCII string (max 50 characters)
- **Creator**: Principal (immutable)
- **Timestamp**: Block height at creation
- **Content Hash**: ASCII string (64 characters) - unique identifier
- **Status**: ASCII string (max 20 characters)

#### Licensing Properties
- **License Type**: ASCII string (max 50 characters)
- **Licensee**: Principal
- **Expiry**: Optional block height
- **Active Status**: Boolean

#### Royalty Properties
- **Royalty Percentage**: Uint (max 10000 = 100%)
- **Royalty Recipient**: Principal

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (for testing and deployment scripts)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ModelGuard
```

2. Install Clarinet (if not already installed):
```bash
# macOS/Linux
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.x.x/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin/

# Or use Homebrew on macOS
brew install clarinet
```

3. Navigate to the contract directory:
```bash
cd ModelGuard_contract
```

4. Verify the installation:
```bash
clarinet --version
```

## Usage Examples

### Minting an IP Asset

```clarity
(contract-call? .ModelGuard mint-ip-asset
  "Revolutionary Business Model"
  u"A comprehensive description of the innovative business process that transforms traditional approaches to customer engagement and revenue generation."
  "business-model"
  "a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9d0e1f2"
)
;; Returns: (ok u1)
```

### Transferring an IP Asset

```clarity
(contract-call? .ModelGuard transfer-ip-asset
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
;; Returns: (ok true)
```

### Granting a License

```clarity
(contract-call? .ModelGuard grant-license
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "commercial-use"
  (some u52560) ;; Approximately 1 year (assuming 10 min blocks)
)
;; Returns: (ok true)
```

### Setting Royalty Information

```clarity
(contract-call? .ModelGuard set-royalty-info
  u1
  u500  ;; 5% (500/10000)
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
;; Returns: (ok true)
```

### Querying IP Asset Information

```clarity
(contract-call? .ModelGuard get-ip-asset u1)
;; Returns: (some {title: "Revolutionary Business Model", ...})

(contract-call? .ModelGuard get-ip-owner u1)
;; Returns: (some 'SP...)

(contract-call? .ModelGuard has-active-license u1 'SP...)
;; Returns: (ok true) or (ok false)
```

## Contract Functions Documentation

### Public Functions

#### mint-ip-asset
Mints a new IP asset as an NFT.

**Parameters:**
- `title` (string-ascii 100): The title of the IP asset
- `description` (string-utf8 500): Detailed description of the IP asset
- `category` (string-ascii 50): Category classification
- `content-hash` (string-ascii 64): Unique content hash (SHA-256 recommended)

**Returns:** `(response uint uint)` - Token ID on success

**Errors:**
- `u104` (err-invalid-input): Invalid or empty input
- `u102` (err-already-exists): Content hash already registered
- `u103` (err-unauthorized): Registry is paused

**Example:**
```clarity
(mint-ip-asset "Patent Title" u"Description" "category" "hash...")
```

---

#### transfer-ip-asset
Transfers ownership of an IP asset to another principal.

**Parameters:**
- `token-id` (uint): The ID of the IP asset to transfer
- `recipient` (principal): The recipient's principal address

**Returns:** `(response bool uint)`

**Errors:**
- `u103` (err-unauthorized): Caller is not the owner

---

#### update-ip-status
Updates the status of an IP asset (owner only).

**Parameters:**
- `token-id` (uint): The ID of the IP asset
- `new-status` (string-ascii 20): New status value (e.g., "active", "inactive", "pending")

**Returns:** `(response bool uint)`

**Errors:**
- `u101` (err-not-found): Asset does not exist
- `u103` (err-unauthorized): Caller is not the owner

---

#### grant-license
Grants a license to use an IP asset.

**Parameters:**
- `asset-id` (uint): The ID of the IP asset
- `licensee` (principal): The licensee's principal address
- `license-type` (string-ascii 50): Type of license (e.g., "commercial", "personal")
- `expiry` (optional uint): Block height when license expires (none for perpetual)

**Returns:** `(response bool uint)`

**Errors:**
- `u103` (err-unauthorized): Caller is not the owner
- `u101` (err-not-found): Asset does not exist

---

#### revoke-license
Revokes an existing license.

**Parameters:**
- `asset-id` (uint): The ID of the IP asset
- `licensee` (principal): The licensee's principal address

**Returns:** `(response bool uint)`

**Errors:**
- `u103` (err-unauthorized): Caller is not the owner
- `u101` (err-not-found): License does not exist

---

#### set-royalty-info
Sets royalty information for an IP asset.

**Parameters:**
- `asset-id` (uint): The ID of the IP asset
- `royalty-percentage` (uint): Royalty percentage (basis points, max 10000 = 100%)
- `royalty-recipient` (principal): Recipient of royalties

**Returns:** `(response bool uint)`

**Errors:**
- `u103` (err-unauthorized): Caller is not the owner
- `u101` (err-not-found): Asset does not exist
- `u104` (err-invalid-input): Percentage exceeds 100%

---

#### set-registry-pause
Pauses or unpauses the registry (contract owner only).

**Parameters:**
- `paused` (bool): True to pause, false to unpause

**Returns:** `(response bool uint)`

**Errors:**
- `u100` (err-owner-only): Caller is not the contract owner

---

### Read-Only Functions

#### get-ip-asset
Retrieves complete information about an IP asset.

**Parameters:**
- `token-id` (uint): The ID of the IP asset

**Returns:** `(optional {...})` - Asset information or none

---

#### get-ip-owner
Gets the current owner of an IP asset.

**Parameters:**
- `token-id` (uint): The ID of the IP asset

**Returns:** `(optional principal)` - Owner's principal or none

---

#### get-token-by-hash
Retrieves the token ID associated with a content hash.

**Parameters:**
- `content-hash` (string-ascii 64): The content hash to query

**Returns:** `(optional uint)` - Token ID or none

---

#### get-last-token-id
Gets the ID of the last minted token.

**Returns:** `(response uint uint)` - Last token ID

---

#### is-registry-paused
Checks if the registry is currently paused.

**Returns:** `(response bool uint)` - Pause status

---

#### get-license-info
Retrieves license information for a specific licensee and asset.

**Parameters:**
- `asset-id` (uint): The ID of the IP asset
- `licensee` (principal): The licensee's principal address

**Returns:** `(optional {...})` - License information or none

---

#### get-royalty-info
Retrieves royalty information for an IP asset.

**Parameters:**
- `asset-id` (uint): The ID of the IP asset

**Returns:** `(optional {...})` - Royalty information or none

---

#### has-active-license
Checks if a licensee has an active, non-expired license.

**Parameters:**
- `asset-id` (uint): The ID of the IP asset
- `licensee` (principal): The licensee's principal address

**Returns:** `(response bool uint)` - True if license is active and valid

---

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
cd ModelGuard_contract
clarinet console
```

2. Deploy and test the contract:
```clarity
(contract-call? .ModelGuard mint-ip-asset "Test Asset" u"Description" "test" "hash123...")
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment on [Stacks Testnet Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Using Stacks CLI

Alternative deployment method:

```bash
stx deploy_contract \
  ModelGuard \
  ./contracts/ModelGuard.clar \
  --testnet
```

## Security Notes

### Access Control
- **Contract Owner**: Only the contract owner (deployer) can pause/unpause the registry
- **Asset Owner**: Only the NFT owner can transfer assets, update status, grant/revoke licenses, and set royalty information
- **Immutable Creator**: The original creator is permanently recorded and cannot be changed

### Input Validation
- Title and content hash must not be empty
- Content hash must be unique (duplicates are rejected)
- Royalty percentage cannot exceed 10000 (100%)
- All string inputs have defined maximum lengths to prevent overflow

### Security Best Practices

1. **Content Hash Generation**: Use SHA-256 or similar cryptographic hash functions to generate unique content hashes
2. **Registry Pause**: The pause mechanism provides emergency control but should be used sparingly
3. **License Expiry**: Always specify expiry blocks for temporary licenses to prevent indefinite access
4. **Ownership Verification**: All sensitive operations verify ownership before execution
5. **Duplicate Prevention**: The content-hash-registry map prevents registration of identical IP assets

### Known Considerations

- **Immutability**: Once minted, core IP asset data (title, description, category, creator, content-hash) cannot be modified, only the status field can be updated
- **Off-chain Storage**: The contract stores metadata on-chain; large files should be stored off-chain with hashes referencing them
- **License Enforcement**: The contract tracks licensing but does not enforce off-chain usage
- **Royalty Payment**: Royalty information is stored but payment enforcement must be implemented separately
- **Block Height**: License expiry uses block height; consider that Stacks blocks are approximately 10 minutes

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Asset or license not found |
| u102 | err-already-exists | Content hash already registered |
| u103 | err-unauthorized | Caller not authorized for this operation |
| u104 | err-invalid-input | Invalid input parameters |
| u105 | err-transfer-failed | NFT transfer operation failed |

## Development

### Testing

Run the test suite:
```bash
clarinet test
```

### Code Analysis

Run static analysis:
```bash
clarinet check
```

### Project Structure

```
ModelGuard/
├── README.md
└── ModelGuard_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── ModelGuard.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── package.json
    └── tsconfig.json
```

## License

Please refer to the project license file for usage terms and conditions.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow the existing code style before submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the project repository.

---

**Note**: This contract manages intellectual property rights on-chain. Ensure you have proper legal ownership of any IP before registering it on the blockchain. On-chain registration does not replace legal patent or trademark protection in applicable jurisdictions.
