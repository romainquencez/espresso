# Google OAuth Authentication Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add Google OAuth authentication (Authorization Code Flow) with JWT cookie sessions, a user icon in the header, and support for future providers.

**Architecture:** Server-side OAuth flow — backend handles Google redirect, code exchange, user upsert, and JWT issuance via httpOnly cookie. Frontend detects auth state via `GET /api/auth/me` and shows a user dropdown in the header. All pages remain public.

**Tech Stack:** Fastify 5 + `@fastify/cookie` + `jsonwebtoken` (backend), Vue 3 + Pinia (frontend), PostgreSQL `user` table.

---

## File Structure

### Backend — New files
- `back/migrations/0004_create_user_table.sql` — User table migration
- `back/src/modules/auth/interfaces.ts` — User, GoogleProfile, JwtPayload types
- `back/src/modules/auth/service.ts` — OAuth logic, JWT, user upsert
- `back/src/modules/auth/routes.ts` — Auth endpoints

### Backend — Modified files
- `back/package.json` — Add `@fastify/cookie`, `jsonwebtoken`, `@types/jsonwebtoken`
- `back/src/config.ts` — Add `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `JWT_SECRET`, `FRONTEND_URL`
- `back/src/server.ts` — Register `@fastify/cookie` plugin and auth routes
- `back/.env` — Add new env vars

### Frontend — New files
- `front/src/stores/auth.ts` — Auth Pinia store
- `front/src/components/UserMenu.vue` — User icon + dropdown component
- `front/src/assets/css/_user-menu.css` — User menu styles

### Frontend — Modified files
- `front/src/layouts/MainLayout.vue` — Add UserMenu component in header
- `front/src/mixins/axios.ts` — Add `withCredentials: true` for cookie sending
- `front/src/App.vue` — Call `fetchUser()` on app mount
- `front/src/router/index.ts` — Remove unused `requiresAuth` meta
- `front/src/assets/css/main.css` — Import `_user-menu.css`

---

### Task 1: Database — Create user table

**Files:**
- Create: `back/migrations/0004_create_user_table.sql`

- [ ] **Step 1: Create the migration file**

```sql
CREATE TABLE IF NOT EXISTS "user" (
    id UUID DEFAULT uuidv7() PRIMARY KEY,
    email VARCHAR(320) UNIQUE NOT NULL,
    name VARCHAR(250),
    picture VARCHAR(2000),
    provider VARCHAR(50) NOT NULL,
    provider_id VARCHAR(250) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT user_provider_unique UNIQUE (provider, provider_id)
);
```

- [ ] **Step 2: Run the migration**

Run: `docker compose run --rm back npm run migrate`
Expected: Migration 0004 applied successfully.

- [ ] **Step 3: Commit**

```bash
git add back/migrations/0004_create_user_table.sql
git commit -m "feat(auth): add user table migration"
```

---

### Task 2: Backend — Install dependencies and update config

**Files:**
- Modify: `back/package.json`
- Modify: `back/src/config.ts`
- Modify: `back/.env`

- [ ] **Step 1: Install dependencies**

Run: `docker compose run --rm back npm install @fastify/cookie jsonwebtoken && docker compose run --rm back npm install -D @types/jsonwebtoken`

- [ ] **Step 2: Add env vars to `back/.env`**

Append to `back/.env`:

```
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
JWT_SECRET=changeme-generate-a-random-secret
FRONTEND_URL=http://localhost:5173
```

- [ ] **Step 3: Update `back/src/config.ts` — Add new env vars to schema and type**

Add to the `required` array: `"GOOGLE_CLIENT_ID"`, `"GOOGLE_CLIENT_SECRET"`, `"JWT_SECRET"`, `"FRONTEND_URL"`.

Add to `properties`:

```typescript
GOOGLE_CLIENT_ID: Type.String(),
GOOGLE_CLIENT_SECRET: Type.String(),
JWT_SECRET: Type.String(),
FRONTEND_URL: Type.String(),
```

Add to `EnvConfig` type:

```typescript
GOOGLE_CLIENT_ID: string;
GOOGLE_CLIENT_SECRET: string;
JWT_SECRET: string;
FRONTEND_URL: string;
```

- [ ] **Step 4: Commit**

```bash
git add back/package.json back/package-lock.json back/src/config.ts back/.env
git commit -m "feat(auth): add auth dependencies and config"
```

---

### Task 3: Backend — Auth module interfaces

**Files:**
- Create: `back/src/modules/auth/interfaces.ts`

- [ ] **Step 1: Create interfaces file**

```typescript
export interface User {
  id: string;
  email: string;
  name: string | null;
  picture: string | null;
  provider: string;
  provider_id: string;
  created_at: string;
  updated_at: string;
}

