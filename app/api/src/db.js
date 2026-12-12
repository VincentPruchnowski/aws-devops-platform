import pg from "pg";

const { Pool } = pg;

// No config object → pg reads PGHOST, PGUSER, PGPASSWORD... from the environment
export const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  max: 10,
  idleTimeoutMillis: 30_000,
  connectionTimeoutMillis: 2_000,
});

// An idle connection can break (DB restart, network) → log it instead of crashing
pool.on("error", (err) => {
  console.error("Unexpected PostgreSQL pool error", err);
});
