# Moshi companion daemon: pin the release and checksum together.
ARG MOSHI_HOOK_VERSION=0.4.71
ARG MOSHI_HOOK_SHA256=bf9573e959afaf133894dd97956df957ba4b69dca5faec5e47e62dd600f86a96
RUN curl -fsSL "https://cdn.getmoshi.app/hook/v${MOSHI_HOOK_VERSION}/moshi-hook_Linux_x86_64.tar.gz" -o /tmp/moshi-hook.tar.gz && \
    echo "${MOSHI_HOOK_SHA256}  /tmp/moshi-hook.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/moshi-hook.tar.gz -C /usr/bin moshi-hook && \
    ln -s moshi-hook /usr/bin/moshi && \
    rm /tmp/moshi-hook.tar.gz && \
    ostree container commit
