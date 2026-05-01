# --- Stage 1: Builder ---
FROM python:3.12-slim AS builder

# Set working directory
WORKDIR /build

# Install build dependencies (if pandas/openpyxl require C extensions)
# RUN apt-get update && apt-get install -y --no-install-recommends gcc build-essential

COPY requirements.txt .

# Compile dependencies into wheels
RUN pip wheel --no-cache-dir --no-deps --wheel-dir /build/wheels -r requirements.txt

# --- Stage 2: Runtime (Production Image) ---
FROM python:3.12-slim

# Prevent Python from writing pyc files and buffering stdout
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Create a non-root user with an explicit UID/GID for strict security context
RUN groupadd -g 1000 appgroup && useradd -u 1000 -g appgroup -s /bin/bash -m appuser

WORKDIR /app

# Copy compiled wheels from the builder stage
COPY --from=builder /build/wheels /wheels
COPY --from=builder /build/requirements.txt .

# Install packages from wheels without reaching the network
RUN pip install --no-cache-dir /wheels/* && rm -rf /wheels

# Copy application source code
COPY src/ ./src/

# Enforce ownership
RUN chown -R appuser:appgroup /app

# Drop root privileges
USER appuser

# Expose standard port
EXPOSE 8000

# Start Uvicorn. --proxy-headers is CRITICAL to trust Azure's injected headers.
CMD ["uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers"]