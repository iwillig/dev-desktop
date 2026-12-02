# generated — edit Containerfile.d/*.containerfile instead
ARG BASE_IMAGE="ghcr.io/ublue-os/bluefin-dx"
ARG TAG="stable"

FROM ${BASE_IMAGE}:${TAG}
# ── Desktop hardware: AMD Ryzen 9 3900X + Radeon RX 580 ─────────────────────
# Mesa RADV supplies the Vulkan runtime for the GPU (already in Bluefin).
# Do not install Framework laptop / Intel-specific services here.
# ── Developer tooling ────────────────────────────────────────────────────────
# rpm-ostree doesn't support @group syntax in container builds; use dnf5
RUN dnf5 group install -y development-tools && dnf5 clean all && \
    ostree container commit

RUN rpm-ostree install \
    emacs \
    python3 \
    neovim \
    tmux \
    pandoc \
    plantuml \
    aspell \
    aspell-en \
    texlive-latex \
    texlive-latex-bin \
    texlive-collection-latexrecommended \
    texlive-collection-xetex \
    fish \
    alacritty \
    firefox \
    sqlite-devel \
    stow \
    gitleaks \
    the_silver_searcher \
    rlwrap \
    xclip \
    fd-find \
    bat \
    eza \
    zoxide \
    fzf \
    jq \
    yq \
    httpie \
    ripgrep \
    btop \
    tldr \
    fossil \
    ShellCheck \
    && ostree container commit

# /var is not part of the bootc image: keep the prebuilt format in the
# immutable TeX tree so Pandoc can find it even with a fresh user home.
RUN TEXMFSYSVAR=/usr/share/texlive/texmf-dist fmtutil-sys --byfmt xelatex && \
    mktexlsr /usr/share/texlive/texmf-dist && \
    ostree container commit

# Kitty — Fedora package, installed with dnf5
RUN dnf5 install -y kitty && dnf5 clean all && \
    ostree container commit

# GitHub CLI — official RPM repo; not in Fedora repos
RUN curl -fsSL https://cli.github.com/packages/rpm/gh-cli.repo \
      -o /etc/yum.repos.d/gh-cli.repo && \
    dnf5 install -y gh && \
    dnf5 clean all && \
    ostree container commit

# Set fish as the default shell for new users (read by Anaconda at install time)
RUN sed -i 's|^SHELL=.*|SHELL=/usr/bin/fish|' /etc/default/useradd && \
    ostree container commit
# zellij: not in Fedora 44 repos, install musl binary from GitHub releases
RUN curl -fsSL \
    "https://github.com/zellij-org/zellij/releases/latest/download/zellij-x86_64-unknown-linux-musl.tar.gz" \
    | tar -xz -C /usr/bin zellij && \
    ostree container commit

# lazygit: git TUI, not in Fedora repos
ARG LAZYGIT_VERSION=0.66.3
RUN curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_linux_x86_64.tar.gz" \
      -o /tmp/lazygit.tar.gz && \
    tar -xzf /tmp/lazygit.tar.gz -C /usr/bin lazygit && \
    rm /tmp/lazygit.tar.gz && \
    ostree container commit

# fastfetch: tarball is fastfetch-linux-amd64/{usr/bin,usr/share,...}; strip the top dir
RUN curl -fsSL \
    "https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-amd64.tar.gz" \
    | tar -xz --strip-components=1 -C / && \
    ostree container commit

# starship: not in Fedora repos; /usr/local/bin doesn't exist in ostree images
RUN curl -fsSL \
    "https://github.com/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-musl.tar.gz" \
    | tar -xz -C /usr/bin starship && \
    ostree container commit

# whis CLI (https://whis.ink/cli): voice-to-text, separate from the Flatpak
# desktop app; not in Fedora repos. Release asset name embeds the version, so
# the latest/download static-filename trick (used above) doesn't apply here —
# resolve the tag first.
RUN WHIS_VERSION=$(curl -sL "https://api.github.com/repos/frankdierolf/whis/releases/latest" | \
      jq -r '.tag_name') && \
    curl -fsSL "https://github.com/frankdierolf/whis/releases/download/${WHIS_VERSION}/whis-${WHIS_VERSION}-x86_64-unknown-linux-gnu.tar.gz" \
    | tar -xz -C /usr/bin whis && \
    ostree container commit

