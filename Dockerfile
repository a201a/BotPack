FROM node:18-bullseye-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    python3 \
    pkg-config \
    libcairo2-dev \
    libpango1.0-dev \
    libjpeg-dev \
    libgif-dev \
    librsvg2-dev \
    tini \
  && rm -rf /var/lib/apt/lists/*

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY --chown=node:node . .
COPY --chown=root:root start-vercel.sh /usr/local/bin/start-bot
RUN chmod 0755 /usr/local/bin/start-bot

USER node

ENTRYPOINT ["tini", "-g", "--"]
CMD ["/usr/local/bin/start-bot"]
