import { defineConfig } from "drizzle-kit";
import dotenv from "dotenv";
import path from "node:path";

dotenv.config({
  path: path.resolve(process.cwd(), ".env"),
});

const dbHost = process.env.DB_HOST;
const dbPort = Number(process.env.DB_PORT || 3306);
const dbUser = process.env.DB_USER;
const dbPassword = process.env.DB_PASSWORD ?? "";
const dbName = process.env.DB_NAME;

if (!dbHost || !dbUser || !dbName || !Number.isInteger(dbPort)) {
  throw new Error("Konfigurasi database di .env tidak lengkap.");
}

export default defineConfig({
  schema: "./src/config/schema.ts",
  out: "./drizzle",
  dialect: "mysql",
  dbCredentials: {
    host: dbHost,
    port: dbPort,
    user: dbUser,
    password: dbPassword,
    database: dbName,
  },
});
