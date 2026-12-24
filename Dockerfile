FROM node:20-bookworm-slim

ENV NODE_ENV=production

WORKDIR /app

# Native libraries required by the canvas package.
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    make \
    g++ \
    pkg-config \
    libcairo2-dev \
    libpango1.0-dev \
    libjpeg-dev \
    libgif-dev \
    librsvg2-dev \
    && rm -rf /var/lib/apt/lists/*

COPY package*.json ./
RUN npm ci --omit=dev

COPY . .

# Vercel supplies PORT; index.js uses it, with 2024 as a local fallback.
EXPOSE 8080

CMD ["node", "main.js"]
