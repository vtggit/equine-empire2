# Equine Empire - Detailed Design Document

## 1. Game Engine Design

### 1.1 Race Simulation Engine

#### Core Simulation Loop
```typescript
class RaceEngine {
  private readonly TICKS_PER_FURLONG = 100;
  private readonly BASE_ENERGY_DRAIN = 0.05;
  
  public async simulateRace(race: Race, entries: RaceEntry[]): Promise<RaceResult> {
    // Initialize race state
    const raceState = this.initializeRace(race, entries);
    const totalTicks = race.distance_furlongs * this.TICKS_PER_FURLONG;
    
    // Main simulation loop
    for (let tick = 0; tick < totalTicks; tick++) {
      await this.processTick(raceState, tick);
      this.updatePositions(raceState);
      this.checkForBids(raceState, tick);
      this.applyInteractions(raceState);
      this.logPositions(raceState, tick); // For replay system
    }
    
    return this.finalizeRace(raceState);
  }

  private processTick(raceState: RaceState, tick: number): void {
    raceState.horses.forEach(horse => {
      // Calculate current speed
      const baseSpeed = this.calculateBaseSpeed(horse, raceState.race);
      const energyModifier = this.getEnergyModifier(horse);
      const positionModifier = this.getPositionModifier(horse, raceState);
      
      horse.currentSpeed = baseSpeed * energyModifier * positionModifier;
      
      // Apply energy drain
      const energyDrain = this.calculateEnergyDrain(horse, raceState, tick);
      horse.energy = Math.max(0, horse.energy - energyDrain);
      
      // Update distance covered
      horse.distanceCovered += horse.currentSpeed * this.TICK_DURATION;
    });
  }
}
```

#### Energy System Implementation
```typescript
class EnergySystem {
  public calculateEnergyDrain(
    horse: HorseInRace, 
    raceState: RaceState, 
    tick: number
  ): number {
    const baseDrain = this.BASE_ENERGY_DRAIN;
    const styleDrain = this.getStyleBasedDrain(horse.running_style, tick, raceState.totalTicks);
    const pacePressure = this.calculatePacePressure(horse, raceState);
    const positionDrain = this.getPositionDrain(horse, raceState);
    const weightPenalty = this.getWeightPenalty(horse.weight_carried);
    
    return baseDrain * (1 + styleDrain + pacePressure + positionDrain + weightPenalty);
  }

  private getStyleBasedDrain(style: RunningStyle, tick: number, totalTicks: number): number {
    const raceProgress = tick / totalTicks;
    
    switch (style) {
      case 'Front-runner':
        return 0.3 * Math.pow(raceProgress, 1.2); // Higher drain as race progresses
      case 'Stalker':
        return 0.1 * Math.sin(raceProgress * Math.PI); // Peak drain mid-race
      case 'Mid-pack':
        return 0.05; // Consistent moderate drain
      case 'Closer':
        return -0.2 * (1 - raceProgress) + 0.4 * Math.pow(raceProgress, 3); // Low early, high late
    }
  }

  private calculatePacePressure(horse: HorseInRace, raceState: RaceState): number {
    const nearbyHorses = this.getNearbyHorses(horse, raceState.horses, 2.0); // Within 2 lengths
    const frontRunners = nearbyHorses.filter(h => h.running_style === 'Front-runner').length;
    const avgSpeed = nearbyHorses.reduce((sum, h) => sum + h.currentSpeed, 0) / nearbyHorses.length;
    
    // More front-runners create pace pressure
    const stylePressure = frontRunners * 0.1;
    const speedPressure = Math.max(0, (avgSpeed - horse.currentSpeed) * 0.05);
    
    return stylePressure + speedPressure;
  }
}
```

#### Stat Synergy System
```typescript
class StatSynergyCalculator {
  public calculateSynergies(horse: Horse): StatModifiers {
    const synergies = new StatModifiers();
    
    // Intelligence + Guts = Better traffic navigation
    if (horse.intelligence >= 80 && horse.guts >= 80) {
      synergies.trafficPenaltyReduction = 0.25; // 25% less penalty from traffic
      synergies.bidEfficiency = 1.15; // 15% more effective bids
    }
    
    // Speed + Power = Better acceleration from standing
    if (horse.speed >= 75 && horse.power >= 75) {
      synergies.accelerationBonus = 1.2; // 20% faster acceleration
      synergies.breakaway = 0.1; // 10% chance to break away cleanly
    }
    
    // Stamina + Condition = Superior energy conservation
    if (horse.stamina >= 85 && horse.condition >= 90) {
      synergies.energyConservation = 0.85; // 15% less energy drain
      synergies.lateRaceBonus = 1.1; // 10% speed bonus in final quarter
    }
    
    // Power + Guts = Better in traffic
    if (horse.power >= 80 && horse.guts >= 75) {
      synergies.trafficAdvantage = 1.05; // 5% speed bonus in traffic
      synergies.pushThroughAbility = 0.3; // Better chance to push through gaps
    }
    
    return synergies;
  }
}
```

### 1.2 Breeding System Design

