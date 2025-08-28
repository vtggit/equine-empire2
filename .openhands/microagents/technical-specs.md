# Equine Empire - Technical Specifications & API Documentation

## 1. System Requirements & Performance Specifications

### 1.1 Server Requirements

#### Production Environment
- **CPU**: 8+ cores (Intel Xeon or AMD EPYC equivalent), with auto-scaling based on load.
- **RAM**: 32GB minimum, 64GB recommended; monitor with tools like Prometheus.
- **Storage**: 1TB NVMe SSD (database), 500GB SSD (application); use RAID-1 for redundancy.
- **Network**: 1Gbps connection minimum; CDN integration for static assets.
- **OS**: Linux

#### Database Server
- **PostgreSQL 16+**: Primary database for game data; use read replicas for high-traffic queries.
- **Redis 7+**: Session storage and race simulation caching; cluster mode for high availability.
- **Connection Pool**: 100 concurrent connections minimum; use PgBouncer for pooling.
- **Backup**: Automated daily backups with 30-day retention; point-in-time recovery enabled.

#### Blockchain Infrastructure
- **Ethereum Node**: Geth or Infura for mainnet access; fallback to Alchemy for redundancy.
- **IPFS Node**: Pinata or Infura for metadata storage; multi-provider pinning for durability.
- **Gas Optimization**: Multi-sig wallet for contract interactions; dynamic gas pricing via Ethers.js.
- **Monitoring**: Alchemy/Etherscan API for transaction tracking; alert on failed txs.

### 1.2 Performance Targets

#### API Response Times
- **Horse Queries**: < 100ms (95th percentile); use caching for profiles.
- **Race Simulation**: < 2 seconds for full race; offload to worker queues for concurrency.
- **Database Writes**: < 50ms (average); batch updates where possible.
- **Blockchain Calls**: < 5 seconds (network dependent); cache metadata reads.

#### Scalability Targets
- **Concurrent Users**: 10,000+ simultaneous connections; use Kubernetes pods via Kubernetes.
- **Races per Hour**: 1,000+ simulations; use message queues (e.g., RabbitMQ) for peak loads.
- **Database Load**: 50,000+ transactions per minute; sharding on user_id.
- **WebSocket Connections**: 1,000+ live race viewers; use horizontal scaling.

### 1.3 Security Requirements

#### Authentication & Authorization
- **JWT Tokens**: 24-hour expiry with refresh mechanism; use RS256 signing for security.
- **Rate Limiting**: 100 requests/minute per IP, 1000/minute per authenticated user; use Redis for distributed limiting.
- **Input Validation**: Joi schemas for all endpoints; escape outputs to prevent XSS.
- **SQL Injection Prevention**: Parameterized queries only; use ORM like Sequelize.

#### Blockchain Security
- **Private Key Management**: AWS KMS or similar HSM; never store in env files.
- **Smart Contract Audits**: Third-party security review required (e.g., by Certik); version contracts.
- **Multi-signature Wallets**: For admin functions; require 2/3 approvals.
- **Gas Price Monitoring**: Prevent transaction spam with circuit breakers.

**Added: OWASP Compliance** - Follow top 10 guidelines; regular scans with tools like ZAP.

## 2. Complete API Documentation

**API Versioning**: All endpoints prefixed with /api/v1/; future-proof for v2.

**Global Headers**: Authorization: Bearer <JWT>; Content-Type: application/json.

### 2.1 Authentication Endpoints

#### POST /api/v1/auth/register
Register a new user account. (Note: KYC required for crypto features post-registration.)

**Request Body:**
```json
{
  "username": "string (3-20 chars, alphanumeric)",
  "email": "string (valid email)",
  "password": "string (8+ chars, mixed case + numbers)",
  "walletAddress": "string (optional, valid Ethereum address)"
}
```

**Response (201 Created):**
```json
{
  "user": {
    "id": 1,
    "username": "racingfan123",
    "email": "user@example.com",
    "walletAddress": "0x...",
    "creditsBalance": 1000,
    "createdAt": "2024-01-15T10:30:00Z"
  },
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIs...",
    "expiresIn": 86400
  }
}
```

#### POST /api/auth/login
Authenticate user and receive JWT tokens.

**Request Body:**
```json
{
  "username": "racingfan123",
  "password": "UserPassword123"
}
```

