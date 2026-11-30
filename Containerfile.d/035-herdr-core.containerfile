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