#### Genetic Inheritance Algorithm
```typescript
class BreedingSystem {
  public breedHorses(sire: Horse, dam: Horse): Horse {
    const offspring = new Horse();
    
    // Base stat inheritance (average with slight variation)
    offspring.speed = this.inheritStat(sire.speed, dam.speed, 'speed');
    offspring.stamina = this.inheritStat(sire.stamina, dam.stamina, 'stamina');
    offspring.power = this.inheritStat(sire.power, dam.power, 'power');
    offspring.guts = this.inheritStat(sire.guts, dam.guts, 'guts');
    offspring.intelligence = this.inheritStat(sire.intelligence, dam.intelligence, 'intelligence');
    
    // Running style inheritance with bias
    offspring.running_style = this.inheritRunningStyle(sire, dam);
    
    // Distance preference inheritance
    offspring.preferred_distance_type = this.inheritDistancePreference(sire, dam);
    
    // Apply genetic bonuses for compatible breeding
    this.applyBreedingBonuses(offspring, sire, dam);
    
    // Ensure all stats are within bounds [1-100]
    this.normalizeStats(offspring);
    
    return offspring;
  }

  private inheritStat(sireStat: number, damStat: number, statType: string): number {
    const average = (sireStat + damStat) / 2;
    const variation = this.getStatVariation(statType);
    const inherited = average + (this.deterministicRandom() - 0.5) * variation;
    
    return Math.max(1, Math.min(100, Math.round(inherited)));
  }

  private applyBreedingBonuses(offspring: Horse, sire: Horse, dam: Horse): void {
    // Speed x Speed breeding bonus
    if (sire.speed >= 90 && dam.speed >= 90) {
      offspring.speed = Math.min(100, offspring.speed + 3);
    }
    
    // Stamina x Stamina breeding bonus
    if (sire.stamina >= 90 && dam.stamina >= 90) {
      offspring.stamina = Math.min(100, offspring.stamina + 3);
    }
    
    // Complementary style bonus (Front-runner x Closer = versatile mid-pack)
    if ((sire.running_style === 'Front-runner' && dam.running_style === 'Closer') ||
        (sire.running_style === 'Closer' && dam.running_style === 'Front-runner')) {
      offspring.intelligence = Math.min(100, offspring.intelligence + 5);
      offspring.running_style = 'Mid-pack';
    }
    
    // Champion bloodline bonus (both parents have high class_rating)
    if (sire.class_rating >= 95 && dam.class_rating >= 95) {
      const bonus = 2;
      offspring.speed = Math.min(100, offspring.speed + bonus);
      offspring.guts = Math.min(100, offspring.guts + bonus);
    }
  }
}
```

### 1.3 Training System Design

#### Training Session Logic
```typescript
class TrainingSystem {
  public conductTrainingSession(horse: Horse, session: TrainingSession): TrainingResult {
    const result = new TrainingResult();
    
    // Check if horse can train (condition requirements)
    if (horse.condition < 70) {
      result.success = false;
      result.message = "Horse is too tired to train effectively";
      return result;
    }
    
    // Calculate stat improvements based on training type
    const improvements = this.calculateStatImprovements(horse, session);
    
    // Apply improvements with diminishing returns
    this.applyStatImprovements(horse, improvements);
    
    // Reduce condition based on training intensity
    const conditionLoss = this.calculateConditionLoss(session);
    horse.condition = Math.max(50, horse.condition - conditionLoss);
    
    // Gain experience points
    horse.experience_points += session.duration * session.intensity;
    
    // Update training history for analysis
    this.recordTrainingSession(horse, session, improvements);
    
    return result;
  }

  private calculateStatImprovements(horse: Horse, session: TrainingSession): StatImprovements {
    const improvements = new StatImprovements();
    const baseImprovement = session.duration * session.intensity * 0.1;
    
    switch (session.focus) {
      case 'Speed':
        improvements.speed = this.applyDiminishingReturns(horse.speed, baseImprovement * 1.2);
        improvements.stamina = baseImprovement * 0.3; // Secondary benefit
        break;
      case 'Stamina':
        improvements.stamina = this.applyDiminishingReturns(horse.stamina, baseImprovement * 1.2);
        improvements.condition += 5; // Stamina training improves overall fitness
        break;
      case 'Power':
        improvements.power = this.applyDiminishingReturns(horse.power, baseImprovement * 1.1);
        improvements.speed = baseImprovement * 0.4;
        break;
      case 'Intelligence':
        improvements.intelligence = this.applyDiminishingReturns(horse.intelligence, baseImprovement);
        improvements.guts = baseImprovement * 0.2;
        break;
    }
    
    return improvements;
  }

  private applyDiminishingReturns(currentStat: number, baseImprovement: number): number {
    // Higher stats improve more slowly
    const diminishingFactor = Math.max(0.1, 1 - (currentStat / 120));
    return baseImprovement * diminishingFactor;
  }
}
```

## 2. NFT Integration Design

### 2.1 Smart Contract Architecture