**Response (200 OK):**
```json
{
  "user": {
    "id": 1,
    "username": "racingfan123",
    "creditsBalance": 1500,
    "lastLogin": "2024-01-15T14:22:00Z"
  },
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIs...",
    "expiresIn": 86400
  }
}
```

### 2.2 Horse Management Endpoints

#### GET /api/horses
Retrieve user's horses with filtering and pagination.

**Query Parameters:**
```
- limit: number (default: 10, max: 50)
- offset: number (default: 0)
- running_style: 'Front-runner' | 'Stalker' | 'Mid-pack' | 'Closer'
- min_class_rating: number (1-100)
- max_class_rating: number (1-100)
- condition_min: number (0-100)
- nft_only: boolean
- sort_by: 'name' | 'class_rating' | 'win_percentage' | 'created_at'
- sort_order: 'asc' | 'desc'
```

**Response (200 OK):**
```json
{
  "horses": [
    {
      "id": 1,
      "name": "Thunder Strike",
      "speed": 85,
      "stamina": 78,
      "power": 82,
      "guts": 88,
      "intelligence": 75,
      "condition": 95,
      "running_style": "Front-runner",
      "class_rating": 87,
      "form_rating": 92,
      "experience_points": 1250,
      "preferred_distance_type": "Sprint",
      "owner_id": 1,
      "nft_token_id": "123",
      "total_races": 15,
      "total_wins": 8,
      "win_percentage": 53.33,
      "total_earnings": 45000,
      "last_race_date": "2024-01-10T16:00:00Z",
      "created_at": "2023-12-01T10:00:00Z",
      "evolution_traits": ["first_victory_glow", "speed_demon_flames"]
    }
  ],
  "pagination": {
    "total": 25,
    "limit": 10,
    "offset": 0,
    "hasNext": true,
    "hasPrevious": false
  }
}
```

#### GET /api/horses/:id
Retrieve detailed information about a specific horse.

**Response (200 OK):**
```json
{
  "horse": {
    "id": 1,
    "name": "Thunder Strike",
    "stats": {
      "speed": 85,
      "stamina": 78,
      "power": 82,
      "guts": 88,
      "intelligence": 75,
      "condition": 95
    },
    "running_style": "Front-runner",
    "class_rating": 87,
    "form_rating": 92,
    "preferred_distance_type": "Sprint",
    "nft_data": {
      "token_id": "123",
      "contract_address": "0x...",
      "metadata_uri": "ipfs://...",
      "evolution_traits": ["first_victory_glow", "speed_demon_flames"]
    },
    "performance": {
      "total_races": 15,
      "total_wins": 8,
      "win_percentage": 53.33,
      "avg_finish_position": 3.2,
      "avg_speed_figure": 98.5,
      "best_speed_figure": 115,
      "total_earnings": 45000,
      "class_progression": [
        {"date": "2023-12-01", "class": 65},
        {"date": "2024-01-01", "class": 87}
      ]
    },
    "breeding_info": {
      "sire_name": "Lightning Bolt",
      "dam_name": "Swift Wind",
      "generation": 2,
      "breeding_value": 89.5
    }
  }
}
```

#### POST /api/horses/:id/train
Schedule a training session for a horse.

**Request Body:**
```json
{
  "session_type": "Speed", // 'Speed' | 'Stamina' | 'Power' | 'Intelligence'
  "duration": 4, // hours (1-8)
  "intensity": 7, // 1-10 scale
  "focus_area": "acceleration" // optional specific focus
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "training_result": {
    "session_id": 456,
    "stat_improvements": {
      "speed": 2,
      "stamina": 1,
      "power": 0,
      "guts": 0,
      "intelligence": 0
    },
    "condition_change": -8,
    "experience_gained": 28,
    "estimated_completion": "2024-01-15T18:00:00Z",
    "cost": 150
  },
  "updated_horse": {
    "id": 1,
    "condition": 87,
    "experience_points": 1278,
    "training_status": "in_progress"
  }
}
```

#### POST /api/horses/breed
Breed two horses to create offspring.

