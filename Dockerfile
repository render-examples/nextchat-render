# NextChat on Render.
#
# Builds NextChat from a pinned upstream commit. The newest published image
# (v2.16.1) predates the fixes for an unauthenticated remote code execution
# bug in its MCP server actions (upstream issue #6757, PRs #6889 and #6921),
# so this template builds from source instead of pulling that image.
#
# To upgrade: set NEXTCHAT_COMMIT to a newer commit SHA from
# https://github.com/ChatGPTNextWeb/NextChat/commits/main and redeploy.

ARG NODE_IMAGE=node:20-alpine

FROM ${NODE_IMAGE} AS builder
ARG NEXTCHAT_COMMIT=1d3dc331512929a4b1d3e82354e72acce33b5c7a
# Upstream locks Next.js 14.1.1. 14.2.35 is the final 14.x release and
# includes the Next.js security fixes published since then.
ARG NEXT_VERSION=14.2.35

RUN apk add --no-cache libc6-compat
WORKDIR /app
RUN wget -qO- "https://codeload.github.com/ChatGPTNextWeb/NextChat/tar.gz/${NEXTCHAT_COMMIT}" \
      | tar xz --strip-components=1

# Upstream points yarn at a mirror in China; use the public npm registry.
RUN yarn config set registry https://registry.npmjs.org/ \
 && yarn install --frozen-lockfile --network-timeout 600000 \
 && yarn add "next@${NEXT_VERSION}" --exact --network-timeout 600000

ENV NEXT_TELEMETRY_DISABLED=1 \
    NODE_OPTIONS=--max-old-space-size=4096
RUN yarn build

FROM ${NODE_IMAGE} AS runner
WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=0.0.0.0

COPY --from=builder --chown=node:node /app/public ./public
COPY --from=builder --chown=node:node /app/.next/standalone ./
COPY --from=builder --chown=node:node /app/.next/static ./.next/static
COPY --from=builder --chown=node:node /app/.next/server ./.next/server
# MCP is off unless ENABLE_MCP=true. When on, NextChat writes its config here.
COPY --from=builder --chown=node:node /app/app/mcp/mcp_config.default.json ./app/mcp/mcp_config.json

USER node
# Next.js listens on $PORT, which Render sets.
CMD ["node", "server.js"]
