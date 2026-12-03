# ---- RAG Pipeline (FastAPI) ----
FROM python:3.11-slim

# Prevent Python from writing .pyc files and buffer stdout (better logs on Azure)
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# System deps needed by some ML wheels (torch/sentence-transformers)

# Install Python deps first (better layer caching on rebuilds)
COPY requirements.txt .
RUN pip install --no-cache-dir --default-timeout=120 --retries 10 torch --index-url https://download.pytorch.org/whl/cpu
RUN --mount=type=cache,target=/root/.cache/pip pip install --default-timeout=300 --retries 15 -r requirements.txt
# Copy application code
COPY . .

# Directory for uploaded PDFs (mount a volume here on Azure if you want persistence)
RUN mkdir -p /app/data
ENV HF_HOME=/tmp/hf
RUN chmod -R 777 /app

EXPOSE 8000

# Azure App Service / Container Apps sets $PORT; default to 8000 locally
ENV PORT=8000
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT}"]

