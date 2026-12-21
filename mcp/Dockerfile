FROM node:22-bookworm-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY package.json package-lock.json ./
RUN npm ci

COPY tsconfig.json ./
COPY src ./src
RUN npm run build

# Optional: enables shadowschema_explore_target inside the container
RUN npx playwright install --with-deps chromium

# The runtime only executes `node dist/index.js`; drop the bundled npm/npx/corepack/yarn
# (and their vulnerable bundled dependencies) now that the build steps are done.
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
    /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack \
    /usr/local/bin/yarn /usr/local/bin/yarnpkg /opt/yarn-* \
    && rm -rf /root/.npm

ENV SHADOWSCHEMA_EXPORT_URL=http://host.docker.internal:38081
ENV SHADOWSCHEMA_PROXY_URL=http://host.docker.internal:38080

CMD ["node", "dist/index.js"]