#### NFT Horse Contract
```solidity
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract EquineEmpireNFT is ERC721URIStorage, Ownable, ReentrancyGuard {
    uint256 private _tokenIdCounter;
    uint256 public constant MINT_PRICE = 0.01 ether; // Fixed minting price
    
    struct HorseMetadata {
        uint256 horseId;
        uint256 speed;
        uint256 stamina;
        uint256 power;
        uint256 guts;
        uint256 intelligence;
        uint256 wins;
        uint256 races;
        string[] evolutionTraits;
        uint256 lastEvolution;
    }
    
    mapping(uint256 => HorseMetadata) public horseMetadata;
    mapping(uint256 => bool) public minted; // Track which game horses are minted
    
    event HorseMinted(uint256 indexed tokenId, uint256 indexed gameHorseId, address owner);
    event HorseEvolved(uint256 indexed tokenId, string newTrait);
    
    constructor() ERC721("Equine Empire Horse", "EEH") {}
    
    function mintHorse(
        address to,
        uint256 gameHorseId,
        string memory tokenURI,
        HorseMetadata memory metadata
    ) external payable nonReentrant {
        require(msg.value >= MINT_PRICE, "Insufficient payment");
        require(!minted[gameHorseId], "Horse already minted");
        require(metadata.speed > 0 && metadata.speed <= 100, "Invalid stats");
        
        uint256 tokenId = _tokenIdCounter;
        _tokenIdCounter++;
        
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, tokenURI);
        
        horseMetadata[tokenId] = metadata;
        minted[gameHorseId] = true;
        
        emit HorseMinted(tokenId, gameHorseId, to);
    }
    
    function evolveHorse(
        uint256 tokenId,
        string memory newTrait,
        string memory newTokenURI
    ) external onlyOwner {
        require(_exists(tokenId), "Horse does not exist");
        require(
            block.timestamp >= horseMetadata[tokenId].lastEvolution + 1 days,
            "Evolution cooldown active"
        );
        
        horseMetadata[tokenId].evolutionTraits.push(newTrait);
        horseMetadata[tokenId].lastEvolution = block.timestamp;
        _setTokenURI(tokenId, newTokenURI);
        
        emit HorseEvolved(tokenId, newTrait);
    }
    
    function updateRaceStats(uint256 tokenId, bool won) external onlyOwner {
        require(_exists(tokenId), "Horse does not exist");
        
        horseMetadata[tokenId].races++;
        if (won) {
            horseMetadata[tokenId].wins++;
        }
    }
}
```

#### Breeding Contract
```solidity
contract BreedingContract is Ownable, ReentrancyGuard {
    EquineEmpireNFT public horseContract;
    uint256 public constant BREEDING_FEE = 0.005 ether;
    
    mapping(uint256 => uint256) public breedingCooldown;
    mapping(bytes32 => bool) public breedingPairs; // Track unique breeding combinations
    
    event OffspringCreated(uint256 indexed sire, uint256 indexed dam, uint256 indexed offspring);
    
    function breedHorses(uint256 sireId, uint256 damId) external payable nonReentrant {
        require(msg.value >= BREEDING_FEE, "Insufficient breeding fee");
        require(horseContract.ownerOf(sireId) == msg.sender, "Not owner of sire");
        require(horseContract.ownerOf(damId) == msg.sender, "Not owner of dam");
        require(canBreed(sireId) && canBreed(damId), "Horses on breeding cooldown");
        
        bytes32 pairHash = keccak256(abi.encodePacked(sireId, damId));
        require(!breedingPairs[pairHash], "Horses already bred together");
        
        // Set breeding cooldown (30 days)
        breedingCooldown[sireId] = block.timestamp + 30 days;
        breedingCooldown[damId] = block.timestamp + 30 days;
        breedingPairs[pairHash] = true;
        
        // Call off-chain breeding calculation service
        // This emits an event that the backend listens for
        emit BreedingRequested(sireId, damId, msg.sender);
    }
    
    function canBreed(uint256 tokenId) public view returns (bool) {
        return block.timestamp >= breedingCooldown[tokenId];
    }
}
```

### 2.2 Metadata Evolution System

#### Visual Trait Generation
```typescript
class NFTEvolutionService {
  public async evolveHorseVisuals(horse: Horse, raceResult: RaceResult): Promise<string[]> {
    const newTraits: string[] = [];
    
    // Win-based evolutions
    if (raceResult.finish_position === 1) {
      const winCount = await this.getWinCount(horse.id);
      
      if (winCount === 1) {
        newTraits.push('first_victory_glow');
      } else if (winCount === 5) {
        newTraits.push('champion_aura');
      } else if (winCount === 10) {
        newTraits.push('legend_crown');
      }
    }
    
    // Performance-based evolutions
    if (raceResult.speed_figure >= 110) {
      newTraits.push('speed_demon_flames');
    }
    
    if (raceResult.final_energy_remaining >= 0.8) {
      newTraits.push('endurance_spirit');
    }
    
    // Style-based evolutions
    if (horse.running_style === 'Closer' && raceResult.position_changes > 5) {
      newTraits.push('comeback_lightning');
    }
    
    // Class-based evolutions
    if (horse.class_rating >= 95) {
      newTraits.push('elite_shimmer');
    }
    
    return newTraits;
  }

  public generateMetadataJSON(horse: Horse, traits: string[]): NFTMetadata {
    return {
      name: horse.name,
      description: `A legendary racehorse with ${horse.wins} wins in ${horse.races} races`,
      image: this.generateImageURL(horse, traits),
      attributes: [
        { trait_type: 'Speed', value: horse.speed },
        { trait_type: 'Stamina', value: horse.stamina },
        { trait_type: 'Power', value: horse.power },
        { trait_type: 'Guts', value: horse.guts },
        { trait_type: 'Intelligence', value: horse.intelligence },
        { trait_type: 'Running Style', value: horse.running_style },
        { trait_type: 'Class Rating', value: horse.class_rating },
        { trait_type: 'Wins', value: horse.wins },
        { trait_type: 'Win Percentage', value: horse.win_percentage },
        ...traits.map(trait => ({ trait_type: 'Evolution', value: trait }))
      ]
    };
  }
}
```

