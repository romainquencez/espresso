FROM node:24-alpine

WORKDIR /opt/app

COPY . .

RUN npm i

EXPOSE 5173

CMD ["npm", "run", "dev"]