**Request Body:**
```json
{
  "sire_id": 1,
  "dam_id": 2,
  "payment_signature": "0x...", // Blockchain transaction hash
  "breeding_options": {
    "genetic_enhancement": true, // Costs extra credits
    "stat_focus": "speed" // Optional stat to emphasize
  }
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "breeding_record": {
    "id": 789,
    "sire_id": 1,
    "dam_id": 2,
    "breeding_date": "2024-01-15T12:00:00Z",
    "gestation_period": 72, // hours
    "estimated_birth": "2024-01-18T12:00:00Z"
  },
  "predicted_offspring": {
    "estimated_stats": {
      "speed": "82-88",
      "stamina": "75-81",
      "power": "79-85"
    },
    "possible_traits": ["speed_heritage", "endurance_bloodline"],
    "breeding_cost": 500
  }
}
```

### 2.3 Race Management Endpoints

#### GET /api/races/available
List races available for entry.

**Query Parameters:**
```
- horse_id: number (optional, filters compatible races)
- distance_min: number (furlongs)
- distance_max: number (furlongs)  
- class_level: number (1-100)
- surface_type: 'Dirt' | 'Turf' | 'Synthetic'
- race_type: 'Maiden' | 'Allowance' | 'Stakes'
- entry_deadline: string (ISO date, races closing after this date)
```

**Response (200 OK):**
```json
{
  "available_races": [
    {
      "id": 101,
      "name": "Speedway Sprint Stakes",
      "distance_furlongs": 6.0,
      "race_type": "Stakes",
      "class_level": 85,
      "entry_fee": 1000,
      "max_entries": 12,
      "current_entries": 8,
      "entry_deadline": "2024-01-16T10:00:00Z",
      "post_time": "2024-01-16T14:00:00Z",
      "track": {
        "name": "Sunset Downs",
        "surface_type": "Dirt",
        "condition": "Fast",
        "weather": "Clear",
        "biases": {
          "speed_bias": 0.2,
          "closer_bias": -0.1,
          "rail_bias": 0.1
        }
      },
      "purse": {
        "total": 50000,
        "winner": 30000,
        "place": 10000,
        "show": 5000
      },
      "compatibility_score": 87, // If horse_id provided
      "expected_pace": "Fast",
      "field_analysis": {
        "front_runners": 3,
        "stalkers": 2,
        "closers": 3,
        "avg_class_rating": 82.5
      }
    }
  ],
  "total_available": 15
}
```

#### POST /api/races/:id/enter
Enter a horse in a specific race.

**Request Body:**
```json
{
  "horse_id": 1,
  "jockey_id": 5,
  "equipment": {
    "blinkers": true,
    "tongue_tie": false,
    "bandages": "front"
  },
  "instructions": {
    "bid_timing": "Mid-race", // 'Early' | 'Mid-race' | 'Stretch' | 'Automatic'
    "energy_conservation": 0.7, // 0.0-1.0 scale
    "aggressiveness": 0.6, // 0.0-1.0 scale
    "position_preference": "mid-pack", // 'rail' | 'mid-pack' | 'outside'
    "closing_style": "gradual" // 'gradual' | 'explosive'
  }
}
```

**Response (201 Created):**
```json
{
  "entry": {
    "id": 1001,
    "race_id": 101,
    "horse_id": 1,
    "jockey_id": 5,
    "post_position": 9, // Assigned randomly/fairly
    "morning_line_odds": 5.2, // Calculated from stats
    "weight_carried": 118, // lbs
    "entry_fee_paid": 1000,
    "entry_time": "2024-01-15T16:30:00Z"
  },
  "race_preview": {
    "compatibility_analysis": {
      "distance_fit": "Excellent",
      "surface_fit": "Good", 
      "pace_scenario": "Favorable",
      "competition_level": "Moderate"
    },
    "predicted_performance": {
      "estimated_finish": "2nd-4th",
      "speed_figure_projection": "95-105",
      "win_probability": 0.18
    }
  }
}
```

#### POST /api/races/:id/simulate
Run the race simulation (only available after entry deadline).

