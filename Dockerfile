
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Essential development dependencies
RUN apt-get update && apt-get install -y \
    bash \
    git \
    openssh-client \
    curl \
    wget \
    nano \
    vim \
    sudo \
    ca-certificates \
    gnupg \
    gawk \
    shellcheck \
    jq \
    unzip \
    zip \
    tree \
    ripgrep \
    fzf \
    zoxide \
    build-essential \
    locales \
    && rm -rf /var/lib/apt/lists/*

# Configure locale
RUN locale-gen en_US.UTF-8

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# Create development user
RUN useradd -m -s /bin/bash developer \
    && mkdir -p /workspace \
    && chown -R developer:developer /workspace

USER developer

WORKDIR /workspace

CMD ["/bin/bash"]
