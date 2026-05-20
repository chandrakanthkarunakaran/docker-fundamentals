# Docker Fundamentals

A visit-counter web app (Flask + Redis) that teaches Docker fundamentals through
heavily-commented files. Each concept is explained inline where it is used.

## Project structure

```
.
├── app.py                  # Flask app — reads ENV vars, writes to Redis
├── requirements.txt
├── Dockerfile              # Core fundamentals: FROM → CMD (read top to bottom)
├── Dockerfile.multistage   # Multi-stage builds — smaller production images
├── docker-compose.yml      # Services, volumes, networks, healthchecks
├── .env.example            # Environment variable template
└── .dockerignore           # Keeps secrets and noise out of the build context
```

## Concepts covered

| Concept | Where to look |
|---|---|
| `FROM`, `LABEL`, `ENV`, `WORKDIR` | [Dockerfile](Dockerfile) lines 1-45 |
| `COPY`, layer caching | [Dockerfile](Dockerfile) lines 46-65 |
| `RUN`, `EXPOSE`, `HEALTHCHECK`, `CMD` | [Dockerfile](Dockerfile) lines 66-end |
| Multi-stage builds | [Dockerfile.multistage](Dockerfile.multistage) |
| Services, ports, depends_on | [docker-compose.yml](docker-compose.yml) |
| Named volumes (persistence) | [docker-compose.yml](docker-compose.yml) |
| Custom networks (DNS by name) | [docker-compose.yml](docker-compose.yml) |
| Environment variables | [.env.example](.env.example) + compose |
| Build context exclusions | [.dockerignore](.dockerignore) |

---

## Quick start

```bash
# 1. Copy and edit environment variables
cp .env.example .env

# 2. Build images and start all services
docker compose up --build

# 3. Open http://localhost:8080 — refresh to see the counter increment
```

---

## Essential commands (cheat sheet)

### Images
```bash
docker build -t myapp .                    # build image from Dockerfile
docker build -f Dockerfile.multistage .    # use a specific Dockerfile
docker images                              # list local images
docker rmi myapp                           # remove an image
docker image prune                         # remove dangling images
```

### Containers
```bash
docker run -p 8080:5000 myapp             # run, map host 8080 → container 5000
docker run -d myapp                        # run detached (background)
docker run -e APP_TITLE="Hi" myapp        # pass environment variable
docker run --rm myapp                      # auto-remove container on exit
docker ps                                  # list running containers
docker ps -a                               # include stopped containers
docker stop <id>                           # graceful stop (SIGTERM)
docker rm <id>                             # remove stopped container
docker logs <id>                           # view container stdout/stderr
docker exec -it <id> bash                  # open shell inside container
docker inspect <id>                        # full container metadata (JSON)
```

### Volumes
```bash
docker volume ls                           # list volumes
docker volume inspect <name>               # volume details + mount path
docker volume rm <name>                    # delete a volume
docker run -v mydata:/data myapp           # named volume
docker run -v $(pwd)/app.py:/app/app.py myapp  # bind mount
```

### Networks
```bash
docker network ls                          # list networks
docker network inspect app-network         # see which containers are connected
docker network create mynet                # create a custom network
docker run --network mynet myapp           # attach container to network
```

### Compose
```bash
docker compose up --build                  # build + start
docker compose up -d                       # start detached
docker compose down                        # stop and remove containers
docker compose down -v                     # also remove volumes
docker compose logs -f web                 # follow logs for the web service
docker compose exec web bash               # shell into the web container
docker compose ps                          # status of all services
```

---

## Key mental models

**Image vs Container**
An image is a read-only blueprint (like a class). A container is a running
instance of that image (like an object). Many containers can run from one image.

**Layers and caching**
Every `RUN`, `COPY`, and `ADD` instruction creates a new layer. Layers are
cached — Docker only rebuilds from the first changed layer downward. Put things
that change rarely (dependencies) before things that change often (source code).

**Volumes vs bind mounts**
- *Named volume* (`redis-data:/data`) — Docker manages the storage location.
  Data persists across container restarts. Use for databases.
- *Bind mount* (`./app.py:/app/app.py`) — maps a host path directly. Use for
  live code reloading during development.

**Networks and DNS**
Containers on the same Docker network can reach each other by **service name**.
`web` connects to Redis at hostname `redis` — no IPs or ports in the hostname.
