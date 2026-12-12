-- Up Migration
CREATE TABLE countries (
  code      char(2) PRIMARY KEY CHECK (code ~ '^[A-Z]{2}$'),
  name      text    NOT NULL UNIQUE CHECK (length(name) BETWEEN 2 AND 100),
  continent text    NOT NULL CHECK (continent IN ('AF', 'AN', 'AS', 'EU', 'NA', 'OC', 'SA'))
);

-- Down Migration
DROP TABLE countries;
