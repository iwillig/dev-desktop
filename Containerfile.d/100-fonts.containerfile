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
