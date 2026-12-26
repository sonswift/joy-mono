-- Use only in a new test database. Reapplying this seed leaves existing edits intact.
CREATE TABLE IF NOT EXISTS notes (
    id INTEGER PRIMARY KEY,
    body TEXT NOT NULL
);
INSERT OR IGNORE INTO notes (id, body) VALUES (1, 'Café, 8:30');
