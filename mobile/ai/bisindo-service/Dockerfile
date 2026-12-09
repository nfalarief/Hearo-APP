FROM python:3.11-slim
WORKDIR /app

# Required by OpenCV and non-root cloud runtimes (e.g. Hugging Face Spaces).
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    HOME=/tmp \
    YOLO_CONFIG_DIR=/tmp/Ultralytics \
    MPLCONFIGDIR=/tmp/matplotlib \
    ENABLE_OBJECT_DETECTION=false \
    PRELOAD_MODELS=true \
    HOST=0.0.0.0 \
    PORT=7860

COPY requirements.txt .
RUN pip install --no-cache-dir --index-url https://download.pytorch.org/whl/cpu torch torchvision \
    && pip install --no-cache-dir -r requirements.txt gunicorn \
    && pip uninstall -y opencv-python \
    && pip install --no-cache-dir opencv-python-headless>=4.8.0

COPY . .
EXPOSE 7860

CMD ["sh", "-c", "gunicorn -w 1 --threads 4 --timeout 120 -b 0.0.0.0:${PORT:-7860} app:app"]
