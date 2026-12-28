-- Rate-limit creator credential attempts without storing the credential.
CREATE TABLE IF NOT EXISTS creator_access_attempts (
  uid TEXT NOT NULL,
  window_started_at INTEGER NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY(uid)
);