## 3. User Interface Design

### 3.1 Race Visualization System

#### Real-time Race Display
```typescript
class RaceVisualizationEngine {
  private canvas: HTMLCanvasElement;
  private context: CanvasRenderingContext2D;
  private horses: HorseSprite[] = [];
  private track: TrackRenderer;
  private camera: Camera;
  
  constructor(canvasElement: HTMLCanvasElement) {
    this.canvas = canvasElement;
    this.context = canvasElement.getContext('2d')!;
    this.track = new TrackRenderer(this.context);
    this.camera = new Camera();
  }

  public renderRaceFrame(raceState: RaceState, tick: number): void {
    // Clear canvas
    this.context.clearRect(0, 0, this.canvas.width, this.canvas.height);
    
    // Update camera to follow leaders
    this.updateCamera(raceState);
    
    // Draw track background
    this.track.render(this.camera);
    
    // Draw horses
    this.renderHorses(raceState);
    
    // Draw UI elements
    this.renderRaceInfo(raceState, tick);
    this.renderLeaderboard(raceState);
    this.renderEnergyBars(raceState);
  }

  private renderHorses(raceState: RaceState): void {
    raceState.horses
      .sort((a, b) => b.distanceCovered - a.distanceCovered)
      .forEach((horse, index) => {
        const sprite = this.getHorseSprite(horse);
        const position = this.calculateScreenPosition(horse, raceState);
        
        // Apply running animation based on speed
        sprite.setAnimation(this.getRunningAnimation(horse));
        sprite.render(this.context, position.x, position.y);
        
        // Render jockey silks
        this.renderJockeySilks(horse, position);
        
        // Render position number
        this.renderPositionNumber(index + 1, position);
      });
  }

  private calculateScreenPosition(horse: HorseInRace, raceState: RaceState): Position {
    const trackWidth = 800;
    const laneWidth = trackWidth / raceState.horses.length;
    const raceProgress = horse.distanceCovered / raceState.race.distance_furlongs;
    
    return {
      x: raceProgress * this.canvas.width + this.camera.offsetX,
      y: horse.lane * laneWidth + this.camera.offsetY
    };
  }
}

class HorseSprite {
  private animations: Map<string, Animation> = new Map();
  private currentAnimation: string = 'gallop';
  private frame: number = 0;
  
  constructor(private horse: Horse) {
    this.loadAnimations();
  }

  public render(context: CanvasRenderingContext2D, x: number, y: number): void {
    const animation = this.animations.get(this.currentAnimation);
    if (animation) {
      const frameData = animation.getFrame(this.frame);
      context.drawImage(frameData.image, x - 32, y - 24, 64, 48);
      
      // Apply visual effects based on horse stats and NFT traits
      this.applyVisualEffects(context, x, y);
    }
    this.frame++;
  }

  private applyVisualEffects(context: CanvasRenderingContext2D, x: number, y: number): void {
    // Speed demon flames
    if (this.horse.nftTraits?.includes('speed_demon_flames')) {
      this.renderFlameEffect(context, x, y);
    }
    
    // Champion aura
    if (this.horse.nftTraits?.includes('champion_aura')) {
      this.renderAuraEffect(context, x, y);
    }
    
    // Endurance spirit
    if (this.horse.nftTraits?.includes('endurance_spirit')) {
      this.renderSpiritEffect(context, x, y);
    }
  }
}
```

### 3.2 Dashboard Interface Design

#### Horse Management Dashboard
```typescript
interface HorseManagementProps {
  horses: Horse[];
  selectedHorse?: Horse;
  onHorseSelect: (horse: Horse) => void;
  onTrainingSchedule: (horse: Horse, session: TrainingSession) => void;
}

const HorseManagementDashboard: React.FC<HorseManagementProps> = ({
  horses,
  selectedHorse,
  onHorseSelect,
  onTrainingSchedule
}) => {
  return (
    <div className="dashboard-container">
      <div className="stable-overview">
        <h2>Your Stable</h2>
        <div className="horse-grid">
          {horses.map(horse => (
            <HorseCard
              key={horse.id}
              horse={horse}
              onClick={() => onHorseSelect(horse)}
              isSelected={selectedHorse?.id === horse.id}
            />
          ))}
        </div>
      </div>
      
      {selectedHorse && (
        <div className="horse-details">
          <HorseProfile horse={selectedHorse} />
          <TrainingInterface
            horse={selectedHorse}
            onScheduleTraining={onTrainingSchedule}
          />
          <PerformanceAnalytics horse={selectedHorse} />
        </div>
      )}
    </div>
  );
};

const HorseCard: React.FC<{
  horse: Horse;
  onClick: () => void;
  isSelected: boolean;
}> = ({ horse, onClick, isSelected }) => {
  return (
    <div 
      className={`horse-card ${isSelected ? 'selected' : ''}`}
      onClick={onClick}
    >
      <div className="horse-image">
        <HorseAvatar horse={horse} size="medium" />
        {horse.nft_token_id && <NFTBadge />}
      </div>
      
      <div className="horse-info">
        <h3>{horse.name}</h3>
        <div className="stats-preview">
          <StatBar label="SPD" value={horse.speed} max={100} />
          <StatBar label="STA" value={horse.stamina} max={100} />
          <StatBar label="PWR" value={horse.power} max={100} />
        </div>
        
        <div className="condition-bar">
          <ConditionIndicator condition={horse.condition} />
        </div>
        
        <div className="horse-meta">
          <span className="running-style">{horse.running_style}</span>
          <span className="class-rating">Class: {horse.class_rating}</span>
        </div>
      </div>
    </div>
  );
};
```

