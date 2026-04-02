FROM node:24-alpine AS back

WORKDIR /opt/app

COPY ./back .

RUN npm ci --no-progress --quiet && \
    npm run build

# Stage final
FROM node:24-alpine

WORKDIR /opt/app

COPY --from=back /opt/app/dist ./dist
COPY --from=back /opt/app/package.json .
COPY --from=back /opt/app/node_modules ./node_modules

EXPOSE 8000

CMD ["node", "dist/server.js"]