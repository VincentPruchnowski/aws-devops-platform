-- Up Migration
CREATE TABLE ratings (
  user_id        uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  destination_id uuid        NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
  stars          smallint    NOT NULL CHECK (stars BETWEEN 1 AND 3),
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now(),
  -- one rating per user per destination (they can update it, not add a second one)
  PRIMARY KEY (user_id, destination_id)
);

CREATE INDEX ratings_destination_id_idx ON ratings (destination_id);

-- Down Migration
DROP TABLE ratings;