# trufflehog: secret scanner for git repos, filesystems, and live sources
# (https://github.com/trufflesecurity/trufflehog); not in Fedora repos.
# Asset name embeds the version without the leading "v".
RUN TRUFFLEHOG_VERSION=$(curl -sL "https://api.github.com/repos/trufflesecurity/trufflehog/releases/latest" | \
      jq -r '.tag_name') && \
    curl -fsSL "https://github.com/trufflesecurity/trufflehog/releases/download/${TRUFFLEHOG_VERSION}/trufflehog_${TRUFFLEHOG_VERSION#v}_linux_amd64.tar.gz" \
    | tar -xz -C /usr/bin trufflehog && \
    ostree container commit
# ngrok: pinned official Linux amd64 archive; update asset ID, version and checksum together.
ARG NGROK_VERSION=3.39.13
ARG NGROK_ASSET_ID=h2cqbjsNLj7
ARG NGROK_SHA256=233e0647849913e6404150c1e9c5e4f31c1368aefee330958d038d7afecb8f2e
RUN curl -fsSL "https://bin.ngrok.com/a/${NGROK_ASSET_ID}/ngrok-v3-${NGROK_VERSION}-linux-amd64.tar.gz" -o /tmp/ngrok.tar.gz && \
    echo "${NGROK_SHA256}  /tmp/ngrok.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/ngrok.tar.gz -C /usr/bin ngrok && \
    chmod 0755 /usr/bin/ngrok && \
    rm /tmp/ngrok.tar.gz && \
    ostree container commit
# AWS Emulator: pin the signed upstream RPM and keep its payload in immutable /usr.
# /opt is mutable on bootc; replace the RPM's /usr/bin symlink with one into /usr.
ARG AWS_EMULATOR_VERSION=1.0.1016
ARG AWS_EMULATOR_SHA256=28a7e0650ede2a7e7b8614dbd60e584244e7a42a0b4287bf0b2c6c67398e815c
RUN curl -fsSL "https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/aws-emulator-${AWS_EMULATOR_VERSION}-1-x86_64.rpm" -o /tmp/aws-emulator.rpm && \
    echo "${AWS_EMULATOR_SHA256}  /tmp/aws-emulator.rpm" | sha256sum -c - && \
    mkdir -p /var/opt && \
    dnf5 install -y /tmp/aws-emulator.rpm awscli2 && \
    mv /var/opt/aws-emulator /usr/lib/aws-emulator && \
    ln -sfn /usr/lib/aws-emulator/bin/aws-emulator /usr/bin/aws-emulator && \
    aws-emulator -v && \
    dnf5 clean all && rm /tmp/aws-emulator.rpm && \
    ostree container commit
# Herdr TUI is separate from Herdr Core; pin its release and checksum together.
ARG HERDR_TUI_VERSION=0.9.5
ARG HERDR_TUI_SHA256=14d9e8bc8b4a9e0118d77c32266f76d461f09b40342eb23752960bd89f59929d
RUN curl -fsSL "https://github.com/herdrdev/herdr/releases/download/v${HERDR_TUI_VERSION}/herdr-linux-x86_64" -o /tmp/herdr && \
    echo "${HERDR_TUI_SHA256}  /tmp/herdr" | sha256sum -c - && \
    install -Dm755 /tmp/herdr /usr/bin/herdr && \
    rm /tmp/herdr && \
    ostree container commit

# Herdr Core: pinned static Linux release; upgrade the version and checksum together.
ARG HERDR_CORE_VERSION=0.1.22
ARG HERDR_CORE_SHA256=3054ec3992ce80c5715d721caa9dcefa6056721d15dc113f4750afce763ba5df
RUN curl -fsSL "https://releases.herdr.dev/core/${HERDR_CORE_VERSION}/herdr-core-linux-x86_64.tar.gz" -o /tmp/herdr-core.tar.gz && \
    echo "${HERDR_CORE_SHA256}  /tmp/herdr-core.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/herdr-core.tar.gz -C /usr/bin herdr-core && \
    ln -s herdr-core /usr/bin/hc && \
    rm /tmp/herdr-core.tar.gz && \
    ostree container commit

