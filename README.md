# dev-desktop

Fedora Atomic desktop image based on Bluefin DX, tailored to an AMD
Ryzen 9 3900X and Radeon RX 580 (8 GB). Forked from the `dev-linux`
image recipe; the original laptop image remains separate.

## Hardware

- **Motherboard:** ASUS TUF GAMING X570-PLUS (WI-FI), revision X.0x
- **CPU:** AMD Ryzen 9 3900X (12 cores, 24 threads)
- **RAM:** 64 GiB DDR4 (approximately 62.7 GiB usable by Linux); module speed and configuration not yet verified
- **GPU:** AMD Radeon RX 580, 8 GiB VRAM

See [HARDWARE.md](HARDWARE.md) for the detailed hardware inventory,
including storage, networking and connected peripherals.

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

## Desktop health dashboard

Run `desktop-health` to watch CPU load, memory, filesystem usage, and available
CPU, GPU, SSD and fan sensors; it refreshes every two seconds. Press Ctrl+C to
exit, or run `desktop-health --once` for one snapshot. Sensor availability
varies by hardware and permissions. The dashboard marks CPU Tctl at 85/90°C,
GPU edge at 85/94°C, and SSD composite at 70/85°C as warm/high, respectively.
These conservative display thresholds are not failure predictions; missing
sensors are reported as unavailable. CPU chiplet temperatures are not per-core
readings, and component power readings do not measure total wall consumption.
For a whole-tower electricity measurement use a plug-in power meter. This is an
on-demand display with visual warnings, not a background monitor or notification service.

## Tailscale

Bluefin already includes the Tailscale client and daemon, with `tailscaled`
enabled at boot; no separate installer or package is needed. To join a tailnet,
run the following on the deployed host and follow the authentication URL:

```sh
sudo tailscale up
tailscale status
tailscale ip
```

