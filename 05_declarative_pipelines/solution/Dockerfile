FROM node:24-alpine AS builder

WORKDIR /build

COPY . .

RUN npm install

RUN npm run build

FROM node:24-alpine AS application

WORKDIR /opt/app

COPY package.json .

COPY package-lock.json .

COPY --from=builder /build/app .

RUN npm ci --omit=dev

CMD ["node", "app.js"]