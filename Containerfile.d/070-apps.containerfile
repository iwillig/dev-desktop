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
