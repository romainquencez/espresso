import type { FastifyInstance } from "fastify";
import { Type } from "@sinclair/typebox";
import { getItemsTimeline } from "./service.js";

const timelineQuerySchema = Type.Object({
  cursor: Type.Optional(Type.String()),
  category: Type.Optional(Type.String({ format: "uuid" })),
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
      const { cursor, category } = request.query as {
        cursor?: string;
        category?: string;
      };
      return getItemsTimeline(fastify.db, fastify.config.API_URL, cursor, category);
    },
  );
}
