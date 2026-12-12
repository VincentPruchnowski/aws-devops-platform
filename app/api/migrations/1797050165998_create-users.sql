-- Up Migration
CREATE TABLE users (
  id                uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  email             text        NOT NULL CHECK (length(email) <= 254),
  password_hash     text        NOT NULL,
  display_name      text        NOT NULL CHECK (length(display_name) BETWEEN 2 AND 40),
  role              text        NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  terms_version     text        NOT NULL,
  terms_accepted_at timestamptz NOT NULL,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now()
);

-- One account per email, case-insensitive (Vincent@x.com = vincent@x.com)
CREATE UNIQUE INDEX users_email_lower_key ON users (lower(email));

-- Down Migration
DROP TABLE users;