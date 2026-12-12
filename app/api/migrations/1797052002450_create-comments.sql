-- Up Migration
CREATE TABLE comments (
  id         uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  entry_id   uuid        NOT NULL REFERENCES diary_entries(id) ON DELETE CASCADE,
  user_id    uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  body       text        NOT NULL CHECK (length(body) BETWEEN 1 AND 500),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX comments_entry_id_idx ON comments (entry_id);
CREATE INDEX comments_user_id_idx  ON comments (user_id);

-- Down Migration
DROP TABLE comments;