# Native Herdr desktop app. Keep its binary, icon and notices together.
ARG HERDR_APP_VERSION=0.1.18
ARG HERDR_APP_SHA256=8a11edd79dd40b349f7286cf51910b62e21136daf8f03005a9fd2c4dc5830f83
RUN curl -fsSL "https://releases.herdr.dev/app/${HERDR_APP_VERSION}/herdr-app-linux-x86_64.tar.gz" -o /tmp/herdr-app.tar.gz && \
    echo "${HERDR_APP_SHA256}  /tmp/herdr-app.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/herdr-app.tar.gz -C /usr/lib && \
    ln -s /usr/lib/herdr-app/herdr-app /usr/bin/herdr-app && \
    install -Dm644 /usr/lib/herdr-app/herdr-app.svg /usr/share/icons/hicolor/scalable/apps/herdr-app.svg && \
    rm /tmp/herdr-app.tar.gz && \
    ostree container commit
# Logseq DB desktop: extract the upstream AppImage so it runs without FUSE.
# The nightly release is mutable; update the asset ID and digest together.
ARG LOGSEQ_DESKTOP_ASSET=779527838
ARG LOGSEQ_DESKTOP_SHA256=17209b6a98a6855dce80d5daa6abcb56dbe2203cae23131bf5675410b683b872
RUN curl -fsSL -H 'Accept: application/octet-stream' \
      "https://api.github.com/repos/logseq/logseq/releases/assets/${LOGSEQ_DESKTOP_ASSET}" -o /tmp/logseq.AppImage && \
    echo "${LOGSEQ_DESKTOP_SHA256}  /tmp/logseq.AppImage" | sha256sum -c - && \
    chmod +x /tmp/logseq.AppImage && \
    cd /tmp && ./logseq.AppImage --appimage-extract >/dev/null && \
    mv squashfs-root /usr/lib/logseq-desktop && \
    install -Dm644 /usr/lib/logseq-desktop/logseq.png /usr/share/icons/hicolor/512x512/apps/logseq.png && \
    install -d /usr/share/applications && \
    printf '[Desktop Entry]\nName=Logseq (DB nightly)\nExec=/usr/lib/logseq-desktop/AppRun %%U\nTerminal=false\nType=Application\nIcon=logseq\nStartupWMClass=Logseq\nCategories=Office;\nMimeType=x-scheme-handler/logseq;\n' > /usr/share/applications/logseq.desktop && \
    rm /tmp/logseq.AppImage && \
    ostree container commit
# Moshi companion daemon: pin the release and checksum together.
ARG MOSHI_HOOK_VERSION=0.4.71
ARG MOSHI_HOOK_SHA256=bf9573e959afaf133894dd97956df957ba4b69dca5faec5e47e62dd600f86a96
RUN curl -fsSL "https://cdn.getmoshi.app/hook/v${MOSHI_HOOK_VERSION}/moshi-hook_Linux_x86_64.tar.gz" -o /tmp/moshi-hook.tar.gz && \
    echo "${MOSHI_HOOK_SHA256}  /tmp/moshi-hook.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/moshi-hook.tar.gz -C /usr/bin moshi-hook && \
    ln -s moshi-hook /usr/bin/moshi && \
    rm /tmp/moshi-hook.tar.gz && \
    ostree container commit
# Nyxt browser — pinned AppImage; /opt is a symlink in ostree images.
ARG NYXT_VERSION=5.0.0
RUN mkdir -p /usr/lib/nyxt && \
    curl -fsSL \
      "https://github.com/atlas-engineer/nyxt/releases/download/${NYXT_VERSION}/Nyxt-${NYXT_VERSION}-x86_64.AppImage" \
      -o /usr/lib/nyxt/Nyxt-x86_64.AppImage && \
    chmod +x /usr/lib/nyxt/Nyxt-x86_64.AppImage && \
    ln -sf /usr/lib/nyxt/Nyxt-x86_64.AppImage /usr/bin/nyxt && \
    ostree container commit
