# ==============================================================================
# Stage 1: Build Release
# ==============================================================================
FROM hexpm/elixir:1.18.1-erlang-27.2-alpine-3.21.0 AS build

# Install build essentials, git, and Node.js for npm packages (cytoscape)
RUN apk add --no-cache build-base git nodejs npm

WORKDIR /app

# Install Hex and Rebar
RUN mix local.hex --force && mix local.rebar --force

ENV MIX_ENV=prod

# Install Elixir dependencies
COPY mix.exs mix.lock ./
RUN mix deps.get --only prod
RUN mix deps.compile

# Install npm asset dependencies (cytoscape, cytoscape-dagre)
COPY assets/package.json assets/package-lock.json ./assets/
RUN npm ci --prefix assets

# Copy configuration and source code
COPY config config
COPY priv priv
COPY lib lib
COPY assets assets

# Compile and digest static assets
RUN mix assets.deploy

# Build the release
RUN mix release

# ==============================================================================
# Stage 2: Runtime Container
# ==============================================================================
FROM alpine:3.21.0 AS app

RUN apk add --no-cache libstdc++ openssl ncurses-libs curl bash

# Create non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

COPY --chown=appuser:appgroup --from=build /app/_build/prod/rel/boundary_visualizer ./
COPY --chown=appuser:appgroup entrypoint.sh ./

RUN chmod +x entrypoint.sh

USER appuser

ENV HOME=/app
ENV MIX_ENV=prod
ENV PHX_SERVER=true
ENV PORT=4000

EXPOSE 4000

HEALTHCHECK --interval=10s --timeout=5s --retries=5 \
  CMD curl -f http://localhost:4000/api/health || exit 1

ENTRYPOINT ["/app/entrypoint.sh"]
CMD ["start"]
