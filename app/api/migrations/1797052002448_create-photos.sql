-- Up Migration
CREATE TABLE photos (
  id         uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  entry_id   uuid        NOT NULL REFERENCES diary_entries(id) ON DELETE CASCADE,
  s3_key     text        NOT NULL UNIQUE,
  status     text        NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX photos_entry_id_idx ON photos (entry_id);

-- Down Migration
DROP TABLE photos;
