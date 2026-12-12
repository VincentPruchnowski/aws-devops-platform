import app from "./app.js";
import { pool } from "./db.js";

const PORT = Number(process.env.PORT) || 3000;
const HOST = process.env.HOST || "127.0.0.1"; // localhost only: Nginx is the public entrypoint

const server = app.listen(PORT, HOST, () => {
  console.log(`API listening on http://${HOST}:${PORT}`);

  // systemd stops the service with the SIGTERM -> finish current requests, then exist
  process.on("SIGTERM", () => {
    console.log("SIGTERM received, shutting down");
    server.close(() => process.exit(0));
  });

  process.on("SIGTERM", () => {
    console.log("SIGTERM received, shutting down");
    server.close(async () => {
      await pool.end(); // close the DB connections cleanly
      process.exit(0);
    });
  });
});
