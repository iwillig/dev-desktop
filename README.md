# dev-desktop

Fedora Atomic desktop image based on Bluefin DX, tailored to an AMD
Ryzen 9 3900X and Radeon RX 580 (8 GB). Forked from the `dev-linux`
image recipe; the original laptop image remains separate.

## Hardware

- **Motherboard:** ASUS TUF GAMING X570-PLUS (WI-FI), revision X.0x
- **CPU:** AMD Ryzen 9 3900X (12 cores, 24 threads)
- **RAM:** 64 GiB DDR4 (approximately 62.7 GiB usable by Linux); module speed and configuration not yet verified
- **GPU:** AMD Radeon RX 580, 8 GiB VRAM

At the time of measurement, GPU VRAM usage was approximately 1.67 GiB,
leaving 6.33 GiB free. This is a snapshot of the running desktop, not a
fixed idle baseline; usage varies with running applications. The `/var/home`
filesystem had approximately 370 GiB free out of 464 GiB. Check current
usage with:

```sh
just usage
```

## Build and test

Edit `Containerfile.d/*.containerfile`, then run:

```sh
just assemble
just lint
just build
just test-fast
```

The generated `Containerfile` must be committed alongside its
fragments. A push to `main` runs CI, tests the resulting image, then
publishes `ghcr.io/iwillig/dev-desktop:latest`. CI may take longer
than the original image because llama.cpp is built from source.

## Node.js versions

The image includes Fedora Node.js, npm, pnpm, Yarn, TypeScript and its
language server. Fish provides the native `nvm.fish` version manager:

```fish
nvm install lts
nvm use lts
```

To select a default in new fish shells, run `set -U nvm_default_version lts`.
Upstream nvm is also available in login shells that read `/etc/profile`:
`nvm install --lts`. These are **separate implementations**: fish stores
versions under `~/.local/share/nvm` (or `$XDG_DATA_HOME/nvm`), while upstream
nvm uses `~/.nvm`; versions and defaults are not shared. Global npm packages
are specific to each installed Node version; the image-provided tools remain
available on PATH where not shadowed.

## llama.cpp (RX 580)

`125-llama-cpp.containerfile` builds pinned llama.cpp with
`GGML_VULKAN=ON` using Fedora's Vulkan SDK (`vulkan-headers`,
`vulkan-loader-devel`, `spirv-headers-devel`, `glslc`). The build
retains CPU support. The Vulkan runtime uses Mesa RADV, included in
Bluefin. GPU availability can only be verified on a machine with a
GPU; CI checks the Vulkan backend library and build dependencies but
cannot exercise RX 580 inference.

After switching to this image, verify on the desktop:

```sh
llama-cli --list-devices
llama-cli -m /path/to/model.gguf -ngl 99 -c 8192 -p 'Hello' -n 64
```

The first command should show `AMD Radeon RX 580 Series`. For
Qwen3.5-4B choose a GGUF quantization, not the Transformers
safetensors weights. Increase context size only after verifying VRAM
usage.

## Deployment

CI publishing does **not** change the running OS. After confirming the
image and its package visibility, stage it manually:

```sh
sudo bootc switch ghcr.io/iwillig/dev-desktop:latest
sudo reboot
```

If the new image fails, use `sudo bootc rollback && sudo reboot`. Do
not reboot or switch the host before checking the published build.


## Local Models (llmfit)

### Qwen3.5-2B

```sh
llama serve -hf unsloth/Qwen3.5-2B-GGUF:Q8_0
```

### Qwen3.5-35b-a3b

```sh
llama serve -hf unsloth/Qwen3.5-35B-A3B-GGUF:Q4_K_M
```