# Homebrew — cloned to /home/linuxbrew/.linuxbrew (/home → /var/home in ostree)
# The image's /var is used to initialize a fresh install, so brew is available on first boot.
# wheel group owns the prefix so the default admin user can run brew install without sudo.
RUN mkdir -p /var/home/linuxbrew && \
    git clone --depth=1 https://github.com/Homebrew/brew /var/home/linuxbrew/.linuxbrew && \
    chown -R root:wheel /var/home/linuxbrew/.linuxbrew && \
    chmod -R g+rwX /var/home/linuxbrew/.linuxbrew && \
    ostree container commit

# opencode — installed via Homebrew tap; must run after brew is cloned above.
# eval'ing shellenv gives brew its Cellar/Homebrew.rb dependencies on PATH for
# the duration of this RUN step (brew isn't on PATH in a build shell otherwise).
# /root -> /var/roothome (symlink); pre-create it so Homebrew's Ruby code can
# resolve $HOME (Dir.mkdir on a dangling symlink target raises EEXIST).
RUN mkdir -p /var/roothome && \
    eval "$(/var/home/linuxbrew/.linuxbrew/bin/brew shellenv)" && \
    brew install anomalyco/tap/opencode && \
    brew install ca-certificates openssl@4 && \
    brew postinstall ca-certificates && \
    test -s /var/home/linuxbrew/.linuxbrew/opt/ca-certificates/share/ca-certificates/cacert.pem && \
    test -s /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem && \
    mkdir -p /var/home/linuxbrew/.linuxbrew/etc/openssl@4 && \
    ln -sfn /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem \
      /var/home/linuxbrew/.linuxbrew/etc/openssl@4/cert.pem && \
    ostree container commit

# SDKMAN! — installed to /var/sdkman (mutable, persists across bootc updates)
# wheel group owns the prefix so the default admin user can run sdk install without sudo.
# /root -> /var/roothome (symlink); pre-create .bashrc so the installer script can finish
# (it appends to .bashrc at the end — harmless, but errors if the file doesn't exist).
# sdkman-for-fish provides a native fish sdk function in /etc/fish/functions/sdk.fish.
RUN mkdir -p /var/roothome && \
    touch /var/roothome/.bashrc /var/roothome/.bash_profile /var/roothome/.profile && \
    curl -fsSL "https://get.sdkman.io" | SDKMAN_DIR=/var/sdkman SDKMAN_NONINTERACTIVE=true bash && \
    chown -R root:wheel /var/sdkman && \
    chmod -R g+rwX /var/sdkman && \
    mkdir -p /etc/fish/functions /etc/fish/completions && \
    curl -fsSL "https://raw.githubusercontent.com/reitzig/sdkman-for-fish/main/functions/sdk.fish" \
      -o /etc/fish/functions/sdk.fish && \
    curl -fsSL "https://raw.githubusercontent.com/reitzig/sdkman-for-fish/main/completions/sdk.fish" \
      -o /etc/fish/completions/sdk.fish && \
    ostree container commit
# GNU Guile — runtime and headers for Scheme development and embedding.
RUN rpm-ostree install \
    guile30 \
    guile30-devel \
    && ostree container commit

# Select Fedora's Node 24 unversioned binaries (the base image supplies Node
# 22). yarnpkg is Fedora's Yarn package; Corepack manages pnpm separately.
RUN dnf5 install -y --allowerasing nodejs24 nodejs24-bin nodejs24-npm nodejs24-npm-bin yarnpkg && \
    dnf5 clean all && \
    ostree container commit

# Keep Corepack isolated from RPM-owned Yarn files. Only its pnpm/pnpx shims
# are placed on PATH; Corepack downloads project-pinned versions per user.
ARG COREPACK_VERSION=0.36.0
RUN npm install -g --prefix /usr/lib/corepack --ignore-scripts "corepack@${COREPACK_VERSION}" && \
    ln -s /usr/lib/corepack/bin/corepack /usr/bin/corepack && \
    corepack enable --install-directory /usr/bin pnpm && \
    ostree container commit

