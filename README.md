# EdgeNet

A Clarity smart contract for managing and tracking edge computing nodes, 5G infrastructure, and network performance metrics on the Stacks blockchain.

## Overview

EdgeNet provides a decentralized registry and management system for edge infrastructure, enabling transparent tracking of distributed computing resources, 5G rollout progress, and low-latency network buildout. The contract allows authorized operators to register nodes and sites, monitor performance metrics, and maintain infrastructure status in a trustless, blockchain-based environment.

## Features

- **Edge Node Registry**: Register and manage edge computing nodes with capacity and performance specifications
- **5G Infrastructure Tracking**: Monitor 5G site deployments with coverage and frequency band information
- **Performance Metrics**: Record and track network performance including latency, throughput, packet loss, and uptime
- **Access Control**: Role-based permissions with contract owner and authorized operator management
- **Status Management**: Track infrastructure status (active, inactive, maintenance, degraded)
- **Ownership Verification**: Ensure only authorized operators can modify their registered infrastructure
- **Real-time Updates**: Update node and site performance characteristics and operational status

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Edge Nodes
- Node ID (unique identifier)
- Operator (principal address)
- Location (ASCII string, max 100 characters)
- Compute capacity (uint)
- Status (active/inactive/maintenance/degraded)
- Latency in milliseconds (max 100ms for registration)
- Bandwidth in Mbps
- Registration timestamp
- Last updated timestamp

#### 5G Sites
- Site ID (unique identifier)
- Operator (principal address)
- Location (ASCII string, max 100 characters)
- Coverage radius in kilometers
- Frequency band (ASCII string, max 20 characters)
- Status (active/inactive/maintenance/degraded)
- Deployment date
- Last updated timestamp

#### Network Metrics
- Metric ID (unique identifier)
- Node ID (associated edge node)
- Timestamp (block height)
- Latency in milliseconds
- Throughput in Mbps
- Packet loss percentage (0-100)
- Uptime percentage (0-100)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for development tooling)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EdgeNet
```

2. Install Clarinet (if not already installed):
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.8.0/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin/
```

3. Navigate to the contract directory:
```bash
cd EdgeNet_contract
```

4. Check the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Authorizing an Operator

Only the contract owner can authorize operators:

