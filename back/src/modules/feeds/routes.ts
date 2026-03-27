import type { FastifyInstance } from "fastify";
import { getFeeds } from "./service.js";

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
}
