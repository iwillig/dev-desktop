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
