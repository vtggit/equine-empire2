

# Application Architecture

## Overview
The application follows a microservices architecture with the following components:

1. **Backend API**: Handles RESTful API requests using Express.
2. **Database**: PostgreSQL for data storage.
3. **Blockchain**: Ethereum for NFTs and smart contracts.
4. **IPFS**: For storing NFT metadata off-chain.

## Data Flow
1. User requests an API endpoint.
2. Backend processes the request and interacts with the database.
3. For NFT-related operations, it interacts with the blockchain.
4. Metadata is stored on IPFS and linked to the blockchain.

## Diagram
```
User → [API Gateway] → [Backend] → [Database]
                     ↓
                   [Blockchain]
                     ↓
                   [IPFS]
```

