# ==========================================
# Stage 1: Builder
# We use this stage to compile dependencies
# ==========================================
FROM python:3.11-slim as builder

WORKDIR /app

# Install build tools (sometimes required by certain Python packages)
RUN apt-get update && apt-get install -y --no-install-recommends gcc

# Copy only the requirements file first to leverage Docker cache
COPY requirements.txt .

# Build wheels (compiled packages) instead of installing directly
RUN pip wheel --no-cache-dir --no-deps --wheel-dir /app/wheels -r requirements.txt

# ==========================================
# Stage 2: Runner (Production Image)
# This is the final, lightweight image
# ==========================================
FROM python:3.11-slim

WORKDIR /app

# Create a non-root user named "appuser" for security
RUN adduser --disabled-password --gecos '' appuser

# Copy the compiled wheels from the builder stage
COPY --from=builder /app/wheels /wheels
COPY --from=builder /app/requirements.txt .

# Install the wheels
RUN pip install --no-cache /wheels/*

# Copy the actual application code
COPY main.py .

# Change ownership of the app directory to our secure user
RUN chown -R appuser:appuser /app

# Switch to the non-root user
USER appuser

# Tell Docker which port the app will use
EXPOSE 8000

# The command to start the API
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]