export interface GoogleTokenResponse {
  access_token: string;
  token_type: string;
  expires_in: number;
  id_token?: string;
}

export interface GoogleProfile {
  sub: string;
  email: string;
  name?: string;
  picture?: string;
}

export interface JwtPayload {
  userId: string;
  email: string;
}
```

- [ ] **Step 2: Commit**

```bash
git add back/src/modules/auth/interfaces.ts
git commit -m "feat(auth): add auth interfaces"
```

---

### Task 4: Backend — Auth service

**Files:**
- Create: `back/src/modules/auth/service.ts`

- [ ] **Step 1: Create the service file**

```typescript
import type pg from "pg";
import jwt from "jsonwebtoken";
import type { User, GoogleTokenResponse, GoogleProfile, JwtPayload } from "./interfaces.js";

const GOOGLE_AUTH_URL = "https://accounts.google.com/o/oauth2/v2/auth";
const GOOGLE_TOKEN_URL = "https://oauth2.googleapis.com/token";
const GOOGLE_USERINFO_URL = "https://www.googleapis.com/oauth2/v3/userinfo";

export function getGoogleAuthUrl(clientId: string, redirectUri: string, state: string): string {
  const params = new URLSearchParams({
    client_id: clientId,
    redirect_uri: redirectUri,
    response_type: "code",
    scope: "openid email profile",
    state,
    access_type: "online",
    prompt: "select_account",
  });
  return `${GOOGLE_AUTH_URL}?${params.toString()}`;
}

export async function exchangeGoogleCode(
  code: string,
  clientId: string,
  clientSecret: string,
  redirectUri: string,
): Promise<GoogleTokenResponse> {
  const response = await fetch(GOOGLE_TOKEN_URL, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      code,
      client_id: clientId,
      client_secret: clientSecret,
      redirect_uri: redirectUri,
      grant_type: "authorization_code",
    }),
  });

  if (!response.ok) {
    throw new Error(`Google token exchange failed: ${response.status}`);
  }

  return response.json() as Promise<GoogleTokenResponse>;
}

export async function getGoogleProfile(accessToken: string): Promise<GoogleProfile> {
  const response = await fetch(GOOGLE_USERINFO_URL, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });

  if (!response.ok) {
    throw new Error(`Google userinfo failed: ${response.status}`);
  }

  return response.json() as Promise<GoogleProfile>;
}

export async function upsertUser(
  db: pg.Pool,
  provider: string,
  providerData: { providerId: string; email: string; name: string | null; picture: string | null },
): Promise<User> {
  const { rows } = await db.query<User>(
    `INSERT INTO "user" (email, name, picture, provider, provider_id)
     VALUES ($1, $2, $3, $4, $5)
     ON CONFLICT (provider, provider_id)
     DO UPDATE SET
       email = EXCLUDED.email,
       name = EXCLUDED.name,
       picture = EXCLUDED.picture,
       updated_at = now()
     RETURNING *`,
    [providerData.email, providerData.name, providerData.picture, provider, providerData.providerId],
  );

  return rows[0]!;
}

export function generateJwt(payload: JwtPayload, secret: string): string {
  return jwt.sign(payload, secret, { expiresIn: "7d" });
}

export function verifyJwt(token: string, secret: string): JwtPayload {
  return jwt.verify(token, secret) as JwtPayload;
}

export async function getUserById(db: pg.Pool, userId: string): Promise<User | null> {
  const { rows } = await db.query<User>(
    `SELECT * FROM "user" WHERE id = $1`,
    [userId],
  );
  return rows[0] ?? null;
}
```

- [ ] **Step 2: Commit**

```bash
git add back/src/modules/auth/service.ts
git commit -m "feat(auth): add auth service (Google OAuth, JWT, user upsert)"
```

---

### Task 5: Backend — Auth routes

**Files:**
- Create: `back/src/modules/auth/routes.ts`
- Modify: `back/src/server.ts`

- [ ] **Step 1: Create routes file**

```typescript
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
```

- [ ] **Step 2: Register cookie plugin and auth routes in `back/src/server.ts`**

Add import at top:

```typescript
import cookie from "@fastify/cookie";
import authRoutes from "./modules/auth/routes.js";
```

Register cookie plugin after CORS (before database):

```typescript
  // cookies
  await fastify.register(cookie);
