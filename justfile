# Start a shell in the dev container
up:
    docker compose run --rm dev

# Run claude in the dev container
claude *args:
    docker compose run --rm dev claude {{ args }}

# Stop and remove containers
down:
    docker compose down

# Build the dev container
build:
    docker compose build

# Rebuild without cache
rebuild:
    docker compose build --no-cache

# View logs
logs:
    docker compose logs -f

# Clean up containers, images, and volumes
clean:
    docker compose down --rmi local --volumes