# nvm for POSIX-compatible shells, plus the independent native fish version
# manager. Both install Node versions in the user's mutable home directory.
ARG NVM_VERSION=v0.40.8
ARG NVM_FISH_VERSION=3.0.0
RUN mkdir -p /usr/lib/nvm /etc/fish/functions /etc/fish/completions /etc/fish/conf.d && \
    curl -fsSL "https://github.com/nvm-sh/nvm/archive/refs/tags/${NVM_VERSION}.tar.gz" | \
      tar -xz --strip-components=1 -C /usr/lib/nvm && \
    curl -fsSL "https://github.com/jorgebucaran/nvm.fish/archive/refs/tags/${NVM_FISH_VERSION}.tar.gz" -o /tmp/nvm-fish.tar.gz && \
    mkdir -p /tmp/nvm-fish && \
    tar -xzf /tmp/nvm-fish.tar.gz --strip-components=1 -C /tmp/nvm-fish && \
    cp -a /tmp/nvm-fish/functions/. /etc/fish/functions/ && \
    cp -a /tmp/nvm-fish/completions/. /etc/fish/completions/ && \
    cp -a /tmp/nvm-fish/conf.d/. /etc/fish/conf.d/ && \
    rm -rf /tmp/nvm-fish /tmp/nvm-fish.tar.gz && \
    ostree container commit

# TypeScript toolchain — compiler + LSP server for Emacs/Neovim editor integration
RUN npm install -g --prefix /usr --ignore-scripts \
    typescript \
    typescript-language-server && \
    ostree container commit

# Logseq CLI for DB graphs, installed after the Node runtime it depends on.
ARG LOGSEQ_CLI_VERSION=0.4.3
RUN npm install -g --prefix /usr "@logseq/cli@${LOGSEQ_CLI_VERSION}" && \
    ostree container commit

# Claude Code CLI
RUN npm install -g --prefix /usr @anthropic-ai/claude-code && \
    ostree container commit

# Rust — Fedora's packaged rustc/cargo, not rustup (upstream warns the two
# conflict on the same system). rust-src + rustfmt + clippy + rust-analyzer
# cover IDE code intelligence and linting; `cargo install` works out of the
# box for pure-Rust crates since development-tools (gcc, make) is already
# installed for crates that need to compile C dependencies.
# https://developer.fedoraproject.org/tech/languages/rust/rust-installation.html
RUN rpm-ostree install \
    rust \
    cargo \
    clippy \
    rust-src \
    rustfmt \
    rust-analyzer \
    && ostree container commit
# Clojure CLI — use dnf5 so java is immediately available when the installer
# runs; use --prefix /usr (ostree has no /usr/local/bin)
RUN dnf5 install -y java-25-openjdk && \
    dnf5 clean all && \
    curl -fsSL "https://github.com/clojure/brew-install/releases/latest/download/linux-install.sh" \
      -o /tmp/clojure-install.sh && \
    chmod +x /tmp/clojure-install.sh && \
    /tmp/clojure-install.sh --prefix /usr && \
    rm /tmp/clojure-install.sh && \
    ostree container commit

# clj-new — registers seancorfield/clj-new as a `clojure -T clj-new` tool for
# scaffolding new projects/templates. The registration lives under $HOME
# (~/.clojure/tools/tools.edn), same as any `clojure -Ttools install`; unlike
# the system-wide installs below, it only takes effect for whichever user's
# $HOME it's run under.
RUN clojure -Ttools install-latest :lib com.github.seancorfield/clj-new :as clj-new && \
    ostree container commit

# babashka: fast-starting Clojure scripting runtime; bbin (next step) needs
# `bb` on PATH to run its own scripts. Static-binary release, same
# latest-tag-via-API pattern used for whis/trufflehog in 030-cli-tools.
RUN BB_VERSION=$(curl -sL "https://api.github.com/repos/babashka/babashka/releases/latest" | \
      jq -r '.tag_name') && \
    curl -fsSL "https://github.com/babashka/babashka/releases/download/${BB_VERSION}/babashka-${BB_VERSION#v}-linux-amd64-static.tar.gz" \
    | tar -xz -C /usr/bin bb && \
    ostree container commit

