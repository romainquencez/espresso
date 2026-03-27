FROM node:24-alpine

WORKDIR /opt/app

COPY package.json package-lock.json* ./

RUN npm i

COPY . .

EXPOSE 8000

CMD ["npm", "run", "dev"]
