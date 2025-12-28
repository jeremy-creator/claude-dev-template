FROM mcr.microsoft.com/devcontainers/python:3.13

# Install uv
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:/home/vscode/.local/bin:$PATH"

# Install uv for vscode user
USER vscode
RUN curl -LsSf https://astral.sh/uv/install.sh | sh

# Install Claude Code CLI
RUN npm install -g @anthropic-ai/claude-code

# Install Python 3.14 via uv
RUN uv python install 3.14

USER root