#### Race Planning Interface
```typescript
const RacePlanningInterface: React.FC<{
  availableRaces: Race[];
  selectedHorse: Horse;
  onRaceEntry: (race: Race, instructions: JockeyInstructions) => void;
}> = ({ availableRaces, selectedHorse, onRaceEntry }) => {
  const [selectedRace, setSelectedRace] = useState<Race | null>(null);
  const [instructions, setInstructions] = useState<JockeyInstructions>({
    bidTiming: 'Mid-race',
    energyConservation: 0.7,
    aggressiveness: 0.5
  });

  const getRaceCompatibility = (race: Race): number => {
    let score = 50; // Base compatibility
    
    // Distance preference matching
    if (race.distance_furlongs <= 7 && selectedHorse.preferred_distance_type === 'Sprint') {
      score += 20;
    } else if (race.distance_furlongs >= 9 && selectedHorse.preferred_distance_type === 'Route') {
      score += 20;
    }
    
    // Surface preference
    if (race.track.surface_type === 'Turf' && selectedHorse.stamina >= 80) {
      score += 10;
    }
    
    // Class level matching
    const classDiff = Math.abs(race.class_level - selectedHorse.class_rating);
    score -= classDiff * 2;
    
    return Math.max(0, Math.min(100, score));
  };

  return (
    <div className="race-planning">
      <div className="race-selection">
        <h3>Available Races</h3>
        {availableRaces.map(race => (
          <RaceCard
            key={race.id}
            race={race}
            compatibility={getRaceCompatibility(race)}
            onClick={() => setSelectedRace(race)}
            isSelected={selectedRace?.id === race.id}
          />
        ))}
      </div>
      
      {selectedRace && (
        <div className="strategy-configuration">
          <h4>Race Strategy</h4>
          
          <div className="instruction-controls">
            <div className="control-group">
              <label>Bid Timing</label>
              <select 
                value={instructions.bidTiming}
                onChange={(e) => setInstructions(prev => ({
                  ...prev,
                  bidTiming: e.target.value as BidTiming
                }))}
              >
                <option value="Early">Early (First Quarter)</option>
                <option value="Mid-race">Mid-race (Second Quarter)</option>
                <option value="Stretch">Stretch Run</option>
                <option value="Automatic">Automatic (AI Decides)</option>
              </select>
            </div>
            
            <div className="control-group">
              <label>Energy Conservation: {(instructions.energyConservation * 100).toFixed(0)}%</label>
              <input
                type="range"
                min="0.3"
                max="1.0"
                step="0.1"
                value={instructions.energyConservation}
                onChange={(e) => setInstructions(prev => ({
                  ...prev,
                  energyConservation: parseFloat(e.target.value)
                }))}
              />
            </div>
            
            <div className="control-group">
              <label>Aggressiveness: {(instructions.aggressiveness * 100).toFixed(0)}%</label>
              <input
                type="range"
                min="0.0"
                max="1.0"
                step="0.1"
                value={instructions.aggressiveness}
                onChange={(e) => setInstructions(prev => ({
                  ...prev,
                  aggressiveness: parseFloat(e.target.value)
                }))}
              />
            </div>
          </div>
          
          <div className="strategy-preview">
            <h5>Strategy Impact</h5>
            <StrategyAnalysis 
              horse={selectedHorse}
              race={selectedRace}
              instructions={instructions}
            />
          </div>
          
          <button
            className="enter-race-btn"
            onClick={() => onRaceEntry(selectedRace, instructions)}
          >
            Enter Race
          </button>
        </div>
      )}
    </div>
  );
};
```

## 4. API Design

### 4.1 RESTful API Structure

