"""Default sample game bundled in ghcr.io/taeold/unpygame.

Runs official pygame.examples.aliens when the base image is booted directly.
Derived game containers overwrite /app with `COPY . /app`.
"""
import pygame.examples.aliens as demo

if __name__ == "__main__":
    demo.main()
