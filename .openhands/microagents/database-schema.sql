-- Equine Empire Database Schema
-- PostgreSQL 16+ Required

-- Create custom types
CREATE TYPE running_style_enum AS ENUM ('Front-runner', 'Stalker', 'Mid-pack', 'Closer');
CREATE TYPE distance_type_enum AS ENUM ('Sprint', 'Mile', 'Route');
CREATE TYPE race_type_enum AS ENUM ('Maiden', 'Allowance', 'Stakes');
CREATE TYPE surface_type_enum AS ENUM ('Dirt', 'Turf', 'Synthetic');
CREATE TYPE weather_enum AS ENUM ('Clear', 'Rainy', 'Foggy');
CREATE TYPE track_condition_enum AS ENUM ('Fast', 'Good', 'Yielding', 'Soft', 'Sloppy');
CREATE TYPE training_type_enum AS ENUM ('Speed', 'Stamina', 'Power', 'Intelligence');

-- Users table
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    wallet_address VARCHAR(42),
    credits_balance BIGINT NOT NULL DEFAULT 1000,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT TRUE
);

-- Horses table (core entity)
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
    
    -- Performance tracking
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
    
    -- NFT evolution
    evolution_level INTEGER NOT NULL DEFAULT 0,
    last_evolution_date TIMESTAMP WITH TIME ZONE
);

-- Tracks table
CREATE TABLE tracks (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    surface_type surface_type_enum NOT NULL,
    speed_bias DECIMAL(3,2) DEFAULT 0.0 CHECK (speed_bias BETWEEN -1.0 AND 1.0),
    closer_bias DECIMAL(3,2) DEFAULT 0.0,
    rail_bias DECIMAL(3,2) DEFAULT 0.0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Jockeys table
CREATE TABLE jockeys (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    experience_years INTEGER NOT NULL,
    win_percentage DECIMAL(5,2) NOT NULL,
    preferred_race_type race_type_enum,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Races table
CREATE TABLE races (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    distance_furlongs DECIMAL(3,1) NOT NULL,
    race_type race_type_enum NOT NULL,
    weather_condition weather_enum NOT NULL,
    track_condition track_condition_enum NOT NULL,
    expected_pace DECIMAL(3,2) CHECK (expected_pace BETWEEN 0.0 AND 1.0),
    class_level INTEGER NOT NULL,
    track_id INTEGER NOT NULL REFERENCES tracks(id),
    entry_deadline TIMESTAMP WITH TIME ZONE NOT NULL,
    post_time TIMESTAMP WITH TIME ZONE NOT NULL,
    max_entries INTEGER NOT NULL DEFAULT 12,
    entry_fee INTEGER NOT NULL DEFAULT 0,
    purse_total INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'upcoming'
);

-- Race entries table
CREATE TABLE race_entries (
    id SERIAL PRIMARY KEY,
    race_id INTEGER NOT NULL REFERENCES races(id) ON DELETE CASCADE,
    horse_id INTEGER NOT NULL REFERENCES horses(id),
    jockey_id INTEGER NOT NULL REFERENCES jockeys(id),
    post_position INTEGER CHECK (post_position BETWEEN 1 AND 12),
    odds DECIMAL(4,1),
    weight_carried INTEGER NOT NULL,
    entry_time TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(race_id, horse_id),
    UNIQUE(race_id, post_position)
);

-- Race results table
CREATE TABLE race_results (
    id SERIAL PRIMARY KEY,
    race_entry_id INTEGER NOT NULL REFERENCES race_entries(id),
    race_id INTEGER NOT NULL REFERENCES races(id),
    horse_id INTEGER NOT NULL REFERENCES horses(id),
    finish_position INTEGER NOT NULL,
    finish_time DECIMAL(6,2),
    speed_figure INTEGER,
    final_energy DECIMAL(3,2),
    earnings INTEGER NOT NULL DEFAULT 0,
    margins VARCHAR(50),
    comments TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Additional specialized tables
CREATE TABLE horse_preparation (
    id SERIAL PRIMARY KEY,
    horse_id INTEGER NOT NULL REFERENCES horses(id),
    race_entry_id INTEGER REFERENCES race_entries(id),
    equipment JSONB,
    training_focus training_type_enum
);

CREATE TABLE jockey_instructions (
    id SERIAL PRIMARY KEY,
    race_entry_id INTEGER NOT NULL REFERENCES race_entries(id),
    instructions JSONB NOT NULL
);

CREATE TABLE training_sessions (
    id SERIAL PRIMARY KEY,
    horse_id INTEGER NOT NULL REFERENCES horses(id),
    session_type training_type_enum NOT NULL,
    duration INTEGER NOT NULL,
    intensity INTEGER NOT NULL CHECK (intensity BETWEEN 1 AND 10),
    stat_improvements JSONB,
    condition_cost INTEGER NOT NULL,
    credits_cost INTEGER NOT NULL,
    started_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20) DEFAULT 'scheduled'
);

CREATE TABLE breeding_records (
    id SERIAL PRIMARY KEY,
    sire_id INTEGER NOT NULL REFERENCES horses(id),
    dam_id INTEGER NOT NULL REFERENCES horses(id),
    offspring_id INTEGER REFERENCES horses(id),
    breeding_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    gestation_end TIMESTAMP WITH TIME ZONE,
    inheritance_data JSONB,
    breeding_cost INTEGER NOT NULL,
    status VARCHAR(20) DEFAULT 'breeding'
);

CREATE TABLE user_skills (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    skill_type VARCHAR(50) NOT NULL,
    level INTEGER NOT NULL DEFAULT 1,
    experience INTEGER NOT NULL DEFAULT 0,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, skill_type)
);

-- NFT and marketplace tables
CREATE TABLE nft_metadata (
    id SERIAL PRIMARY KEY,
    horse_id INTEGER NOT NULL REFERENCES horses(id),
    token_id VARCHAR(255) UNIQUE NOT NULL,
    contract_address VARCHAR(42) NOT NULL,
    metadata_uri TEXT,
    evolution_traits TEXT[],
    mint_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_evolution TIMESTAMP WITH TIME ZONE
);

CREATE TABLE marketplace_listings (
    id SERIAL PRIMARY KEY,
    token_id VARCHAR(255) NOT NULL,
    seller_address VARCHAR(42) NOT NULL,
    price_eth DECIMAL(18,8) NOT NULL,
    listed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20) DEFAULT 'active',
    sold_at TIMESTAMP WITH TIME ZONE,
    buyer_address VARCHAR(42)
);

