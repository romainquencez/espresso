import type { FastifyInstance } from "fastify";
import crypto from "node:crypto";
import {
  getGoogleAuthUrl,
  exchangeGoogleCode,
  getGoogleProfile,
  upsertUser,
  generateJwt,
  verifyJwt,
  getUserById,
} from "./service.js";

const COOKIE_NAME = "espresso_token";
const STATE_COOKIE = "espresso_oauth_state";

export default async function authRoutes(fastify: FastifyInstance) {
  const { GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, JWT_SECRET, FRONTEND_URL, API_URL } =
    fastify.config;
  const redirectUri = `${API_URL}/api/auth/google/callback`;

  // Redirect to Google OAuth
  fastify.get("/auth/google", async (_request, reply) => {
    const state = crypto.randomBytes(32).toString("hex");

    reply.setCookie(STATE_COOKIE, state, {
      path: "/",
      httpOnly: true,
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
      maxAge: 300, // 5 minutes
    });

    const url = getGoogleAuthUrl(GOOGLE_CLIENT_ID, redirectUri, state);
    return reply.redirect(url);
  });

  // Google OAuth callback
  fastify.get("/auth/google/callback", async (request, reply) => {
    const { code, state } = request.query as { code?: string; state?: string };
    const storedState = request.cookies[STATE_COOKIE];

    // Clear state cookie
    reply.clearCookie(STATE_COOKIE, { path: "/" });

    if (!code || !state || state !== storedState) {
      return reply.redirect(`${FRONTEND_URL}?auth=error`);
    }

    try {
      const tokenData = await exchangeGoogleCode(code, GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, redirectUri);
      const profile = await getGoogleProfile(tokenData.access_token);

      const user = await upsertUser(fastify.db, "google", {
        providerId: profile.sub,
        email: profile.email,
        name: profile.name ?? null,
        picture: profile.picture ?? null,
      });

      const token = generateJwt({ userId: user.id, email: user.email }, JWT_SECRET);

      reply.setCookie(COOKIE_NAME, token, {
        path: "/",
        httpOnly: true,
        sameSite: "lax",
        secure: process.env.NODE_ENV === "production",
        maxAge: 60 * 60 * 24 * 7, // 7 days
      });

      return reply.redirect(FRONTEND_URL);
    } catch (error) {
      fastify.log.error(error, "OAuth callback failed");
      return reply.redirect(`${FRONTEND_URL}?auth=error`);
    }
  });

  // Get current user
  fastify.get("/auth/me", async (request, reply) => {
    const token = request.cookies[COOKIE_NAME];

    if (!token) {
      return reply.status(401).send({ error: "Not authenticated" });
    }

    try {
      const payload = verifyJwt(token, JWT_SECRET);
      const user = await getUserById(fastify.db, payload.userId);

      if (!user) {
        reply.clearCookie(COOKIE_NAME, { path: "/" });
        return reply.status(401).send({ error: "User not found" });
      }

      return {
        id: user.id,
        email: user.email,
        name: user.name,
        picture: user.picture,
      };
    } catch {
      reply.clearCookie(COOKIE_NAME, { path: "/" });
      return reply.status(401).send({ error: "Invalid token" });
    }
  });

  // Logout
  fastify.post("/auth/logout", async (_request, reply) => {
    reply.clearCookie(COOKIE_NAME, { path: "/" });
    return { ok: true };
  });
}
