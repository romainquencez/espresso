import { Type } from "@sinclair/typebox";

export const envSchema = {
  type: "object" as const,
  required: [
    "NODE_ENV",
    "POSTGRES_USER",
    "POSTGRES_PASSWORD",
    "POSTGRES_DB",
    "POSTGRES_HOST",
    "POSTGRES_PORT",
    "GOOGLE_CLIENT_ID",
    "GOOGLE_CLIENT_SECRET",
    "JWT_SECRET",
    "FRONTEND_URL",
    "VERSION",
  ],
  properties: {
    NODE_ENV: Type.String(),
    POSTGRES_USER: Type.String(),
    POSTGRES_PASSWORD: Type.String(),
    POSTGRES_DB: Type.String(),
    POSTGRES_HOST: Type.String(),
    POSTGRES_PORT: Type.Number({ default: 5432 }),
    CORS_ORIGIN: Type.String({ default: "*" }),
    CORS_METHODS: Type.String({ default: "GET,POST,PUT,DELETE,PATCH,OPTIONS" }),
    CORS_ALLOWED_HEADERS: Type.String({
      default: "X-Requested-With,Content-Type,Accept,Origin,Authorization",
    }),
    API_URL: Type.String(),
    GOOGLE_CLIENT_ID: Type.String(),
    GOOGLE_CLIENT_SECRET: Type.String(),
    JWT_SECRET: Type.String(),
    FRONTEND_URL: Type.String(),
    VERSION: Type.String({ default: "" }),
  },
};

export type EnvConfig = {
  NODE_ENV: string;
  POSTGRES_USER: string;
  POSTGRES_PASSWORD: string;
  POSTGRES_DB: string;
  POSTGRES_HOST: string;
  POSTGRES_PORT: number;
  CORS_ORIGIN: string;
  CORS_METHODS: string;
  CORS_ALLOWED_HEADERS: string;
  API_URL: string;
  GOOGLE_CLIENT_ID: string;
  GOOGLE_CLIENT_SECRET: string;
  JWT_SECRET: string;
  FRONTEND_URL: string;
  VERSION: string;
};
