import { countries } from "countries-list";
import { pool } from "../db.js";

// { FR: { name: 'France', continent: 'EU', ... }, TH: {...}, ... } → [['FR','France','EU'], ...]
const rows = Object.entries(countries).map(([code, c]) => [
  code,
  c.name,
  c.continent,
]);

const client = await pool.connect();
try {
  await client.query("BEGIN");
  for (const [code, name, continent] of rows) {
    await client.query(
      `INSERT INTO countries (code, name, continent)
       VALUES ($1, $2, $3)
       ON CONFLICT (code) DO UPDATE
         SET name = EXCLUDED.name, continent = EXCLUDED.continent`,
      [code, name, continent],
    );
  }
  await client.query("COMMIT");
  console.log(`Seeded ${rows.length} countries`);
} catch (err) {
  await client.query("ROLLBACK");
  console.error("Seeding countries failed:", err.message);
  process.exitCode = 1;
} finally {
  client.release();
  await pool.end();
}
