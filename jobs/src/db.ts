import pg from "pg";
import type { EnvConfig } from "./config.js";

const config: EnvConfig = {
    POSTGRES_USER: process.env["POSTGRES_USER"] ?? "",
    POSTGRES_PASSWORD: process.env["POSTGRES_PASSWORD"] ?? "",
    POSTGRES_DB: process.env["POSTGRES_DB"] ?? "",
    POSTGRES_HOST: process.env["POSTGRES_HOST"] ?? "localhost",
    POSTGRES_PORT: Number(process.env["POSTGRES_PORT"] ?? 5432),
};

export function createPool(): pg.Pool {
    return new pg.Pool({
        host: config.POSTGRES_HOST,
        port: config.POSTGRES_PORT,
        database: config.POSTGRES_DB,
        user: config.POSTGRES_USER,
        password: config.POSTGRES_PASSWORD,
    });
}
