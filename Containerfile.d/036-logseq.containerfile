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
