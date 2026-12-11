# unpygame

Run unmodified desktop 2D Pygame games in the browser on [unkernel](https://github.com/pithings/unkernel) and [unoci.dev](https://unoci.dev) — no `pygbag`, no `asyncio` rewrite.

## What's in `ghcr.io/taeold/unpygame`

- `python:3.15-slim` (`linux/arm64`) with precompiled `.pyc` stdlib & site-packages bytecode
- Preinstalled native `aarch64` wheels: `pygame-ce`, `numpy`, `pillow`, `pymunk`
- Transparent `/dev/fb0` + Linux `evdev` + ALSA bridge in `sitecustomize.py` (zero-copy 32-bit framebuffer blit)

## Package your existing Pygame game

Add a 2-line `Dockerfile` to your game folder:

```dockerfile
FROM ghcr.io/taeold/unpygame
COPY . /app
```

Build and push an `arm64` image:

```sh
docker buildx build --platform linux/arm64 -t ghcr.io/you/my-game:latest --push .
```

## Embed on your site

```js
import { createKernel, createAudioOut, domCodeToLinux } from "unkernel/web";

const canvas = document.querySelector("canvas");
const ctx = canvas.getContext("2d");
const vm = await createKernel({
  distro: "https://unoci.dev/v0/ghcr.io/taeold/unpygame:latest",
  display: { width: 640, height: 480 },
  sound: createAudioOut(),
  worker: true,
});

canvas.onkeydown = (e) => { const k = domCodeToLinux(e.code); if (k) vm.evdev.key(k, true); };
canvas.onkeyup   = (e) => { const k = domCodeToLinux(e.code); if (k) vm.evdev.key(k, false); };

(function draw() {
  const f = vm.frame();
  if (f) ctx.putImageData(new ImageData(new Uint8ClampedArray(f.data), f.width, f.height), 0, 0);
  requestAnimationFrame(draw);
})();

await vm.spawn("python3", ["/app/main.py"], { user: "root", cwd: "/app" });
```

Supports standard 2D Pygame games (`SDL_Surface`, sprites, fonts, `numpy`/`pillow`/`pymunk`, ALSA audio). `pygame.OPENGL` / `moderngl` shaders are not supported.
