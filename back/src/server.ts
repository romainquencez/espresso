import Fastify from "fastify";
import fastifyEnv from "@fastify/env";
import cors from "@fastify/cors";
import cookie from "@fastify/cookie";
import type { EnvConfig } from "./config.js";
import { envSchema } from "./config.js";
import databasePlugin from "./plugins/database.js";
import devPlugin from "./plugins/dev.js";
import feedsRoutes from "./modules/feeds/routes.js";
import sourcesRoutes from "./modules/sources/routes.js";
import timelineRoutes from "./modules/timeline/routes.js";
import searchRoutes from "./modules/search/routes.js";
import authRoutes from "./modules/auth/routes.js";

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
    credentials: true,
  });

  // cookies
  await fastify.register(cookie);

  // base de données
  await fastify.register(databasePlugin);

  // version
  fastify.addHook('onSend', (request, reply, payload, done) => {
      reply.header("version", fastify.config.VERSION)
      done()
  })

  // dev
  if (process.env.NODE_ENV === "development") await fastify.register(devPlugin);

  // routes
  await fastify.register(
    async (app) => {
      await app.register(authRoutes);
      await app.register(feedsRoutes);
      await app.register(sourcesRoutes);
      await app.register(timelineRoutes);
      await app.register(searchRoutes);
    },
    { prefix: "/api" },
  );

  await fastify.listen({ port: 8000, host: "0.0.0.0" });
}

start();