**Response (200 OK):**
```json
{
  "race_result": {
    "race_id": 101,
    "status": "completed",
    "start_time": "2024-01-16T14:00:00Z",
    "finish_time": "2024-01-16T14:01:12Z",
    "race_duration": 72.5, // seconds
    "track_record": false,
    "results": [
      {
        "finish_position": 1,
        "horse_id": 7,
        "horse_name": "Lightning Flash",
        "jockey_name": "A. Rodriguez",
        "post_position": 3,
        "final_time": 72.15,
        "speed_figure": 108,
        "final_energy": 0.12,
        "margins": "1¼",
        "running_positions": ["2nd", "2nd", "1st", "1st"], // By quarter
        "earnings": 30000,
        "comments": "Stalked pace, took over at top of stretch, drew clear"
      },
      {
        "finish_position": 2,
        "horse_id": 1,
        "horse_name": "Thunder Strike",
        "jockey_name": "M. Smith",
        "post_position": 9,
        "final_time": 72.35,
        "speed_figure": 104,
        "final_energy": 0.08,
        "margins": "½",
        "running_positions": ["5th", "4th", "2nd", "2nd"],
        "earnings": 10000,
        "comments": "Saved ground early, rallied strongly but couldn't catch winner"
      }
    ],
    "race_analytics": {
      "pace_analysis": {
        "first_quarter": 22.1, // seconds
        "half_mile": 45.8,
        "three_quarters": 58.2,
        "final_quarter": 24.3,
        "pace_rating": "Moderate"
      },
      "track_bias": {
        "rail_advantage": -0.5, // lengths
        "speed_bias": 0.3,
        "winning_styles": ["Stalker", "Closer"]
      }
    }
  },
  "replay_data": [
    {
      "tick": 0,
      "positions": [
        {"horse_id": 1, "x": 0, "y": 450, "energy": 1.0, "speed": 12.5},
        {"horse_id": 7, "x": 0, "y": 350, "energy": 1.0, "speed": 12.2}
      ],
      "commentary": "AND THEY'RE OFF! Thunder Strike breaks alertly from post 9..."
    }
  ]
}
```

### 2.4 NFT Integration Endpoints

#### POST /api/nft/mint
Convert a horse to an NFT.

**Request Body:**
```json
{
  "horse_id": 1,
  "wallet_address": "0x742d35Cc6635C0532925a3b8D6A19Bd5e1F2e0c1",
  "payment_transaction": "0x...", // ETH payment tx hash
  "mint_options": {
    "premium_artwork": true, // Costs extra
    "custom_name": false,
    "evolution_preview": true
  }
}
```

**Response (202 Accepted):**
```json
{
  "mint_request": {
    "id": "mint_123",
    "horse_id": 1,
    "status": "processing",
    "estimated_completion": "2024-01-15T17:45:00Z",
    "blockchain_network": "ethereum",
    "gas_estimate": "0.008 ETH"
  },
  "preview": {
    "token_metadata": {
      "name": "Thunder Strike #1",
      "description": "A champion sprinter with 8 wins in 15 starts...",
      "attributes": [
        {"trait_type": "Speed", "value": 85},
        {"trait_type": "Running Style", "value": "Front-runner"},
        {"trait_type": "Generation", "value": 2},
        {"trait_type": "Win Percentage", "value": 53.33}
      ],
      "evolution_traits": ["first_victory_glow", "speed_demon_flames"]
    }
  }
}
```

#### GET /api/nft/:token_id/metadata
Retrieve current NFT metadata.

**Response (200 OK):**
```json
{
  "metadata": {
    "name": "Thunder Strike #1",
    "description": "A legendary racehorse with evolving visual traits based on performance",
    "image": "ipfs://QmXxXxX.../thunder_strike_evolved.png",
    "external_url": "https://equineempire.game/horse/1",
    "attributes": [
      {"trait_type": "Speed", "value": 85},
      {"trait_type": "Stamina", "value": 78},
      {"trait_type": "Running Style", "value": "Front-runner"},
      {"trait_type": "Class Rating", "value": 87},
      {"trait_type": "Total Wins", "value": 8},
      {"trait_type": "Win Percentage", "value": 53.33},
      {"trait_type": "Generation", "value": 2},
      {"trait_type": "Evolution Level", "value": 3}
    ],
    "evolution_history": [
      {
        "trait": "first_victory_glow",
        "unlocked_date": "2023-12-15T14:20:00Z",
        "trigger": "First race victory"
      },
      {
        "trait": "speed_demon_flames",
        "unlocked_date": "2024-01-05T16:45:00Z", 
        "trigger": "Speed figure over 110"
      }
    ]
  },
  "blockchain_data": {
    "token_id": "123",
    "contract_address": "0x...",
    "owner": "0x742d35Cc6635C0532925a3b8D6A19Bd5e1F2e0c1",
    "minted_date": "2024-01-10T12:00:00Z",
    "last_transfer": "2024-01-10T12:00:00Z"
  }
}
```

