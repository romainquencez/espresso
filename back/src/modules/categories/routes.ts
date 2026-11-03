import type { FastifyInstance } from "fastify";
import { getCategories } from "./service.js";

export default async function categoriesRoutes(fastify: FastifyInstance) {
  fastify.get("/categories", async () => {
    const categories = await getCategories(fastify.db);

    return categories.map((category) => ({
      id: category.id,
      title: category.title,
    }));
  });
}