# bbin — installs standalone Babashka scripts as commands (used below for
# clojure-mcp-light and clj-paren-repair). It's itself a `bb` script fetched
# straight from the repo; babashka/bbin has no GitHub Releases, so the tags
# API stands in for the "latest" lookup used elsewhere. BABASHKA_BBIN_BIN_DIR
# pins installed tools to /usr/bin instead of the default ~/.local/bin, so
# they land somewhere every user's PATH sees — same reasoning as the
# linuxbrew prefix in 050-package-managers.
RUN BBIN_VERSION=$(curl -sL "https://api.github.com/repos/babashka/bbin/tags" | \
      jq -r '.[0].name') && \
    curl -fsSL "https://raw.githubusercontent.com/babashka/bbin/${BBIN_VERSION}/bbin" \
      -o /usr/bin/bbin && \
    chmod +x /usr/bin/bbin && \
    ostree container commit

# clojure-mcp-light + clj-paren-repair (bhauman/clojure-mcp-light) — MCP
# server and paren-balancing helper for agentic Clojure workflows.
# https://www.iwillig.me/agentic-engineering-with-clojure/agentic-toolchain.html
RUN BABASHKA_BBIN_BIN_DIR=/usr/bin bbin install \
      https://github.com/bhauman/clojure-mcp-light.git \
      --tag v0.2.1 && \
    BABASHKA_BBIN_BIN_DIR=/usr/bin bbin install \
      https://github.com/bhauman/clojure-mcp-light.git \
      --tag v0.2.1 \
      --as clj-paren-repair \
      --main-opts '["-m" "clojure-mcp-light.paren-repair"]' && \
    ostree container commit
# Zoom's RPM expects /opt/zoom, but /opt points into mutable /var on bootc.
# Keep the payload in the image and recreate the compatibility link at boot.
ARG ZOOM_VERSION=7.2.5.6661
ARG ZOOM_SHA256=2659f4afa8eee31357aed88dcb2f5596983e3e2d19d38f25d0cde6b96474a186
RUN curl -fsSL "https://cdn.zoom.us/prod/${ZOOM_VERSION}/zoom_x86_64.rpm" -o /tmp/zoom.rpm && \
    echo "${ZOOM_SHA256}  /tmp/zoom.rpm" | sha256sum -c - && \
    mkdir -p /var/opt && \
    dnf5 install -y /tmp/zoom.rpm && \
    mv /var/opt/zoom /usr/lib/zoom && \
    ln -s /usr/lib/zoom /var/opt/zoom && \
    printf '%s\n' 'L /var/opt/zoom - - - - /usr/lib/zoom' > /usr/lib/tmpfiles.d/zoom.conf && \
    dnf5 clean all && rm /tmp/zoom.rpm && \
    ostree container commit

# Handy — open-source push-to-talk speech-to-text; not in Fedora repos
# gtk-layer-shell is a runtime dependency missing from the handy RPM metadata
RUN dnf5 install -y gtk-layer-shell && \
    HANDY_RPM_URL=$(curl -sL "https://api.github.com/repos/cjpais/Handy/releases/latest" | \
      jq -r '.assets[] | select(.name | test("x86_64\\.rpm$")) | .browser_download_url') && \
    curl -fsSL "$HANDY_RPM_URL" -o /tmp/handy.rpm && \
    dnf5 install -y /tmp/handy.rpm && \
    dnf5 clean all && \
    rm /tmp/handy.rpm && \
    ostree container commit

# Whis desktop — push-to-talk voice-to-text GUI companion to the whis CLI;
# not in Fedora repos. Installs /usr/bin/whis-desktop; sway binds
# ctrl+alt+w to `whis-desktop --toggle` per its own Wayland guidance.
RUN WHIS_RPM_URL=$(curl -sL "https://api.github.com/repos/frankdierolf/whis/releases/latest" | \
      jq -r '.assets[] | select(.name | test("x86_64\\.rpm$")) | .browser_download_url') && \
    curl -fsSL "$WHIS_RPM_URL" -o /tmp/whis.rpm && \
    dnf5 install -y /tmp/whis.rpm && \
    dnf5 clean all && \
    rm /tmp/whis.rpm && \
    ostree container commit