-- Performance tracking tables
CREATE TABLE race_fractions (
    id SERIAL PRIMARY KEY,
    race_id INTEGER NOT NULL REFERENCES races(id),
    horse_id INTEGER NOT NULL REFERENCES horses(id),
    fraction_point INTEGER NOT NULL,
    time_elapsed DECIMAL(6,2) NOT NULL,
    position INTEGER NOT NULL,
    energy_remaining DECIMAL(3,2)
);

CREATE TABLE running_positions (
    id SERIAL PRIMARY KEY,
    race_id INTEGER NOT NULL REFERENCES races(id),
    horse_id INTEGER NOT NULL REFERENCES horses(id),
    tick INTEGER NOT NULL,
    position_x DECIMAL(8,2),
    position_y DECIMAL(8,2),
    energy_remaining DECIMAL(3,2),
    current_speed DECIMAL(4,1)
);

-- Indexes for performance
CREATE INDEX idx_horses_owner ON horses(owner_id);
CREATE INDEX idx_horses_class_rating ON horses(class_rating);
CREATE INDEX idx_horses_running_style ON horses(running_style);
CREATE INDEX idx_horses_nft_token ON horses(nft_token_id) WHERE nft_token_id IS NOT NULL;
CREATE INDEX idx_horses_performance ON horses(total_wins, total_races);
CREATE INDEX idx_race_entries_race ON race_entries(race_id);
CREATE INDEX idx_race_results_horse ON race_results(horse_id);
CREATE INDEX idx_race_results_race ON race_results(race_id);
CREATE INDEX idx_training_sessions_horse ON training_sessions(horse_id);
CREATE INDEX idx_breeding_records_parents ON breeding_records(sire_id, dam_id);

-- Triggers for updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$ language 'plpgsql';

CREATE TRIGGER update_horses_updated_at BEFORE UPDATE ON horses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
