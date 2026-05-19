# Use the Python 3 official image
FROM python:3

# Run in unbuffered mode
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create and change to the app directory.
WORKDIR /app

# Install uv
ADD https://astral.sh/uv/install.sh /uv-installer.sh
RUN sh /uv-installer.sh && rm /uv-installer.sh
ENV PATH="/root/.local/bin:${PATH}"

# Copy dependencies setup
COPY pyproject.toml uv.lock ./

# Sync dependencies
RUN uv sync --frozen


# 1. Place the virtual environment's bin directory at the front of the PATH.
# This ensures Docker naturally finds 'gunicorn' and the correct 'python' binary.
ENV PATH="/app/.venv/bin:$PATH"

# Copy local code to the container image.
COPY . ./

EXPOSE 8000

# 2. Run the web service using clean syntax (no extra spaces)
CMD ["gunicorn", "main:app"]