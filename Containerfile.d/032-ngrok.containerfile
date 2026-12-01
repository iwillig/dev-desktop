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