```

Update CORS to include credentials:

```typescript
  await fastify.register(cors, {
    origin: corsOrigin === "*" ? true : corsOrigin.split(","),
    methods: fastify.config.CORS_METHODS.split(","),
    allowedHeaders: fastify.config.CORS_ALLOWED_HEADERS.split(","),
    credentials: true,
  });
```

Add `authRoutes` inside the `/api` prefix registration:

```typescript
  await fastify.register(
    async (app) => {
      await app.register(authRoutes);
      await app.register(feedsRoutes);
      await app.register(sourcesRoutes);
      await app.register(timelineRoutes);
      await app.register(searchRoutes);
    },
    { prefix: "/api" },
  );
```

- [ ] **Step 3: Commit**

```bash
git add back/src/modules/auth/routes.ts back/src/server.ts
git commit -m "feat(auth): add auth routes and register in server"
```

---

### Task 6: Frontend — Auth store

**Files:**
- Create: `front/src/stores/auth.ts`
- Modify: `front/src/mixins/axios.ts`
- Modify: `front/src/App.vue`

- [ ] **Step 1: Add `withCredentials` to axios instance in `front/src/mixins/axios.ts`**

```typescript
import axios from 'axios'

export default axios.create({
  baseURL: import.meta.env.VITE_API_URL,
  withCredentials: true,
})
```

- [ ] **Step 2: Create auth store `front/src/stores/auth.ts`**

```typescript
import { ref, computed } from 'vue'
import { defineStore } from 'pinia'
import api from '@/mixins/axios'

export interface AuthUser {
  id: string
  email: string
  name: string | null
  picture: string | null
}

