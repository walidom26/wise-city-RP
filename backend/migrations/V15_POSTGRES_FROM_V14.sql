CREATE TABLE IF NOT EXISTS phone_messages (
  id BIGSERIAL PRIMARY KEY,
  sender_id INTEGER NOT NULL REFERENCES accounts(id),
  recipient_id INTEGER NOT NULL REFERENCES accounts(id),
  body VARCHAR(500) NOT NULL,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_phone_messages_sender_id ON phone_messages(sender_id);
CREATE INDEX IF NOT EXISTS ix_phone_messages_recipient_id ON phone_messages(recipient_id);
CREATE TABLE IF NOT EXISTS player_achievements (
  id BIGSERIAL PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  achievement_key VARCHAR(48) NOT NULL,
  reward_cash INTEGER NOT NULL DEFAULT 0,
  reward_xp INTEGER NOT NULL DEFAULT 0,
  unlocked_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_player_achievements_account_id ON player_achievements(account_id);
CREATE INDEX IF NOT EXISTS ix_player_achievements_achievement_key ON player_achievements(achievement_key);
CREATE TABLE IF NOT EXISTS player_trade_listings (
  id BIGSERIAL PRIMARY KEY,
  seller_id INTEGER NOT NULL REFERENCES accounts(id),
  item_id VARCHAR(40) NOT NULL,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  price INTEGER NOT NULL CHECK (price > 0),
  status VARCHAR(16) NOT NULL DEFAULT 'active',
  buyer_id INTEGER,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_player_trade_listings_seller_id ON player_trade_listings(seller_id);
CREATE INDEX IF NOT EXISTS ix_player_trade_listings_status ON player_trade_listings(status);

CREATE UNIQUE INDEX IF NOT EXISTS uq_player_achievement ON player_achievements(account_id, achievement_key);
