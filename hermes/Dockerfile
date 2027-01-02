FROM docker.io/nousresearch/hermes-agent

# Install openssh-server, socat
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    openssh-server socat jq \
    libportaudio2 libasound2-plugins alsa-utils pulseaudio-utils

# Install hermes-lcm
RUN chmod -R u+w /opt/hermes \
    && git clone https://github.com/stephenschoettler/hermes-lcm /opt/hermes/plugins/hermes-lcm \ 
    && chmod -R a-w /opt/hermes

# Install firecrawl and voice
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv
RUN chmod -R u+w /opt/hermes \
    && uv sync --directory /opt/hermes --frozen --inexact --extra firecrawl --extra audio-io --extra wake-openwakeword \
    && chmod -R a-w /opt/hermes \
    && rm /usr/local/bin/uv
# /opt/hermes/.venv/bin/python -c 'import firecrawl; print(firecrawl.__version__)'

# Install mcp-excalidraw-server
RUN npm install -g --prefix /usr/local mcp-excalidraw-server \
    && test -x /usr/local/bin/mcp-excalidraw-server

# Override sshd config
COPY sshd_config /etc/ssh/sshd_config

# Register s6-overlay services
COPY s6/sshd /etc/s6-overlay/s6-rc.d/sshd
COPY s6/socat-cdp /etc/s6-overlay/s6-rc.d/socat-cdp
COPY s6/skills /etc/s6-overlay/s6-rc.d/skills
RUN touch /etc/s6-overlay/s6-rc.d/user/contents.d/sshd \
    /etc/s6-overlay/s6-rc.d/user/contents.d/socat-cdp \
    /etc/s6-overlay/s6-rc.d/user/contents.d/skills

# Allow hermes pubkey authentication
RUN usermod -p '*' hermes

# Custom scripts
COPY hermes-ssh.sh /usr/local/bin/hermes-ssh
COPY hermes-machine.sh /usr/local/bin/hermes-machine