export const useAuthStore = defineStore('auth', () => {
  const user = ref<AuthUser | null>(null)
  const loading = ref(true)

  const isAuthenticated = computed(() => user.value !== null)

  async function fetchUser() {
    try {
      const { data } = await api.get<AuthUser>('/auth/me')
      user.value = data
    } catch {
      user.value = null
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    await api.post('/auth/logout')
    user.value = null
  }

  function loginWithGoogle() {
    window.location.href = `${import.meta.env.VITE_API_URL}/auth/google`
  }

  return { user, loading, isAuthenticated, fetchUser, logout, loginWithGoogle }
})
```

- [ ] **Step 3: Call `fetchUser()` on app mount in `front/src/App.vue`**

```vue
<template>
  <router-view />
</template>

<script setup lang="ts">
import { useAuthStore } from '@/stores/auth'

const authStore = useAuthStore()
authStore.fetchUser()
</script>
```

- [ ] **Step 4: Commit**

```bash
git add front/src/stores/auth.ts front/src/mixins/axios.ts front/src/App.vue
git commit -m "feat(auth): add auth store, axios credentials, fetch user on mount"
```

---

### Task 7: Frontend — UserMenu component

**Files:**
- Create: `front/src/components/UserMenu.vue`
- Create: `front/src/assets/css/_user-menu.css`
- Modify: `front/src/assets/css/main.css`
- Modify: `front/src/layouts/MainLayout.vue`

- [ ] **Step 1: Create `front/src/components/UserMenu.vue`**

```vue
<template>
  <div class="user-menu">
    <button class="user-menu__trigger" @click="toggleMenu" type="button" aria-label="Menu utilisateur">
      <img
        v-if="authStore.isAuthenticated && authStore.user?.picture"
        :src="authStore.user.picture"
        :alt="authStore.user.name ?? 'Utilisateur'"
        class="user-menu__avatar"
        referrerpolicy="no-referrer"
      />
      <PhUserCircle v-else class="user-menu__icon" />
    </button>

    <div v-if="menuOpen" class="user-menu__dropdown">
      <template v-if="authStore.isAuthenticated">
        <div class="user-menu__info">
          <img
            v-if="authStore.user?.picture"
            :src="authStore.user.picture"
            :alt="authStore.user.name ?? 'Utilisateur'"
            class="user-menu__avatar user-menu__avatar--large"
            referrerpolicy="no-referrer"
          />
          <div>
            <div class="user-menu__name">{{ authStore.user?.name }}</div>
            <div class="user-menu__email">{{ authStore.user?.email }}</div>
          </div>
        </div>
        <button class="user-menu__button" @click="handleLogout" type="button">
          <PhSignOut />
          Se déconnecter
        </button>
      </template>
      <template v-else>
        <button class="user-menu__button" @click="authStore.loginWithGoogle()" type="button">
          <PhGoogleLogo />
          Se connecter avec Google
        </button>
      </template>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import { PhUserCircle, PhSignOut, PhGoogleLogo } from '@phosphor-icons/vue'
import { useAuthStore } from '@/stores/auth'

const authStore = useAuthStore()
const menuOpen = ref(false)

function toggleMenu() {
  menuOpen.value = !menuOpen.value
}

async function handleLogout() {
  await authStore.logout()
  menuOpen.value = false
}

function handleClickOutside(event: MouseEvent) {
  const target = event.target as HTMLElement
  if (!target.closest('.user-menu')) {
    menuOpen.value = false
  }
}

onMounted(() => document.addEventListener('click', handleClickOutside))
onUnmounted(() => document.removeEventListener('click', handleClickOutside))
</script>
```

- [ ] **Step 2: Create `front/src/assets/css/_user-menu.css`**

```css
.user-menu {
  position: relative;
  display: flex;
  align-items: center;
}
.user-menu__trigger {
  display: flex;
  align-items: center;
  background: none;
  border: none;
  cursor: pointer;
  padding: 0;
  color: var(--header-text-color);
}
.user-menu__icon {
  width: 1.75rem;
  height: 1.75rem;
}
.user-menu__avatar {
  width: 1.75rem;
  height: 1.75rem;
  border-radius: 50%;
  object-fit: cover;
}
.user-menu__avatar--large {
  width: 2.5rem;
  height: 2.5rem;
}
.user-menu__dropdown {
  position: absolute;
  top: 100%;
  right: 0;
  margin-top: 0.5rem;
  min-width: 16rem;
  background-color: var(--card-bg-color);
  color: var(--card-text-color);
  border-radius: 0.5rem;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
  z-index: 100;
  overflow: hidden;
}
.user-menu__info {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.75rem 1rem;
  border-bottom: 1px solid var(--list-border-color);
}
.user-menu__name {
  font-weight: 600;
  font-size: 0.875rem;
}
.user-menu__email {
  font-size: 0.75rem;
  color: var(--color-grey);
}
.user-menu__button {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  width: 100%;
  padding: 0.75rem 1rem;
  background: none;
  border: none;
  cursor: pointer;
  font-size: 0.875rem;
  color: var(--card-text-color);
  text-align: left;
}
.user-menu__button:hover {
  background-color: var(--list-border-color);
}
```

- [ ] **Step 3: Import `_user-menu.css` in `front/src/assets/css/main.css`**

Add after the `_card.css` import:

```css
@import '_user-menu.css';
```

- [ ] **Step 4: Add UserMenu to `front/src/layouts/MainLayout.vue`**

Replace the empty `<div class="header__menu"></div>` with:

```vue
<div class="header__menu">
  <UserMenu />
</div>
```

Add to the `<script setup>` imports:

```typescript
import UserMenu from '@/components/UserMenu.vue'
```

- [ ] **Step 5: Commit**

```bash
git add front/src/components/UserMenu.vue front/src/assets/css/_user-menu.css front/src/assets/css/main.css front/src/layouts/MainLayout.vue
git commit -m "feat(auth): add UserMenu component with dropdown in header"
```

---

### Task 8: Frontend — Clean up unused requiresAuth

**Files:**
- Modify: `front/src/router/index.ts`

- [ ] **Step 1: Remove all `requiresAuth` meta from routes**

Remove the `meta` blocks from all 5 routes in `front/src/router/index.ts`. Keep the `title` meta if desired, but remove `requiresAuth: true` from each route. The routes should look like:

```typescript
{
  path: '',
  name: 'accueil',
  meta: { title: 'Accueil' },
  component: HomePage,
},
```

Apply the same pattern to all 5 routes (accueil, recherche, annuaire, source, feed).

- [ ] **Step 2: Commit**

```bash
git add front/src/router/index.ts
git commit -m "refactor: remove unused requiresAuth meta from routes"
```

---

### Task 9: Manual integration test

- [ ] **Step 1: Set up Google OAuth credentials**

1. Go to Google Cloud Console > APIs & Services > Credentials
2. Create an OAuth 2.0 Client ID (Web application)
3. Add authorized redirect URI: `http://localhost:8000/api/auth/google/callback`
4. Copy Client ID and Client Secret into `back/.env`

- [ ] **Step 2: Restart services**

Run: `docker compose down && docker compose up -d`
Run: `docker compose run --rm back npm run migrate`

- [ ] **Step 3: Test the full flow**

1. Open `http://localhost:5173`
2. Click the user icon in the top-right header
3. Click "Se connecter avec Google"
4. Authenticate with Google
5. Verify redirect back to the app with the user avatar displayed
6. Click avatar > verify dropdown shows name/email
7. Click "Se déconnecter" > verify the icon returns to generic state
8. Refresh the page > verify the user stays logged out