#### Horse Management Endpoints
```typescript
// GET /api/horses - List user's horses
interface GetHorsesResponse {
  horses: Horse[];
  totalCount: number;
  pagination: {
    page: number;
    limit: number;
    hasNext: boolean;
  };
}

// POST /api/horses/:id/train - Schedule training session
interface TrainingRequest {
  sessionType: 'Speed' | 'Stamina' | 'Power' | 'Intelligence';
  duration: number; // in hours
  intensity: number; // 1-10
}

// POST /api/horses/breed - Breed two horses
interface BreedingRequest {
  sireId: number;
  damId: number;
  paymentSignature: string; // Blockchain transaction signature
}

// GET /api/horses/:id/performance - Get detailed performance analytics
interface PerformanceResponse {
  horse: Horse;
  raceHistory: RaceResult[];
  statistics: {
    avgFinishPosition: number;
    avgSpeedFigure: number;
    winPercentage: number;
    earningsTotal: number;
    classProgression: ClassLevel[];
  };
  comparisons: {
    peerAverage: number;
    classAverage: number;
    ranking: number;
  };
}
```

#### Race Management Endpoints
```typescript
// GET /api/races/available - List available races for entry
interface AvailableRacesRequest {
  horseId?: number;
  distanceMin?: number;
  distanceMax?: number;
  classLevel?: number;
  surfaceType?: string;
}

// POST /api/races/:id/enter - Enter horse in race
interface RaceEntryRequest {
  horseId: number;
  jockeyId: number;
  instructions: JockeyInstructions;
  equipment: Equipment;
}

// GET /api/races/:id/simulate - Run race simulation
interface SimulationResponse {
  raceId: number;
  results: RaceResult[];
  replayData: TickData[];
  statistics: RaceStatistics;
  commentary: CommentaryEvent[];
}

// WebSocket /api/races/:id/live - Live race updates
interface LiveRaceUpdate {
  tick: number;
  positions: HorsePosition[];
  energy: HorseEnergy[];
  events: RaceEvent[];
  commentary: string;
}
```

#### NFT Integration Endpoints
```typescript
// POST /api/nft/mint - Mint horse as NFT
interface MintRequest {
  horseId: number;
  walletAddress: string;
  transactionSignature: string;
}

// GET /api/nft/:tokenId/metadata - Get NFT metadata
interface NFTMetadataResponse {
  tokenId: string;
  horseId: number;
  metadata: {
    name: string;
    description: string;
    image: string;
    attributes: NFTAttribute[];
    evolutionHistory: EvolutionEvent[];
  };
}

// POST /api/nft/:tokenId/evolve - Trigger evolution update
interface EvolveRequest {
  tokenId: string;
  newTraits: string[];
  metadataURI: string;
}
```

### 4.2 GraphQL Schema Design

```graphql
type Horse {
  id: ID!
  name: String!
  speed: Int!
  stamina: Int!
  power: Int!
  guts: Int!
  intelligence: Int!
  condition: Int!
  runningStyle: RunningStyle!
  classRating: Int!
  formRating: Int!
  experiencePoints: Int!
  preferredDistanceType: DistanceType!
  owner: User!
  nftTokenId: String
  
  # Computed fields
  winPercentage: Float!
  avgFinishPosition: Float!
  totalEarnings: Int!
  
  # Relations
  raceResults: [RaceResult!]!
  trainingHistory: [TrainingSession!]!
  breedingRecords: [BreedingRecord!]!
}

type Race {
  id: ID!
  name: String!
  distanceFurlongs: Float!
  raceType: RaceType!
  weatherCondition: WeatherCondition!
  trackCondition: TrackCondition!
  expectedPace: Float!
  classLevel: Int!
  track: Track!
  
  # Entry management
  entries: [RaceEntry!]!
  maxEntries: Int!
  isEntryOpen: Boolean!
  
  # Results (if race completed)
  results: [RaceResult!]!
  replayData: [TickData!]!
}

type Query {
  # Horse queries
  horse(id: ID!): Horse
  horses(
    ownerId: ID
    classRating: IntFilter
    runningStyle: RunningStyle
    limit: Int = 10
    offset: Int = 0
  ): [Horse!]!
  
  # Race queries
  availableRaces(
    forHorse: ID
    distanceRange: FloatRange
    classLevel: Int
  ): [Race!]!
  
  raceResults(
    horseId: ID
    raceType: RaceType
    dateRange: DateRange
  ): [RaceResult!]!
  
  # Analytics queries
  horsePerformanceAnalytics(horseId: ID!): PerformanceAnalytics!
  leaderboards(
    category: LeaderboardCategory!
    timeFrame: TimeFrame!
    limit: Int = 10
  ): [LeaderboardEntry!]!
}

type Mutation {
  # Horse management
  trainHorse(
    horseId: ID!
    sessionType: TrainingType!
    duration: Int!
    intensity: Int!
  ): TrainingResult!
  
  breedHorses(
    sireId: ID!
    damId: ID!
    paymentProof: String!
  ): BreedingResult!
  
  # Race management
  enterRace(
    raceId: ID!
    horseId: ID!
    jockeyId: ID!
    instructions: JockeyInstructionsInput!
  ): RaceEntry!
  
  simulateRace(raceId: ID!): SimulationResult!
  
  # NFT operations
  mintHorseNFT(
    horseId: ID!
    walletAddress: String!
    transactionHash: String!
  ): NFTMintResult!
}

type Subscription {
  # Real-time race updates
  liveRaceUpdates(raceId: ID!): LiveRaceUpdate!
  
  # Training progress
  trainingProgress(horseId: ID!): TrainingProgress!
  
  # Marketplace updates
  marketplaceActivity: MarketplaceEvent!
}
```

