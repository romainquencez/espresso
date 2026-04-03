import type { FastifyInstance } from "fastify";
import { Type } from "@sinclair/typebox";
import { getItemsTimeline } from "./service.js";

const timelineQuerySchema = Type.Object({
  cursor: Type.Optional(Type.String()),
});

export default async function timelineRoutes(fastify: FastifyInstance) {
  fastify.get(
    "/timeline",
    {
      schema: {
        querystring: timelineQuerySchema,
      },
    },
    async (request) => {
      const { cursor } = request.query as { cursor?: string };
      return getItemsTimeline(fastify.db, fastify.config.API_URL, cursor);
    },
  );
}