# ── Spatial / GIS tooling ─────────────────────────────────────────────────────
RUN rpm-ostree install \
    gdal \
    gdal-devel \
    gdal-libs \
    python3-gdal \
    mapnik \
    mapnik-devel \
    python3-mapnik \
    qgis \
    grass \
    grass-devel \
    proj \
    proj-devel \
    geos \
    geos-devel \
    libspatialite \
    libspatialite-devel \
    spatialite-tools \
    && ostree container commit
# ── Fonts ─────────────────────────────────────────────────────────────────────
RUN rpm-ostree install \
    jetbrains-mono-fonts \
    cascadia-code-fonts \
    google-noto-emoji-fonts \
    && ostree container commit

# Pin the release asset so builds do not depend on GitHub's releases API.
ARG INTER_VERSION=4.1
RUN mkdir -p /usr/share/fonts/inter && \
    curl -fsSL "https://github.com/rsms/inter/releases/download/v${INTER_VERSION}/Inter-${INTER_VERSION}.zip" -o /tmp/inter.zip && \
    unzip -q /tmp/inter.zip -d /tmp/inter-extracted && \
    find /tmp/inter-extracted -name "*.otf" -exec cp {} /usr/share/fonts/inter/ \; && \
    rm -rf /tmp/inter.zip /tmp/inter-extracted && \
    fc-cache -f && \
    ostree container commit

# Iosevka is not packaged in Fedora; install the upstream TTF release.
RUN IOSEVKA_VERSION=$(curl -fsSL "https://api.github.com/repos/be5invis/Iosevka/releases/latest" | \
      jq -er '.tag_name | ltrimstr("v")') && \
    mkdir -p /usr/share/fonts/iosevka && \
    curl -fsSL "https://github.com/be5invis/Iosevka/releases/download/v${IOSEVKA_VERSION}/PkgTTF-Iosevka-${IOSEVKA_VERSION}.zip" \
      -o /tmp/iosevka.zip && \
    unzip -q /tmp/iosevka.zip -d /usr/share/fonts/iosevka && \
    rm /tmp/iosevka.zip && \
    fc-cache -f && \
    ostree container commit

# Download JetBrains Mono Nerd Font (patched version, not in Fedora repos)
RUN NERD_FONT_VERSION="v3.2.1" && \
    mkdir -p /usr/share/fonts/nerd-fonts/JetBrainsMono && \
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_FONT_VERSION}/JetBrainsMono.tar.xz" \
    | tar -xJ -C /usr/share/fonts/nerd-fonts/JetBrainsMono && \
    fc-cache -f && \
    ostree container commit
# ── Better font rendering ─────────────────────────────────────────────────────
COPY config/files/ /

# Enable first-boot services
# pi-coding-agent-install is a --global user unit: it installs Pi
# (https://pi.dev) per-user into ~/.local/bin on first login via the
# upstream installer, rather than a root-owned copy in the image, so `pi
# update` can keep it current without rebuilding the image.
RUN systemctl enable install-1password.service && \
    systemctl --global enable pi-coding-agent-install.service && \
    ostree container commit
# ── Sway — minimal Wayland tiling WM alongside GNOME ─────────────────────────
# All packages are in standard Fedora repos — no COPR needed.
# GDM auto-detects /usr/share/wayland-sessions/sway.desktop (installed by the
# sway package) and offers it as a login session choice — no display manager
# changes needed.  All tools are session-scoped and do not conflict with GNOME.
#
# NOTE: Hyprland was evaluated but its solopasha COPR packages currently fail
# on bluefin-dx because they require libdisplay-info.so.2 while the base image
# ships libdisplay-info-0.3.0 (.so.3), which mutter also depends on.  Revisit
# once the COPR rebuilds against .so.3.
#
# sway-config-fedora must be requested explicitly — plain `dnf install sway`
# defaults to sway-config-upstream, whose vanilla config wires up foot/wmenu
# and a built-in bar instead of the waybar/wofi/mako below.
# Desktop display outputs use compositor defaults; configure monitor layout
# for this machine after checking connector names with swaymsg -t get_outputs.
# blueman and network-manager-applet ship XDG autostart entries and launch
# automatically via sway-xdg-autostart.target (no exec needed in sway config).
# gammastep (GNOME Night Light equivalent) ships a systemd user service and is
# enabled globally here so it starts with the sway session.
RUN dnf5 install -y \
    sway \
    sway-config-fedora \
    swaylock \
    swaybg \
    swayidle \
    xdg-desktop-portal-wlr \
    waybar \
    wofi \
    mako \
    gnome-monitor-config \
    blueman \
    network-manager-applet \
    gammastep \
    && dnf5 clean all \
    && systemctl --global enable gammastep.service \
    && ostree container commit