The daemon stores its identity on the host, not in this image. Joining a
tailnet does not itself enable SSH, Tailscale SSH, subnet routing, or exit-node
advertising. Configure any of those separately after reviewing tailnet access
controls; see the [Tailscale Linux guide](https://tailscale.com/docs/install/linux).
Tailscale sends connectivity logs by default, as described in that guide.

## Logseq

The image includes the upstream DB-version desktop nightly, extracted from its
AppImage (not Flatpak), and the official npm `@logseq/cli`. Launch **Logseq
(DB nightly)** from the app menu; use `logseq --help` for the CLI. The CLI's
npm release supports DB graphs, not the Markdown/Org graphs used by the older
Flathub desktop. Its published instructions describe enabling the desktop's
HTTP API server and using an API token for in-app graph commands.

The DB desktop is beta: upstream warns of possible data loss. Use a test graph
and keep backups. This particular nightly and npm CLI version have not been
verified together against a real graph; back up data before trying them. The
nightly release is mutable and its asset may disappear: update the asset ID and
SHA-256 in `Containerfile.d/036-logseq.containerfile` together when upgrading,
and the CLI version in `Containerfile.d/060-languages.containerfile`. Rebuild
and deploy the image for updates; these image-owned files cannot self-update.

## ngrok

The image includes the ngrok agent in `/usr/bin/ngrok`, pinned by release asset
and SHA-256 in `Containerfile.d/032-ngrok.containerfile`. To upgrade it, update
its version, asset ID and checksum from the [release archive](https://ngrok.com/download/archive/ngrok/ngrok-v3/stable/ngrok_archive),
then rebuild the image. Do not use the agent's self-updater on the immutable OS.

After deploying, add your [authtoken](https://dashboard.ngrok.com/get-started/your-authtoken)
locally with `ngrok config add-authtoken YOUR_AUTHTOKEN`; never commit the token.
Run `ngrok http 8080` (substitute your app's port) to create a public endpoint;
stop it with Ctrl+C. No tunnel starts automatically. Only expose services you
intend to make public and configure access controls as appropriate.

## AWS Emulator

The image includes AWS CLI v2 and AWS Emulator, pinned in
`Containerfile.d/033-aws-emulator.containerfile`. The emulator is an on-demand
local process. To run it automatically at boot as your user, after deploying the
image run:

```sh
systemctl --user enable --now aws-emulator.service
sudo loginctl enable-linger "$USER"
systemctl --user status aws-emulator.service
```

The service starts with telemetry disabled, listens on localhost, and restarts
after a failure. Lingering lets your user service start before login and remain
running after logout. Only enable it for one user per machine: each instance
uses port 9297. To stop it or opt out, use `systemctl --user stop
aws-emulator.service` or `systemctl --user disable --now aws-emulator.service`.
Alternatively, leave the service disabled and start `aws-emulator --telemetry
off` manually.

Run commands through `aws-emulator-run`, which scopes the
local endpoint, generated credentials and certificate to that command:

```sh
aws-emulator-run aws s3api create-bucket --bucket my-local-bucket
aws-emulator-run aws s3api list-buckets
aws-emulator-run npm test
```

The helper supports Bash, fish and other shells because it runs as a separate
program. It defaults to port 9297; for `aws-emulator -p 9300`, prefix commands
with `AWS_EMULATOR_PORT=9300` in Bash, or use `env AWS_EMULATOR_PORT=9300`
in fish. It clears common inherited AWS credentials and service endpoint
variables, sets the emulator CA for the AWS CLI and Node.js, and does not
modify your shell or AWS configuration. Other SDKs may require additional
[certificate or hostname configuration](https://docs.aws.amazon.com/emulator/latest/userguide/point-sdk-to-emulator.html).
Application-specific endpoints or explicit credentials can override these
settings: verify the application actually targets the emulator and avoid real
credentials in test jobs. For tests in containers, `127.0.0.1` refers to the
container, not the host; networking and certificate access need separate setup.

The emulator listens on localhost and creates per-run credentials and a CA in
`~/.aws/emulator/<port>/`. All emulated resources are in memory and disappear whenever the emulator stops
or restarts, including after a crash or reboot. Recreate fixtures on each run. AWS says IAM policy
behavior and service fidelity are limited, so also test important behavior
against AWS. Telemetry is enabled by default upstream; the command above opts
out. See [AWS Emulator documentation](https://docs.aws.amazon.com/emulator/latest/userguide/getting-started.html).
The RPM adds roughly 1.2 GiB uncompressed. For upgrades, verify the new AWS
signature and update the pinned version and SHA-256 together; AWS publishes
security fixes only for the latest release.

## Herdr

The image also includes the original Herdr TUI, launched with `herdr`. It uses
a separate server from Herdr Core, so its terminals and agents do not appear in
the desktop app. Its version and checksum are pinned in
`Containerfile.d/035-herdr-core.containerfile`. If you previously installed it
in `~/.local/bin`, that copy may take precedence over the image binary; use
`type -a herdr` to check.

### Herdr Core

The image includes the native `herdr-core` runtime, `hc` CLI and Herdr desktop
app, pinned in `Containerfile.d/035-herdr-core.containerfile`. Launch Herdr
from the app menu or with `herdr-app`. Update each version and SHA-256 together
and rebuild the image; image-owned binaries cannot update themselves in place.

Herdr's release app enables usage telemetry by default; it can be disabled in
its settings. See [Herdr's privacy policy](https://herdr.dev/privacy/).

To start the core for your own account at login and boot, after deploying the
image run these commands as that user:

```sh
systemctl --user enable --now herdr-core-start.service
sudo loginctl enable-linger "$USER"
hc server status
```

Lingering starts your user manager at boot and keeps it running after logout.
The unit is an opt-in one-shot starter, not a process supervisor: it does not
monitor crashes, and its active status alone does not prove the core is running.
Use `hc server status` to check; normal hc commands can start a stopped core.
Stopping the unit does not stop Herdr. A reboot ends running programs; Herdr's
optional kept-terminal recovery starts a new shell, not the original task.

Herdr can execute commands and access files as your user. Its local socket is
not a network service; remote connections use SSH with the remote account's
privileges. This image does not enable SSH or change firewall rules for Herdr.
Only grant SSH access to trusted clients and review
[upstream security guidance](https://github.com/herdrdev/herdr-core/blob/master/docs/security.md)
before connecting machines. Terminal history can contain secrets.

## Moshi and Herdr Core

The image includes `moshi-hook` and its `moshi` alias, pinned in
`Containerfile.d/036-moshi-hook.containerfile`. Update the version and SHA-256
and rebuild the image rather than using `moshi-hook update` on image-owned
binaries. The image does not start the daemon, pair devices, install agent hooks,
or change SSH or firewall settings.

After deploying, start the per-user daemon and pair Moshi on your phone using
[the Moshi setup guide](https://getmoshi.app/docs/install):

```sh
moshi-hook service install
moshi-hook host setup
moshi-hook doctor
moshi-hook mux ls --json
```

`host setup` can configure SSH access; review its prompts before accepting.
Keep pairing tokens private. For access away from home, connect the phone and
host to the same Tailscale network and use the host's Tailscale address. The
host still needs SSH access and appropriate firewall rules. Install agent hooks
with `moshi-hook install` only if wanted; it modifies agent configuration.
The daemon and a running Herdr Core are required for Moshi to list Core spaces;
see [Herdr Core in Moshi](https://getmoshi.app/docs/herdr-core).

## Zoom

The image includes Zoom's native Linux RPM, pinned by version and SHA-256 in
`Containerfile.d/070-apps.containerfile`. Update both when upgrading Zoom;
updates are delivered through rebuilt OS images, not Zoom's in-app updater.
The image stores Zoom under `/usr/lib/zoom` and creates its expected
`/opt/zoom` link at boot. An existing `/var/opt/zoom` will not be replaced
and must be moved aside manually if it conflicts. Verify the desktop client,
meeting links, microphone, camera and screen sharing after deployment.

## Node.js versions

The image includes Fedora Node.js 24, npm, Yarn, TypeScript and its
language server. Corepack provides `pnpm` and `pnpx` and selects the version
specified by each project's `packageManager` field, downloading it into the
user's cache on first use. Fish also provides the native `nvm.fish` version
manager:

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

### oneproject/common

The Debian/Ubuntu `scripts/bootstrap-linux.sh` is not suitable for this Fedora
Atomic image. The Bluefin base supplies Docker and Compose; verify that the
existing daemon is accessible with `docker info`. Access to a rootful Docker
daemon is effectively root access. In the common checkout, `node --version`
should report 24.x and `pnpm --version` should report the version in its
`packageManager` field (currently 10.34.5). A Node version selected with nvm
can override the system Node. The Docker development stack also needs the
project's environment files and a `TIPTAP_PRO_TOKEN`; follow its setup
instructions. The stack uses a privileged Docker-in-Docker service.

## llama.cpp (RX 580)

`125-llama-cpp.containerfile` builds pinned llama.cpp with
`GGML_VULKAN=ON` using Fedora's Vulkan SDK (`vulkan-headers`,
`vulkan-loader-devel`, `spirv-headers-devel`, `glslc`). The build
retains CPU support and targets the Ryzen 3900X's AVX2 instruction set rather
than automatically targeting the build host; AVX-512 is disabled. The Vulkan
runtime uses Mesa RADV, included in Bluefin. GPU availability can only be verified on a machine with a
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

### Qwen3.5-4b

```sh
llama serve -hf unsloth/Qwen3.5-4B-GGUF:Q6_K
```

### Qwen3.5-35b-a3b

```sh
llama serve -hf unsloth/Qwen3.5-35B-A3B-GGUF:Q4_K_M
```
