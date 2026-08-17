import sqlight

pub fn run_migrations(db: sqlight.Connection) -> Result(Nil, sqlight.Error) {
  let schema = "
    CREATE TABLE IF NOT EXISTS subjects (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      code TEXT,
      color TEXT NOT NULL DEFAULT '#E63946',
      created_at TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS sessions (
      id TEXT PRIMARY KEY,
      subject_id TEXT NOT NULL,
      cycles_completed INTEGER NOT NULL,
      total_focus_seconds INTEGER NOT NULL,
      total_break_seconds INTEGER NOT NULL,
      started_at TEXT NOT NULL,
      ended_at TEXT NOT NULL,
      outcome TEXT NOT NULL,
      FOREIGN KEY (subject_id) REFERENCES subjects(id)
    );

    CREATE INDEX IF NOT EXISTS idx_sessions_subject ON sessions(subject_id);
    CREATE INDEX IF NOT EXISTS idx_sessions_started ON sessions(started_at);
  "
  sqlight.exec(schema, db)
}
