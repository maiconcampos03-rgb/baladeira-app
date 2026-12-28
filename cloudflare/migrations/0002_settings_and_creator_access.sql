-- Baladeira V1.0 — initial settings and admin protection support

CREATE TABLE IF NOT EXISTS app_settings (
  key TEXT PRIMARY KEY,
  value_json TEXT NOT NULL,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS creator_login_attempts (
  id TEXT PRIMARY KEY,
  uid TEXT NOT NULL,
  attempted_at INTEGER NOT NULL,
  success INTEGER NOT NULL DEFAULT 0 CHECK (success IN (0, 1))
);

CREATE INDEX IF NOT EXISTS idx_creator_attempts_uid_time
  ON creator_login_attempts(uid, attempted_at);

INSERT OR IGNORE INTO bonus_fund (
  id, name, description, active, retention_rate, accumulated_points
) VALUES (
  'main', 'Fundo de bônus', 'Retenção de 20% somente sobre o lucro positivo dos palpites vencedores.', 1, 0.20, 0
);