```clarity
(contract-call? .EdgeNet authorize-operator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Registering an Edge Node

Authorized operators can register edge computing nodes:

```clarity
(contract-call? .EdgeNet register-edge-node
  "New York, USA"
  u1000      ;; compute-capacity
  u15        ;; latency-ms (must be <= 100)
  u10000     ;; bandwidth-mbps
)
```

Returns: `(ok u1)` with the node ID

### Registering a 5G Site

Authorized operators can register 5G infrastructure:

```clarity
(contract-call? .EdgeNet register-fiveg-site
  "San Francisco, USA"
  u5         ;; coverage-radius-km
  "n78"      ;; frequency-band
)
```

Returns: `(ok u1)` with the site ID

### Updating Node Status

Node operators can update their node status:

```clarity
(contract-call? .EdgeNet update-node-status
  u1         ;; node-id
  u3         ;; status (maintenance)
)
```

Status codes:
- `u1` - Active
- `u2` - Inactive
- `u3` - Maintenance
- `u4` - Degraded

### Recording Performance Metrics

Node operators can record performance metrics:

```clarity
(contract-call? .EdgeNet record-metrics
  u1         ;; node-id
  u1         ;; metric-id
  u12        ;; latency-ms
  u9500      ;; throughput-mbps
  u2         ;; packet-loss-percent
  u99        ;; uptime-percent
)
```

### Updating Node Performance

Node operators can update latency and bandwidth:

```clarity
(contract-call? .EdgeNet update-node-performance
  u1         ;; node-id
  u10        ;; latency-ms (must be <= 100)
  u12000     ;; bandwidth-mbps
)
```

### Querying Data

#### Get Edge Node Details
```clarity
(contract-call? .EdgeNet get-edge-node u1)
```

#### Get 5G Site Details
```clarity
(contract-call? .EdgeNet get-fiveg-site u1)
```

#### Get Network Metrics
```clarity
(contract-call? .EdgeNet get-network-metrics u1)
```

#### Get Total Nodes
```clarity
(contract-call? .EdgeNet get-total-nodes)
```

#### Get Total 5G Sites
```clarity
(contract-call? .EdgeNet get-total-fiveg-sites)
```

#### Check Operator Authorization
```clarity
(contract-call? .EdgeNet is-authorized-operator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### `register-edge-node`
Registers a new edge computing node.

**Parameters:**
- `location` (string-ascii 100): Geographic location
- `compute-capacity` (uint): Computing capacity
- `latency-ms` (uint): Latency in milliseconds (max 100)
- `bandwidth-mbps` (uint): Bandwidth in Mbps

**Returns:** `(ok node-id)` or error

**Errors:**
- `err-unauthorized (u103)`: Caller is not an authorized operator
- `err-invalid-latency (u105)`: Latency exceeds 100ms

#### `register-fiveg-site`
Registers a new 5G infrastructure site.

**Parameters:**
- `location` (string-ascii 100): Geographic location
- `coverage-radius-km` (uint): Coverage radius in kilometers
- `frequency-band` (string-ascii 20): Frequency band identifier

**Returns:** `(ok site-id)` or error

**Errors:**
- `err-unauthorized (u103)`: Caller is not an authorized operator

#### `update-node-status`
Updates the operational status of an edge node.

**Parameters:**
- `node-id` (uint): Node identifier
- `new-status` (uint): New status code (1-4)

**Returns:** `(ok true)` or error

**Errors:**
- `err-not-found (u101)`: Node does not exist
- `err-unauthorized (u103)`: Caller is not the node operator
- `err-invalid-status (u104)`: Invalid status code

#### `update-fiveg-status`
Updates the operational status of a 5G site.

**Parameters:**
- `site-id` (uint): Site identifier
- `new-status` (uint): New status code (1-4)

**Returns:** `(ok true)` or error

**Errors:**
- `err-not-found (u101)`: Site does not exist
- `err-unauthorized (u103)`: Caller is not the site operator
- `err-invalid-status (u104)`: Invalid status code

#### `record-metrics`
Records network performance metrics for a node.

**Parameters:**
- `node-id` (uint): Node identifier
- `metric-id` (uint): Metric identifier
- `latency-ms` (uint): Latency in milliseconds
- `throughput-mbps` (uint): Throughput in Mbps
- `packet-loss-percent` (uint): Packet loss percentage (0-100)
- `uptime-percent` (uint): Uptime percentage (0-100)

**Returns:** `(ok true)` or error

**Errors:**
- `err-unauthorized (u103)`: Caller is not the node operator
- `err-invalid-status (u104)`: Invalid percentage values

#### `update-node-performance`
Updates the performance characteristics of an edge node.

**Parameters:**
- `node-id` (uint): Node identifier
- `latency-ms` (uint): New latency in milliseconds (max 100)
- `bandwidth-mbps` (uint): New bandwidth in Mbps

**Returns:** `(ok true)` or error

**Errors:**
- `err-not-found (u101)`: Node does not exist
- `err-unauthorized (u103)`: Caller is not the node operator
- `err-invalid-latency (u105)`: Latency exceeds 100ms

#### `authorize-operator`
Authorizes a principal to register and manage infrastructure (owner only).

**Parameters:**
- `operator` (principal): Principal to authorize

**Returns:** `(ok true)` or error

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner

#### `revoke-operator`
Revokes operator authorization (owner only).

**Parameters:**
- `operator` (principal): Principal to revoke

**Returns:** `(ok true)` or error

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner

### Read-Only Functions

#### `get-edge-node`
Retrieves edge node details.

**Parameters:**
- `node-id` (uint): Node identifier

**Returns:** Node data or `none`

#### `get-fiveg-site`
Retrieves 5G site details.

**Parameters:**
- `site-id` (uint): Site identifier

**Returns:** Site data or `none`

#### `get-network-metrics`
Retrieves network performance metrics.

**Parameters:**
- `metric-id` (uint): Metric identifier

**Returns:** Metric data or `none`

#### `get-total-nodes`
Returns the total number of registered edge nodes.

**Returns:** `(ok total-nodes)`

#### `get-total-fiveg-sites`
Returns the total number of registered 5G sites.

**Returns:** `(ok total-fiveg-sites)`

#### `get-network-version`
Returns the current network version.

**Returns:** `(ok network-version)`

#### `is-authorized-operator`
Checks if a principal is an authorized operator.

**Parameters:**
- `operator` (principal): Principal to check

**Returns:** `true` or `false`

#### `is-node-operator`
Checks if a principal is the operator of a specific node.

**Parameters:**
- `operator` (principal): Principal to check
- `node-id` (uint): Node identifier

**Returns:** `true` or `false`

#### `is-site-operator`
Checks if a principal is the operator of a specific site.

**Parameters:**
- `operator` (principal): Principal to check
- `site-id` (uint): Site identifier

**Returns:** `true` or `false`

#### `get-contract-owner`
Returns the contract owner principal.

**Returns:** `(ok contract-owner)`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

5. After deployment, immediately authorize initial operators:
```bash
# Use Stacks CLI or web interface to call authorize-operator
```

## Security Notes

### Access Control
- **Contract Owner**: The deployer becomes the contract owner with exclusive rights to authorize/revoke operators
- **Authorized Operators**: Only authorized operators can register nodes and sites
- **Ownership Verification**: All update functions verify that the caller owns the resource being modified

### Validation
- **Latency Constraints**: Edge nodes must have latency <= 100ms to ensure low-latency requirements
- **Status Validation**: Only valid status codes (1-4) are accepted
- **Percentage Validation**: Packet loss and uptime percentages must be between 0-100
- **Existence Checks**: Update operations verify that resources exist before modification

### Best Practices
1. **Operator Authorization**: Only authorize trusted operators who will maintain accurate infrastructure data
2. **Regular Metrics**: Record performance metrics regularly to maintain accurate network state
3. **Status Updates**: Update node/site status promptly when infrastructure state changes
4. **Access Management**: Periodically review and revoke unauthorized or inactive operators
5. **Data Accuracy**: Ensure location strings and technical specifications are accurate for infrastructure tracking

### Known Limitations
- No mechanism to transfer node/site ownership between operators
- Metric IDs must be managed by operators to avoid collisions
- No built-in mechanism to decommission or remove nodes/sites
- Status history is not maintained (only current status is stored)
- Geographic location is stored as ASCII string without standardized format

### Audit Recommendations
- Verify operator authorization before granting access
- Monitor unusual patterns in metric recording
- Implement off-chain validation for location data accuracy
- Consider implementing events/logging for critical state changes in future versions
- Review operator permissions periodically

## Development

### Project Structure
```
EdgeNet_contract/
├── contracts/
│   └── EdgeNet.clar          # Main contract file
├── settings/
│   ├── Devnet.toml           # Devnet configuration
│   ├── Testnet.toml          # Testnet configuration
│   └── Mainnet.toml          # Mainnet configuration
├── Clarinet.toml             # Project configuration
├── package.json              # Node.js dependencies
└── tsconfig.json             # TypeScript configuration
```

### Testing

Create test files in the `tests/` directory:

```bash
clarinet test
```

### Console Testing

Launch the Clarinet console for interactive testing:

```bash
clarinet console
```

## License

Please refer to the project repository for license information.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices when submitting pull requests.

## Support

For issues, questions, or contributions, please refer to the project repository.
