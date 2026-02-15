FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    libssl-dev \
    libffi-dev \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better caching
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY pylightning/ ./pylightning/
COPY pylightning-cli ./
COPY config.example.ini ./config.ini

# Make CLI executable
RUN chmod +x pylightning-cli

# Create data directory
RUN mkdir -p /data

# Expose ports
# 9735: Lightning Network P2P
# 8080: REST API
# 10009: gRPC API
EXPOSE 9735 8080 10009

# Set environment variables
ENV PYTHONUNBUFFERED=1
ENV PYLIGHTNING_DATA_DIR=/data

# Run the node
CMD ["python", "-m", "pylightning.node"]
