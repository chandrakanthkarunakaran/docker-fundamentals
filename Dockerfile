# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 1 — FROM: every image starts from a base image.
# "python:3.13-slim" is the official Python image using Debian slim (small footprint).
# Tag your base image — never use "latest" in production.
# ─────────────────────────────────────────────────────────────────────────────
FROM python:3.13-slim

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 2 — LABEL: metadata attached to the image (searchable with
# `docker inspect`). Useful for ownership, versioning, and CI pipelines.
# ─────────────────────────────────────────────────────────────────────────────
LABEL maintainer="you@example.com"
LABEL version="1.0"
LABEL description="Docker Fundamentals demo app"

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 3 — ENV: sets environment variables baked into the image.
# Available at build-time AND runtime.  Override at runtime with:
#   docker run -e APP_TITLE="My App" ...
# ─────────────────────────────────────────────────────────────────────────────
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_TITLE="Docker Fundamentals"

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 4 — WORKDIR: sets the working directory inside the container.
# All subsequent COPY / RUN / CMD instructions operate relative to this path.
# Docker creates the directory if it doesn't exist.
# ─────────────────────────────────────────────────────────────────────────────
WORKDIR /app

# ─────────────────────────────────────────────────────────────────────────────
# SINGLE-STAGE PROBLEM — build tools that compile Pillow's C extensions must be
# installed here.  Because this is a single-stage build, gcc and the dev
# headers are baked into EVERY layer that follows — they can never be removed.
# They bloat the final image even though they are useless at runtime.
# Compare the size of this image against Dockerfile.multistage to see the cost.
# ─────────────────────────────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libjpeg-dev \
    zlib1g-dev \
 && rm -rf /var/lib/apt/lists/*

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 5 — COPY & layer caching.
# Docker builds images in layers — each instruction is a cached layer.
# Copy requirements FIRST (changes rarely) so pip install is cached.
# Only re-runs when requirements.txt actually changes.
# ─────────────────────────────────────────────────────────────────────────────
COPY requirements.txt .

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 6 — RUN: executes a shell command during the BUILD phase.
# The result is committed as a new layer.
# --no-cache-dir  → no pip cache stored in the layer (keeps image smaller).
# --no-binary Pillow → force source compilation so gcc/libjpeg-dev are actually
#                      used, making the build-tool bloat real and measurable.
# ─────────────────────────────────────────────────────────────────────────────
RUN pip install --no-cache-dir --no-binary Pillow -r requirements.txt

# Copy the rest of the source code (changes often — placed after pip install
# so code edits don't invalidate the expensive dependency layer).
COPY . .

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 7 — EXPOSE: documents which port the app listens on.
# This is documentation only — it does NOT publish the port to the host.
# Use `docker run -p 8080:5000` to actually map host:container ports.
# ─────────────────────────────────────────────────────────────────────────────
EXPOSE 5000

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 8 — HEALTHCHECK: Docker polls this command to decide if the
# container is "healthy". Shown in `docker ps` and used by orchestrators
# (Compose, Swarm, Kubernetes) to restart unhealthy containers.
# ─────────────────────────────────────────────────────────────────────────────
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')"

# ─────────────────────────────────────────────────────────────────────────────
# FUNDAMENTAL 9 — CMD: the default command run when the container starts.
# Only one CMD per Dockerfile (last one wins).
# Can be overridden at runtime: `docker run <image> python other_script.py`
# Use exec form ["cmd", "arg"] (not shell form) so signals reach the process.
# ─────────────────────────────────────────────────────────────────────────────
CMD ["python", "app.py"]
