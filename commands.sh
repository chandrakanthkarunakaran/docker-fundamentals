#!/usr/bin/env bash
# Docker Fundamentals — command reference
# Run individual lines, or source the file and call functions.

# ── simple/ — self-contained, no pip, no external services ───────────────────

cd simple
docker build -t simple-server .                        # build (no pip install step)
docker run --rm -p 8000:8000 simple-server             # run, open http://localhost:8000
docker run --rm -p 8000:8000 -e APP_ENV=dev simple-server  # override env var
docker run --rm -p 9000:8000 -e PORT=8000 simple-server    # remap host port
cd ..

# ── Images ───────────────────────────────────────────────────────────────────

docker build -t demo:single .                          # build from ./Dockerfile
docker build -f Dockerfile.multistage -t demo:multistage .  # build from a specific file
docker images demo                                     # list images named "demo"
docker images                                          # list all local images
docker image inspect demo:single                       # full metadata (JSON)
docker image prune                                     # remove dangling (untagged) images
docker rmi demo:single                                 # remove a specific image

# ── Containers ───────────────────────────────────────────────────────────────

docker run -p 8080:5000 demo:single                    # run, map host:container ports
docker run -d -p 8080:5000 --name app demo:single      # run detached with a name
docker run --rm -p 8080:5000 demo:single               # auto-remove on exit
docker run -e APP_TITLE="My App" -p 8080:5000 demo:single  # override env var

docker ps                                              # list running containers
docker ps -a                                           # include stopped containers
docker stop app                                        # graceful stop (SIGTERM)
docker start app                                       # restart a stopped container
docker rm app                                          # remove a stopped container
docker rm -f app                                       # force-remove a running container

docker logs app                                        # stdout/stderr of a container
docker logs -f app                                     # follow (stream) logs
docker exec -it app bash                               # open a shell inside container
docker inspect app                                     # full container metadata (JSON)
docker stats                                           # live CPU / memory usage

# ── Volumes ──────────────────────────────────────────────────────────────────

docker run -v mydata:/data demo:single                 # named volume (persists)
docker run -v "$(pwd)/app.py:/app/app.py" demo:single  # bind mount (host path)

docker volume ls                                       # list all volumes
docker volume inspect redis-data                       # volume details + host path
docker volume rm redis-data                            # delete a volume
docker volume prune                                    # remove all unused volumes

# ── Networks ─────────────────────────────────────────────────────────────────

docker network ls                                      # list networks
docker network create app-network                      # create a custom bridge network
docker network inspect app-network                     # see connected containers
docker run --network app-network demo:single           # attach container to network
docker network rm app-network                          # remove a network
docker network prune                                   # remove unused networks

# ── Compose ──────────────────────────────────────────────────────────────────

docker compose up --build                              # build images + start all services
docker compose up -d                                   # start detached
docker compose down                                    # stop + remove containers
docker compose down -v                                 # also remove named volumes
docker compose ps                                      # status of each service
docker compose logs -f web                             # follow logs for one service
docker compose exec web bash                           # shell into a running service
docker compose build --no-cache                        # rebuild without cache

# ── Multi-stage size comparison ───────────────────────────────────────────────

docker build -f Dockerfile            -t demo:single     .
docker build -f Dockerfile.multistage -t demo:multistage .
docker images demo                                     # compare DISK USAGE column

# ── Volume data — accessing files written by the container ───────────────────

# After `docker compose up --build`, visit http://localhost:8080 a few times,
# then read the log file the container wrote — directly on the host:
cat logs/visits.log

# Tail live updates as the container writes them:
tail -f logs/visits.log

# The same file path inside the container:
docker compose exec web cat /app/logs/visits.log

# Wipe the log file from the host (container will recreate it on next visit):
rm logs/visits.log

# ── Cleanup ───────────────────────────────────────────────────────────────────

docker system df                                       # show disk usage summary
docker system prune                                    # remove stopped containers, unused networks, dangling images
docker system prune -a                                 # also remove unused images (not just dangling)
docker system prune -a --volumes                       # nuclear option: everything unused
