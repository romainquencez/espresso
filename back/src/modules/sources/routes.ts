import type { FastifyInstance } from "fastify";
import { getSources, getSourceById } from "./service.js";

export default async function sourcesRoutes(fastify: FastifyInstance) {
  fastify.get("/sources", async () => {
    const sources = await getSources(fastify.db);

    return sources.map((source) => ({
      id: source.id,
      url: source.url,
      title: source.title,
      description: source.description,
    }));
  });

  fastify.get<{ Params: { id: string } }>(
    "/sources/:id",
    async (request, reply) => {
      const source = await getSourceById(fastify.db, request.params.id);

      if (!source) {
        return reply.code(404).send({ error: "Source not found" });
      }

      return {
        id: source.id,
        url: source.url,
        title: source.title,
        description: source.description,
        feeds: source.feeds.map((feed) => ({
          id: feed.id,
          url: feed.url,
          title: feed.title,
          description: feed.description,
        })),
      };
    },
  );
}
