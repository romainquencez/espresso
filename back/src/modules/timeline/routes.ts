import type { FastifyInstance } from "fastify";
import { getItemsTimeline } from "./service.js";

export default async function timelineRoutes(fastify: FastifyInstance) {
  fastify.get("/timeline", async () => {
    return getItemsTimeline(fastify.db, fastify.config.API_URL);
  });
}
