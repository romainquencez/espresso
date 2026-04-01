FROM node:24-alpine

WORKDIR /opt/app

COPY package*.json ./

RUN npm i

EXPOSE 8000

CMD ["npm", "run", "dev"]
