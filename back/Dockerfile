FROM node:24-alpine

WORKDIR /opt/app

COPY . .

RUN npm ci --no-progress --quiet

EXPOSE 8000

CMD ["npm", "run", "dev"]
