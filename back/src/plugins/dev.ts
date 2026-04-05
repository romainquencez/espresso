import fp from "fastify-plugin";
import path from "node:path";
import type {FastifyInstance} from "fastify";
import fastifyStatic from "@fastify/static";

declare module "fastify" {
  interface FastifyInstance {}
}

// plugin utilisé uniquement en environnement de dev
export default fp(async (fastify: FastifyInstance) => {
  // permet à Fastify de servir les thumbnails comme fichiers statiques
  // contrairement en production où c'est Nginx qui s'en charge.
  await fastify.register(fastifyStatic, {
    root: path.join('/opt/app/thumbnails'),
    prefix: '/thumbnails/',
  });
});