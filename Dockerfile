FROM debian:12

ARG USER=viber
ARG UID=1000
ARG GID=100
ARG APT_MIRROR=

#

RUN set -e; \
    restore_sources() { \
        if [ -f /tmp/debian.sources.orig ]; then \
            mv -f /tmp/debian.sources.orig /etc/apt/sources.list.d/debian.sources; \
        fi; \
    }; \
    trap restore_sources EXIT; \
    if [ -n "${APT_MIRROR}" ]; then \
        cp /etc/apt/sources.list.d/debian.sources \
            /tmp/debian.sources.orig; \
        sed -i "s|http://deb.debian.org/debian|${APT_MIRROR}|g" \
            /etc/apt/sources.list.d/debian.sources; \
    fi; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        openssh-client \
        coreutils \
        binutils \
        sudo \
        wget \
        tmux \
        build-essential \
        zip unzip xz-utils \
        fzf ripgrep tree procps; \
    rm -rf /var/lib/apt/lists/*; \
    restore_sources; \
    trap - EXIT

RUN useradd -u ${UID} -g ${GID} -G sudo -s /bin/bash ${USER} \
    && echo '%sudo ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/nopasswd

USER ${USER}
WORKDIR /home/${USER}
RUN mkdir -p /home/${USER}/.local/bin
ENV PATH="/home/${USER}/.local/bin:${PATH}"

# uv
RUN curl -LsSf https://astral.sh/uv/install.sh | sh

# bun
RUN curl -fsSL https://bun.sh/install | bash \
    && ln -s /home/${USER}/.bun/bin/bun /home/${USER}/.local/bin/bun \
    && ln -s /home/${USER}/.bun/bin/bunx /home/${USER}/.local/bin/bunx

# opencode
RUN curl -fsSL https://opencode.ai/install | bash \
    && ln -s /home/${USER}/.opencode/bin/opencode \
        /home/${USER}/.local/bin/opencode \
    && mkdir -p \
        /home/${USER}/.config/opencode \
        /home/${USER}/.local/share/opencode

# claude
RUN curl -fsSL https://claude.ai/install.sh | bash \
    && curl -fsSL \
        https://github.com/erning/cce/releases/download/v2.0.8/cce.sh \
        > /home/${USER}/.local/bin/cce \
    && chmod +x /home/${USER}/.local/bin/cce \
    && mkdir -p /home/${USER}/.config/cce

# factory droid
RUN curl -fsSL https://app.factory.ai/cli | sh \
    && mkdir -p /home/${USER}/.factory

WORKDIR /project

CMD ["bash"]