# ── elementary GTK theme ──────────────────────────────────────────────────────
# elementary-icon-theme is packaged natively in Fedora, but the GTK stylesheet
# itself isn't (only Arch/Ubuntu package it) — built from source per upstream's
# own instructions (meson + sassc). Upstream (8.2.2+) only ships accent-color
# variants now, no plain "io.elementary.stylesheet" theme; slate is the
# neutral/gray variant, closest to the classic elementary look.
RUN dnf5 install -y elementary-icon-theme meson ninja-build sassc \
    && dnf5 clean all \
    && ostree container commit

RUN STYLESHEET_VERSION="8.2.2" && \
    curl -fsSL "https://github.com/elementary/stylesheet/archive/refs/tags/${STYLESHEET_VERSION}.tar.gz" \
    | tar -xz && \
    cd "stylesheet-${STYLESHEET_VERSION}" && \
    meson setup build --prefix=/usr && \
    ninja -C build install && \
    cd .. && rm -rf "stylesheet-${STYLESHEET_VERSION}" && \
    dnf5 remove -y meson ninja-build sassc \
    && dnf5 clean all \
    && ostree container commit
# ── llama.cpp — Vulkan accelerated local LLM inference ───────────────────────
# Pin the source release; build against Fedora's Vulkan SDK for AMD RADV.
# Keep the SDK packages in the image for future local Vulkan development.
# CI builders may support AVX-512, but the target Ryzen 3900X only supports AVX2.
ARG LLAMA_CPP_TAG=b9870
RUN dnf5 install -y cmake gcc-c++ ninja-build vulkan-headers vulkan-loader-devel glslc spirv-headers-devel && \
    curl -fsSL "https://github.com/ggml-org/llama.cpp/archive/refs/tags/${LLAMA_CPP_TAG}.tar.gz" -o /tmp/llama.cpp.tar.gz && \
    mkdir -p /tmp/llama-src /usr/lib/llama.cpp && \
    tar -xzf /tmp/llama.cpp.tar.gz --strip-components=1 -C /tmp/llama-src && \
    cmake -S /tmp/llama-src -B /tmp/llama-src/build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DGGML_VULKAN=ON -DGGML_NATIVE=OFF \
      -DGGML_SSE42=ON -DGGML_AVX=ON -DGGML_AVX2=ON -DGGML_BMI2=ON \
      -DGGML_FMA=ON -DGGML_F16C=ON -DGGML_AVX512=OFF \
      -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DCMAKE_INSTALL_RPATH='$ORIGIN' && \
    cmake --build /tmp/llama-src/build --target llama-cli llama-server llama-bench --parallel 8 && \
    cp -a /tmp/llama-src/build/bin/. /usr/lib/llama.cpp/ && \
    test -f /usr/lib/llama.cpp/libggml-vulkan.so && \
    ln -sf /usr/lib/llama.cpp/llama-cli /usr/bin/llama-cli && \
    ln -sf /usr/lib/llama.cpp/llama-server /usr/bin/llama-server && \
    ln -sf /usr/lib/llama.cpp/llama-bench /usr/bin/llama-bench && \
    rm -rf /tmp/llama-src /tmp/llama.cpp.tar.gz && \
    ostree container commit
# ── Wine ──────────────────────────────────────────────────────────────────────
RUN rpm-ostree install \
    wine \
    winetricks \
    && ostree container commit
# OpenRA development dependencies: https://github.com/OpenRA/OpenRA/blob/bleed/INSTALL.md#linux
# Fedora 44 ships Lua 5.1 as compat-lua-libs, not `lua = 5.1`.
RUN dnf5 install -y \
    dotnet-sdk-10.0 \
    SDL2 \
    freetype \
    compat-lua-libs \
    openal-soft \
    && dnf5 clean all \
    && ostree container commit
