# FinHub — Cloud Run Dockerfile
# Build: docker build --platform linux/amd64 -t finhub .
FROM python:3.11-slim

WORKDIR /app

# Install dependencies first (cached layer)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application
COPY . .

# Create data directory (overridden by GCS FUSE volume mount on Cloud Run)
RUN mkdir -p /data

# Use PORT env var that Cloud Run injects (default 8080)
ENV PORT=8080

# --workers 1 is REQUIRED for SQLite (no concurrent writers)
# --threads 4 handles concurrency within one process safely
CMD exec gunicorn app:app \
    --bind 0.0.0.0:$PORT \
    --workers 1 \
    --threads 4 \
    --timeout 120 \
    --access-logfile - \
    --error-logfile -
