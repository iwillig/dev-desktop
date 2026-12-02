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
