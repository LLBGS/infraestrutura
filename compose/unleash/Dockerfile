FROM node:18-alpine as builder

RUN apk add --no-cache git python3 make g++

WORKDIR /
RUN git clone https://github.com/Unleash/unleash.git && cd unleash && npm install && npm run build

FROM node:18-alpine

RUN apk add --no-cache curl

WORKDIR /app

COPY --from=builder /unleash/dist ./dist
COPY --from=builder /unleash/node_modules ./node_modules
COPY --from=builder /unleash/package.json ./package.json

EXPOSE 3000

HEALTHCHECK --interval=10s --timeout=5s --retries=5 \
  CMD curl -f http://localhost:3000/health || exit 1

CMD ["node", "dist/server.js"]