### 2.5 Marketplace Endpoints

#### GET /api/marketplace/listings
Browse NFT horses for sale.

**Query Parameters:**
```
- min_price: number (ETH)
- max_price: number (ETH)
- running_style: string
- min_class_rating: number
- max_class_rating: number
- evolution_traits: string[] (comma-separated)
- sort_by: 'price' | 'class_rating' | 'win_percentage' | 'listed_date'
- sort_order: 'asc' | 'desc'
- limit: number (default: 20)
- offset: number
```

**Response (200 OK):**
```json
{
  "listings": [
    {
      "listing_id": "list_456",
      "token_id": "123",
      "horse_data": {
        "name": "Thunder Strike",
        "class_rating": 87,
        "win_percentage": 53.33,
        "total_wins": 8,
        "running_style": "Front-runner",
        "evolution_traits": ["first_victory_glow", "speed_demon_flames"]
      },
      "sale_info": {
        "price": "2.5 ETH",
        "seller": "0x...",
        "listed_date": "2024-01-14T10:00:00Z",
        "expires": "2024-02-13T10:00:00Z",
        "sale_type": "fixed_price" // or "auction"
      },
      "market_analysis": {
        "price_trend": "stable",
        "similar_sales": [
          {"price": "2.3 ETH", "date": "2024-01-10"},
          {"price": "2.7 ETH", "date": "2024-01-08"}
        ],
        "estimated_value": "2.2-2.8 ETH"
      }
    }
  ],
  "pagination": {
    "total": 156,
    "limit": 20,
    "offset": 0,
    "hasNext": true
  }
}
```

## 3. WebSocket Events

### 3.1 Live Race Updates

#### Connection
```javascript
const socket = io('/races');
socket.emit('join_race', { raceId: 101, userId: 123 });
```

#### Race Update Event
```json
{
  "event": "race_update",
  "data": {
    "race_id": 101,
    "tick": 450,
    "race_progress": 0.62, // 62% complete
    "positions": [
      {
        "position": 1,
        "horse_id": 7,
        "horse_name": "Lightning Flash",
        "distance_covered": 4.2, // furlongs
        "current_speed": 15.8, // mph
        "energy_remaining": 0.45,
        "lengths_ahead": 0
      }
    ],
    "commentary": "Lightning Flash takes the lead as they enter the final turn!",
    "race_events": [
      {
        "type": "bid_attempted",
        "horse_id": 1,
        "success": true,
        "energy_cost": 0.15
      }
    ]
  }
}
```

### 3.2 Training Progress Updates

```json
{
  "event": "training_progress",
  "data": {
    "horse_id": 1,
    "session_id": 456,
    "progress": 0.75, // 75% complete
    "current_improvements": {
      "speed": 1.8,
      "stamina": 0.5
    },
    "estimated_completion": "2024-01-15T17:30:00Z"
  }
}
```

## 4. Error Handling

### 4.1 Standard Error Response Format

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid input parameters",
    "details": [
      {
        "field": "horse_id",
        "message": "Horse ID must be a positive integer",
        "value": "invalid"
      }
    ],
    "request_id": "req_123456",
    "timestamp": "2024-01-15T10:30:00Z"
  }
}
```

### 4.2 Common Error Codes

- `AUTHENTICATION_REQUIRED` (401): Valid JWT token required
- `INSUFFICIENT_PERMISSIONS` (403): User lacks required permissions  
- `RESOURCE_NOT_FOUND` (404): Requested resource doesn't exist
- `VALIDATION_ERROR` (400): Input validation failed
- `BUSINESS_RULE_VIOLATION` (400): Game rule violation (e.g., horse too tired)
- `RATE_LIMIT_EXCEEDED` (429): Too many requests
- `BLOCKCHAIN_ERROR` (503): Blockchain network issues
- `INTERNAL_ERROR` (500): Unexpected server error

This comprehensive technical specification provides all the details needed for implementing the complete Equine Empire system, including performance requirements, detailed API documentation, and WebSocket event specifications for real-time features.