## 5. Database Design Details

### 5.1 Optimized Table Structures

#### Enhanced Horse Table with Indexing
```sql
CREATE TABLE horses (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    speed INTEGER NOT NULL CHECK (speed BETWEEN 1 AND 100),
    stamina INTEGER NOT NULL CHECK (stamina BETWEEN 1 AND 100),
    power INTEGER NOT NULL CHECK (power BETWEEN 1 AND 100),
    guts INTEGER NOT NULL CHECK (guts BETWEEN 1 AND 100),
    intelligence INTEGER NOT NULL CHECK (intelligence BETWEEN 1 AND 100),
    condition INTEGER NOT NULL DEFAULT 100 CHECK (condition BETWEEN 0 AND 100),
    running_style running_style_enum NOT NULL,
    class_rating INTEGER NOT NULL DEFAULT 50,
    form_rating INTEGER NOT NULL DEFAULT 50,
    experience_points BIGINT NOT NULL DEFAULT 0,
    preferred_distance_type distance_type_enum NOT NULL,
    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    nft_token_id VARCHAR(255) UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Performance tracking columns
    total_races INTEGER NOT NULL DEFAULT 0,
    total_wins INTEGER NOT NULL DEFAULT 0,
    total_earnings BIGINT NOT NULL DEFAULT 0,
    last_race_date TIMESTAMP WITH TIME ZONE,
    
    -- Breeding information
    sire_id INTEGER REFERENCES horses(id),
    dam_id INTEGER REFERENCES horses(id),
    generation INTEGER NOT NULL DEFAULT 1,
    
    -- Training state
    last_training_date TIMESTAMP WITH TIME ZONE,
    training_fatigue INTEGER NOT NULL DEFAULT 0 CHECK (training_fatigue BETWEEN 0 AND 100),
    
    -- NFT evolution tracking
    evolution_level INTEGER NOT NULL DEFAULT 0,
    last_evolution_date TIMESTAMP WITH TIME ZONE
);

-- Optimized indexes
CREATE INDEX idx_horses_owner ON horses(owner_id);
CREATE INDEX idx_horses_class_rating ON horses(class_rating);
CREATE INDEX idx_horses_running_style ON horses(running_style);
CREATE INDEX idx_horses_nft_token ON horses(nft_token_id) WHERE nft_token_id IS NOT NULL;
CREATE INDEX idx_horses_performance ON horses(total_wins, total_races);
CREATE INDEX idx_horses_breeding ON horses(sire_id, dam_id) WHERE sire_id IS NOT NULL;
CREATE INDEX idx_horses_active ON horses(condition, training_fatigue) WHERE condition > 70;

-- Composite indexes for common queries
CREATE INDEX idx_horses_owner_class ON horses(owner_id, class_rating);
CREATE INDEX idx_horses_style_distance ON horses(running_style, preferred_distance_type);
```

#### Race Analytics Tables
```sql
CREATE TABLE race_analytics (
    id SERIAL PRIMARY KEY,
    race_id INTEGER NOT NULL REFERENCES races(id) ON DELETE CASCADE,
    
    -- Pace analytics
    early_pace_rating DECIMAL(4,2), -- First quarter pace
    middle_pace_rating DECIMAL(4,2), -- Middle fractions
    final_pace_rating DECIMAL(4,2), -- Final quarter
    
    -- Field composition
    field_size INTEGER NOT NULL,
    front_runners INTEGER NOT NULL DEFAULT 0,
    stalkers INTEGER NOT NULL DEFAULT 0,
    mid_packers INTEGER NOT NULL DEFAULT 0,
    closers INTEGER NOT NULL DEFAULT 0,
    
    -- Track bias analysis
    rail_advantage DECIMAL(3,2), -- Negative = outside bias
    speed_bias DECIMAL(3,2), -- Positive = favors speed
    closer_bias DECIMAL(3,2), -- Positive = favors closers
    
    -- Weather impact
    weather_impact DECIMAL(3,2),
    track_condition_impact DECIMAL(3,2),
    
    -- Statistical measures
    avg_winning_margin DECIMAL(4,2),
    avg_speed_figure DECIMAL(5,2),
    competitive_rating DECIMAL(3,2), -- How competitive the race was
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_race_analytics_race ON race_analytics(race_id);
CREATE INDEX idx_race_analytics_bias ON race_analytics(speed_bias, closer_bias);
```

#### Training Optimization Table
```sql
CREATE TABLE training_effectiveness (
    id SERIAL PRIMARY KEY,
    horse_id INTEGER NOT NULL REFERENCES horses(id) ON DELETE CASCADE,
    training_type training_type_enum NOT NULL,
    
    -- Effectiveness metrics
    stat_improvement_rate DECIMAL(4,2), -- Points improved per session
    condition_cost DECIMAL(3,1), -- Condition lost per session
    fatigue_accumulation DECIMAL(3,1), -- Fatigue gained per session
    
    -- Optimization factors
    optimal_intensity INTEGER, -- Best intensity level for this horse
    optimal_duration INTEGER, -- Best session duration
    rest_requirement INTEGER, -- Days rest needed between sessions
    
    -- Learning curve
    sessions_completed INTEGER NOT NULL DEFAULT 0,
    diminishing_returns_factor DECIMAL(3,2) NOT NULL DEFAULT 1.0,
    
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_training_effectiveness_horse ON training_effectiveness(horse_id);
CREATE INDEX idx_training_effectiveness_type ON training_effectiveness(horse_id, training_type);
```

