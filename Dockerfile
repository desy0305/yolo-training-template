# Multi-stage Dockerfile for YOLO Training Template
# Stage 1: Base image with dependencies
FROM python:3.10-slim as base

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    libgomp1 \
    ffmpeg \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy requirements first for better caching
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Stage 2: Development image with bind mounts
FROM base as development

# Create directories for bind mounts
RUN mkdir -p /app/data /app/runs /app/models /app/.kaggle

# Copy application code
COPY . .

# Expose Streamlit port
EXPOSE 8501

# Default command for development
CMD ["streamlit", "run", "streamlit_app.py", "--server.address", "0.0.0.0"]

# Stage 3: Production image (isolated)
FROM base as production

# Copy application code
COPY . .

# Create non-root user for security
RUN useradd -m -u 1000 yolouser && \
    chown -R yolouser:yolouser /app

USER yolouser

# Expose Streamlit port
EXPOSE 8501

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:8501/_stcore/health')" || exit 1

CMD ["streamlit", "run", "streamlit_app.py", "--server.address", "0.0.0.0"]

# Stage 4: Training-only image
FROM base as training

COPY scripts/ ./scripts/
COPY preprocessing_config.yaml .

ENTRYPOINT ["python", "scripts/main.py"]

# Stage 5: Inference-only image
FROM base as inference

COPY scripts/inference.py ./scripts/
COPY scripts/__init__.py ./scripts/ 2>/dev/null || true

ENTRYPOINT ["python", "scripts/inference.py"]
