# Example: turn tasdikrahman/spaceShooter into a browser-playable OCI container with 0 Python edits.
FROM ghcr.io/taeold/unpygame:latest
COPY spaceshooter /app
ENV UNOCI_DISPLAY=480x600
CMD ["python3", "/app/spaceShooter.py"]
