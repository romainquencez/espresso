import Fastify from "fastify";
import fastifyEnv from "@fastify/env";
import fastifyStatic from "@fastify/static";
import cors from "@fastify/cors";
import type { EnvConfig } from "./config.js";
import { envSchema } from "./config.js";
import databasePlugin from "./plugins/database.js";
import feedsRoutes from "./modules/feeds/routes.js";
import timelineRoutes from "./modules/timeline/routes.js";
import searchRoutes from "./modules/search/routes.js";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

declare module "fastify" {
  interface FastifyInstance {
    config: EnvConfig;
  }
}

async function start() {
  const fastify = Fastify({ logger: true });

  // valeurs d'environnements
  await fastify.register(fastifyEnv, { schema: envSchema, dotenv: true });

  // entêtes CORS
  const corsOrigin = fastify.config.CORS_ORIGIN;
  await fastify.register(cors, {
    origin: corsOrigin === "*" ? true : corsOrigin.split(","),
    methods: fastify.config.CORS_METHODS.split(","),
    allowedHeaders: fastify.config.CORS_ALLOWED_HEADERS.split(","),
  });

  // base de données
  await fastify.register(databasePlugin);

  // fichiers statiques
  await fastify.register(fastifyStatic, {
    root: path.join(__dirname, 'html'),
  });

  // thumbnails
  await fastify.register(fastifyStatic, {
    root: path.resolve('data/thumbnails'),
    prefix: '/thumbnails/',
    decorateReply: false,
  });

  // routes
  await fastify.register(
    async (app) => {
      await app.register(feedsRoutes);
      await app.register(timelineRoutes);
      await app.register(searchRoutes);
    },
    { prefix: "/api" },
  );

  await fastify.listen({ port: 8000, host: "0.0.0.0" });
}

start();
