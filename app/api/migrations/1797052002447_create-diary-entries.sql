-- Up Migration
CREATE TABLE diary_entries (
  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id        uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  destination_id uuid        NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
  caption        text        CHECK (length(caption) <= 500),
  visibility     text        NOT NULL DEFAULT 'private' CHECK (visibility IN ('private', 'public')),
  visited_on     date,
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX diary_entries_user_id_idx        ON diary_entries (user_id);
CREATE INDEX diary_entries_destination_id_idx ON diary_entries (destination_id);

-- Down Migration
DROP TABLE diary_entries;
