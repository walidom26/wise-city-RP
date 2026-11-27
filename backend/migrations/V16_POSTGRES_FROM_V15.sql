CREATE TABLE IF NOT EXISTS ticket_messages (
  id SERIAL PRIMARY KEY,
  ticket_id INTEGER NOT NULL REFERENCES support_tickets(id),
  author_account_id INTEGER NOT NULL REFERENCES accounts(id),
  author_role VARCHAR(24) NOT NULL DEFAULT 'player',
  message VARCHAR(2000) NOT NULL,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_ticket_messages_ticket_id ON ticket_messages(ticket_id);
CREATE INDEX IF NOT EXISTS ix_ticket_messages_author_account_id ON ticket_messages(author_account_id);