### 5.2 Materialized Views for Performance

#### Horse Performance Summary View
```sql
CREATE MATERIALIZED VIEW horse_performance_summary AS
SELECT 
    h.id,
    h.name,
    h.owner_id,
    h.running_style,
    h.class_rating,
    
    -- Basic statistics
    h.total_races,
    h.total_wins,
    CASE 
        WHEN h.total_races > 0 
        THEN ROUND((h.total_wins::DECIMAL / h.total_races * 100), 2)
        ELSE 0 
    END as win_percentage,
    
    -- Performance metrics
    COALESCE(AVG(rr.finish_position), 0) as avg_finish_position,
    COALESCE(AVG(rr.speed_figure), 0) as avg_speed_figure,
    COALESCE(MAX(rr.speed_figure), 0) as best_speed_figure,
    
    -- Recent form (last 5 races)
    (SELECT AVG(finish_position) 
     FROM race_results 
     WHERE horse_id = h.id 
     ORDER BY race_id DESC 
     LIMIT 5) as recent_avg_position,
    
    -- Earnings and class progression
    h.total_earnings,
    COALESCE(MAX(r.class_level), 0) as highest_class_competed,
    
    -- Activity metrics
    h.last_race_date,
    CURRENT_DATE - h.last_race_date::DATE as days_since_last_race,
    
    -- Breeding value (for NFT pricing)
    CASE 
        WHEN h.total_races >= 10 AND h.total_wins >= 3 
        THEN h.class_rating + (win_percentage * 0.5)
        ELSE h.class_rating
    END as breeding_value

FROM horses h
LEFT JOIN race_results rr ON h.id = rr.horse_id
LEFT JOIN races r ON rr.race_id = r.id
GROUP BY h.id, h.name, h.owner_id, h.running_style, h.class_rating,
         h.total_races, h.total_wins, h.total_earnings, h.last_race_date;

-- Refresh the view regularly
CREATE UNIQUE INDEX idx_horse_perf_summary_id ON horse_performance_summary(id);
```

#### Track Bias Analysis View
```sql
CREATE MATERIALIZED VIEW track_bias_analysis AS
SELECT 
    t.id as track_id,
    t.name as track_name,
    t.surface_type,
    
    -- Running style success rates by track
    COUNT(CASE WHEN rr.finish_position <= 3 AND h.running_style = 'Front-runner' THEN 1 END)::DECIMAL / 
    NULLIF(COUNT(CASE WHEN h.running_style = 'Front-runner' THEN 1 END), 0) as front_runner_success_rate,
    
    COUNT(CASE WHEN rr.finish_position <= 3 AND h.running_style = 'Stalker' THEN 1 END)::DECIMAL / 
    NULLIF(COUNT(CASE WHEN h.running_style = 'Stalker' THEN 1 END), 0) as stalker_success_rate,
    
    COUNT(CASE WHEN rr.finish_position <= 3 AND h.running_style = 'Mid-pack' THEN 1 END)::DECIMAL / 
    NULLIF(COUNT(CASE WHEN h.running_style = 'Mid-pack' THEN 1 END), 0) as mid_pack_success_rate,
    
    COUNT(CASE WHEN rr.finish_position <= 3 AND h.running_style = 'Closer' THEN 1 END)::DECIMAL / 
    NULLIF(COUNT(CASE WHEN h.running_style = 'Closer' THEN 1 END), 0) as closer_success_rate,
    
    -- Post position analysis
    AVG(CASE WHEN re.post_position <= 3 THEN rr.finish_position END) as inside_post_avg_finish,
    AVG(CASE WHEN re.post_position >= 8 THEN rr.finish_position END) as outside_post_avg_finish,
    
    -- Distance analysis
    AVG(CASE WHEN r.distance_furlongs <= 7 THEN rr.speed_figure END) as sprint_avg_speed_fig,
    AVG(CASE WHEN r.distance_furlongs >= 9 THEN rr.speed_figure END) as route_avg_speed_fig,
    
    -- Sample size
    COUNT(*) as total_races_analyzed,
    MAX(r.created_at) as last_race_date

FROM tracks t
JOIN races r ON t.id = r.track_id
JOIN race_entries re ON r.id = re.race_id
JOIN race_results rr ON re.id = rr.race_entry_id
JOIN horses h ON re.horse_id = h.id
WHERE r.created_at >= CURRENT_DATE - INTERVAL '6 months' -- Last 6 months only
GROUP BY t.id, t.name, t.surface_type
HAVING COUNT(*) >= 20; -- Minimum sample size

CREATE UNIQUE INDEX idx_track_bias_analysis_id ON track_bias_analysis(track_id);
```

This completes the detailed design document covering game engine implementation, NFT integration, user interface design, API architecture, and optimized database structures. The design emphasizes deterministic gameplay, legal compliance, scalability, and user engagement through the innovative "Collectible Evolution" NFT system.