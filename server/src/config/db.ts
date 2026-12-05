
import mysql from "mysql2/promise";
import { drizzle } from "drizzle-orm/mysql2";
import * as schema from "./schema";
import dotenv from "dotenv";
import fs from "node:fs";
import path from "node:path";

dotenv.config();

const caPath = path.resolve(process.cwd(), "certs", "ca.pem");

const pool = mysql.createPool({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD || "",
    database: process.env.DB_NAME,
    ssl: process.env.DB_SSL === "true"
        ? {
            ca: fs.readFileSync(caPath, "utf8"),
            rejectUnauthorized: true,
        }
        : undefined,
    waitForConnections: true,
    connectionLimit: 10,
});

export const db = drizzle(pool, {
    schema,
    mode: "default",
});
