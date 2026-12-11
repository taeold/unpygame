# Example: turn sourabhv/FlapPyBird into a browser-playable OCI container with 0 Python edits.
FROM ghcr.io/taeold/unpygame:latest
COPY . /app
ENV UNOCI_DISPLAY=288x512
