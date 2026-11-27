CREATE TABLE IF NOT EXISTS ticket_messages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  ticket_id INTEGER NOT NULL REFERENCES support_tickets(id),
  author_account_id INTEGER NOT NULL REFERENCES accounts(id),
  author_role VARCHAR(24) NOT NULL DEFAULT 'player',
  message VARCHAR(2000) NOT NULL,
  created_at DATETIME
);
CREATE INDEX IF NOT EXISTS ix_ticket_messages_ticket_id ON ticket_messages(ticket_id);
CREATE INDEX IF NOT EXISTS ix_ticket_messages_author_account_id ON ticket_messages(author_account_id);
