FROM node:24-alpine

WORKDIR /opt/app

COPY . .

RUN npm ci --no-progress --quiet

EXPOSE 5173

CMD ["npm", "run", "dev"]
