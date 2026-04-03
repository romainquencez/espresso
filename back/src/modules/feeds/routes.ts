import type { FastifyInstance } from "fastify";
import { Type } from "@sinclair/typebox";
import { getFeeds, getFeedItems } from "./service.js";

const feedItemsParamsSchema = Type.Object({
  id: Type.String(),
});

export default async function feedsRoutes(fastify: FastifyInstance) {
  fastify.get("/feeds", async () => {
    const feeds = await getFeeds(fastify.db);

    return feeds.map((feed) => ({
      id: feed.id,
      siteUrl: feed.site_url,
      title: feed.title,
      description: feed.description,
    }));
  });

  fastify.get(
    "/feeds/:id/items",
    {
      schema: {
        params: feedItemsParamsSchema,
      },
    },
    async (request, reply) => {
      const { id } = request.params as { id: string };
      try {
        return await getFeedItems(fastify.db, fastify.config.API_URL, id);
      } catch {
        return reply.status(404).send({ error: "Feed not found" });
      }
    },
  );
}
