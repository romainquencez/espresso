# Stage front VueJS
FROM node:24-alpine AS front

WORKDIR /opt/app

ARG TITLE
ARG DESCRIPTION
ARG URL
ARG THEME_COLOR_LIGHT
ARG THEME_COLOR_DARK
ARG VERSION
ARG API_URL

ENV VITE_TITLE=$TITLE \
    VITE_DESCRIPTION=$DESCRIPTION \
    VITE_URL=$URL \
    VITE_THEME_COLOR_LIGHT=$THEME_COLOR_LIGHT \
    VITE_THEME_COLOR_DARK=$THEME_COLOR_DARK \
    VITE_VERSION=$VERSION \
    VITE_API_URL=$API_URL

COPY ./front .

RUN npm ci --no-progress --quiet && \
    npm run build-only

# Stage back Fastify
FROM node:24-alpine AS back

WORKDIR /opt/app

COPY ./back .

RUN npm ci --no-progress --quiet && \
    npm run build

# Stage final
FROM node:24-alpine

WORKDIR /opt/app

COPY --from=back /opt/app/dist ./dist
COPY --from=back /opt/app/node_modules ./node_modules
COPY --from=front /opt/app/dist ./dist/html

EXPOSE 8000

CMD ["node", "dist/server.js"]