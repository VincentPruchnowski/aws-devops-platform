import { pool } from "../db.js";

// Safety: never fill production with fake data by accident
if (
  process.env.NODE_ENV === "production" &&
  process.env.ALLOW_DEMO_SEED !== "true"
) {
  console.error(
    "Refusing to seed demo data in production (set ALLOW_DEMO_SEED=true for the lab).",
  );
  process.exit(1);
}

const users = [
  { email: "mali@demo.catwalk.test", name: "Mali" },
  { email: "kenji@demo.catwalk.test", name: "Kenji" },
  { email: "lea@demo.catwalk.test", name: "Léa" },
];

// [country, name, description, stars given by each of the 3 users]
const destinations = [
  [
    "TH",
    "Doi Suthep",
    "Golden temple on the mountain above Chiang Mai.",
    [3, 3, 2],
  ],
  [
    "JP",
    "Fushimi Inari Taisha",
    "Thousands of red torii gates climbing a Kyoto hillside.",
    [3, 3, 3],
  ],
  [
    "TW",
    "Jiufen Old Street",
    "Lantern-lit tea houses on a misty mountain.",
    [3, 2, 3],
  ],
  [
    "VN",
    "Ha Long Bay",
    "Limestone islands rising from emerald water.",
    [2, 3, 3],
  ],
  [
    "ID",
    "Ubud",
    "Rice terraces, temples and jungle in central Bali.",
    [3, 2, 2],
  ],
  [
    "FR",
    "Mont-Saint-Michel",
    "Abbey on a tidal island in Normandy.",
    [3, 3, 2],
  ],
  ["GR", "Oia", "White houses and famous sunsets on Santorini.", [2, 2, 3]],
  ["PE", "Machu Picchu", "Inca citadel high in the Andes.", [3, 3, 3]],
  [
    "TR",
    "Cappadocia",
    "Fairy chimneys and hot-air balloons at sunrise.",
    [2, 3, 2],
  ],
];

const client = await pool.connect();
try {
  await client.query("BEGIN");

  // 1. Demo users (they can't log in: the "hash" is not a real password hash)
  const userIds = [];
  for (const u of users) {
    const { rows } = await client.query(
      `INSERT INTO users (email, password_hash, display_name, terms_version, terms_accepted_at)
       VALUES ($1, 'demo-account-no-login', $2, 'demo', now())
       ON CONFLICT ((lower(email))) DO UPDATE SET display_name = EXCLUDED.display_name
       RETURNING id`,
      [u.email, u.name],
    );
    userIds.push(rows[0].id);
  }

  // 2. Destinations, each one "created" by a demo user in turn
  for (const [
    i,
    [country, name, description, stars],
  ] of destinations.entries()) {
    const author = userIds[i % userIds.length];
    const { rows } = await client.query(
      `INSERT INTO destinations (country_code, name, description, created_by)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (country_code, (lower(name))) DO UPDATE SET description = EXCLUDED.description
       RETURNING id`,
      [country, name, description, author],
    );
    const destinationId = rows[0].id;

    // 3. One rating per user (upsert on the composite primary key)
    for (const [j, s] of stars.entries()) {
      await client.query(
        `INSERT INTO ratings (user_id, destination_id, stars)
         VALUES ($1, $2, $3)
         ON CONFLICT (user_id, destination_id) DO UPDATE SET stars = EXCLUDED.stars, updated_at = now()`,
        [userIds[j], destinationId, s],
      );
    }

    // 4. One public diary entry by the author (only if it doesn't exist yet)
    await client.query(
      `INSERT INTO diary_entries (user_id, destination_id, caption, visibility, visited_on)
       SELECT $1, $2, $3, 'public', current_date - 30
       WHERE NOT EXISTS (
         SELECT 1 FROM diary_entries WHERE user_id = $1 AND destination_id = $2
       )`,
      [author, destinationId, `What a day at ${name}! ✿`],
    );
  }

  await client.query("COMMIT");
  console.log(
    `Seeded ${users.length} demo users and ${destinations.length} destinations`,
  );
} catch (err) {
  await client.query("ROLLBACK");
  console.error("Seeding demo data failed:", err.message);
  process.exitCode = 1;
} finally {
  client.release();
  await pool.end();
}
