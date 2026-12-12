-- Up Migration
CREATE TABLE destinations (
  id           uuid          PRIMARY KEY DEFAULT gen_random_uuid(),
  country_code char(2)       NOT NULL REFERENCES countries(code),
  name         text          NOT NULL CHECK (length(name) BETWEEN 2 AND 100),
  description  text          CHECK (length(description) <= 2000),
  created_by   uuid          REFERENCES users(id) ON DELETE SET NULL,
  latitude     numeric(8,6)  CHECK (latitude BETWEEN -90 AND 90),
  longitude    numeric(9,6)  CHECK (longitude BETWEEN -180 AND 180),
  created_at   timestamptz   NOT NULL DEFAULT now(),
  -- a location is either complete or absent, never half-filled
  CHECK ((latitude IS NULL) = (longitude IS NULL))
);

-- No duplicate destination name in the same country (case-insensitive)
CREATE UNIQUE INDEX destinations_country_name_key ON destinations (country_code, lower(name));
CREATE INDEX destinations_created_by_idx ON destinations (created_by);

-- Down Migration
DROP TABLE destinations;
