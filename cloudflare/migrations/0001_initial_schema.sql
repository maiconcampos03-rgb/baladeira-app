-- Baladeira V1.0 — D1 schema (initial)
-- All point values are virtual only. Monetary payments are not supported.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  uid TEXT PRIMARY KEY,
  email TEXT NOT NULL,
  display_name TEXT NOT NULL,
  photo_url TEXT,
  available_points INTEGER NOT NULL DEFAULT 1000 CHECK (available_points >= 0),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS players (
  id TEXT PRIMARY KEY,
  display_name TEXT NOT NULL,
  photo_url TEXT,
  rating REAL NOT NULL DEFAULT 1000,
  matches_played INTEGER NOT NULL DEFAULT 0,
  wins INTEGER NOT NULL DEFAULT 0,
  losses INTEGER NOT NULL DEFAULT 0,
  draws INTEGER NOT NULL DEFAULT 0,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS matches (
  id TEXT PRIMARY KEY,
  player_a_id TEXT NOT NULL REFERENCES players(id),
  player_b_id TEXT NOT NULL REFERENCES players(id),
  status TEXT NOT NULL CHECK (status IN (
    'scheduled', 'predictions_open', 'predictions_closed',
    'in_progress', 'finished', 'canceled'
  )),
  scheduled_at TEXT,
  result TEXT CHECK (result IN ('A', 'B', 'no_result') OR result IS NULL),
  created_by TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  result_confirmed_at TEXT,
  CHECK (player_a_id <> player_b_id)
);

CREATE TABLE IF NOT EXISTS match_rounds (
  id TEXT PRIMARY KEY,
  match_id TEXT NOT NULL REFERENCES matches(id),
  round_number INTEGER NOT NULL CHECK (round_number > 0),
  player_a_shots INTEGER NOT NULL DEFAULT 0 CHECK (player_a_shots >= 0),
  player_a_hits INTEGER NOT NULL DEFAULT 0 CHECK (player_a_hits >= 0),
  player_b_shots INTEGER NOT NULL DEFAULT 0 CHECK (player_b_shots >= 0),
  player_b_hits INTEGER NOT NULL DEFAULT 0 CHECK (player_b_hits >= 0),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(match_id, round_number),
  CHECK (player_a_hits <= player_a_shots),
  CHECK (player_b_hits <= player_b_shots)
);

CREATE TABLE IF NOT EXISTS predictions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(uid),
  match_id TEXT NOT NULL REFERENCES matches(id),
  selection TEXT NOT NULL CHECK (selection IN ('A', 'B')),
  stake INTEGER NOT NULL CHECK (stake > 0),
  frozen_probability REAL NOT NULL CHECK (frozen_probability > 0 AND frozen_probability <= 1),
  frozen_odds REAL NOT NULL CHECK (frozen_odds >= 1),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'won', 'lost', 'refunded')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  settled_at TEXT,
  UNIQUE(user_id, match_id)
);

CREATE TABLE IF NOT EXISTS point_transactions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(uid),
  type TEXT NOT NULL CHECK (type IN (
    'initial_credit', 'stake_debit', 'prize_credit', 'refund', 'admin_adjustment'
  )),
  amount INTEGER NOT NULL,
  balance_after INTEGER NOT NULL CHECK (balance_after >= 0),
  reference_id TEXT,
  idempotency_key TEXT NOT NULL UNIQUE,
  reason TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS rating_history (
  id TEXT PRIMARY KEY,
  player_id TEXT NOT NULL REFERENCES players(id),
  match_id TEXT NOT NULL REFERENCES matches(id),
  previous_rating REAL NOT NULL,
  new_rating REAL NOT NULL,
  delta REAL NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(player_id, match_id)
);

CREATE TABLE IF NOT EXISTS bonus_fund (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  retention_rate REAL NOT NULL DEFAULT 0.20 CHECK (retention_rate >= 0 AND retention_rate <= 1),
  accumulated_points INTEGER NOT NULL DEFAULT 0 CHECK (accumulated_points >= 0),
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS bonus_fund_transactions (
  id TEXT PRIMARY KEY,
  match_id TEXT NOT NULL REFERENCES matches(id),
  prediction_id TEXT NOT NULL REFERENCES predictions(id),
  user_id TEXT NOT NULL REFERENCES users(uid),
  amount INTEGER NOT NULL CHECK (amount > 0),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(prediction_id)
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id TEXT PRIMARY KEY,
  actor_uid TEXT NOT NULL,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  before_json TEXT,
  after_json TEXT,
  reason TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_matches_status_date ON matches(status, scheduled_at);
CREATE INDEX IF NOT EXISTS idx_predictions_user_date ON predictions(user_id, created_at);
CREATE INDEX IF NOT EXISTS idx_predictions_match ON predictions(match_id);
CREATE INDEX IF NOT EXISTS idx_transactions_user_date ON point_transactions(user_id, created_at);
CREATE INDEX IF NOT EXISTS idx_audit_created ON audit_logs(created_at);
