import type { FastifyInstance } from "fastify";
import { Type } from "@sinclair/typebox";
import { searchItems } from "./service.js";

const searchQuerySchema = Type.Object({
  q: Type.String({ minLength: 1 }),
  cursor: Type.Optional(Type.String()),
});

export default async function searchRoutes(fastify: FastifyInstance) {
  fastify.get(
    "/search",
    {
      schema: {
        querystring: searchQuerySchema,
      },
    },
    async (request) => {
      const { q, cursor } = request.query as {
        q: string;
        cursor?: string;
      };
      return searchItems(fastify.db, fastify.config.API_URL, q, cursor);
    },
  );
}
