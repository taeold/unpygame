# ARM64 Pygame-CE base image for running unmodified 2D Pygame games in the browser via unkernel + unoci.
FROM --platform=linux/arm64 python:3.15-slim

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PYGAME_HIDE_SUPPORT_PROMPT=1 \
    UNPYGAME_FB=1 \
    UNOCI_DISPLAY=640x480

RUN apt-get update && apt-get install -y --no-install-recommends \
      libasound2 \
      libfreetype6 \
      libjpeg62-turbo \
      libpng16-16 \
      fontconfig \
      fonts-dejavu-core \
      procps \
    && fc-cache -f \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir pygame-ce numpy pillow pymunk \
    && rm -rf /usr/local/lib/python3.15/site-packages/pygame/docs \
              /usr/local/lib/python3.15/site-packages/pygame/tests \
              /usr/local/lib/python3.15/site-packages/numpy/tests \
              /usr/local/lib/python3.15/site-packages/pymunk/tests \
              /usr/local/lib/python3.15/site-packages/pymunk/examples \
              /usr/local/lib/python3.15/ensurepip \
              /usr/local/lib/python3.15/idlelib \
              /usr/local/lib/python3.15/tkinter \
              /usr/local/lib/python3.15/turtledemo \
              /usr/local/lib/python3.15/pydoc_data \
              /usr/local/lib/python3.15/unittest \
              /usr/share/doc /usr/share/man /usr/share/locale

COPY sitecustomize.py /usr/local/lib/python3.15/site-packages/sitecustomize.py
COPY sample/ /app/

# Precompile stdlib + site-packages + sample .pyc bytecode at build time (~3.5x faster cold start in WASM).
# Intentionally does NOT set PYTHONDONTWRITEBYTECODE=1 so child `pip install` precompiles .pyc too.
RUN python3 -m compileall -q /usr/local/lib/python3.15 /app \
    && (useradd -m -s /bin/sh user || true)

WORKDIR /app
CMD ["python3", "/app/main.py"]
