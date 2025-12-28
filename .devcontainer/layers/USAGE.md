# Using Modular Dockerfile Layers for Devcontainer

This guide explains how to use the modular Dockerfile layers in this directory to build a custom devcontainer.

## Overview

The layer files provide a modular approach to building devcontainers. Each layer is a self-contained Dockerfile that can be composed with others to create a complete development environment.

## Available Layers

### `base.Dockerfile`
- **Stage Name**: `layer-base`
- **Purpose**: Base Ubuntu 22.04 image with system dependencies
- **Includes**: 
  - Essential build tools (git, curl, wget, build-essential)
  - Development libraries (SSL, readline, zlib, etc.)
  - Non-root user setup (vscode user with sudo)
- **Build Args**: `USERNAME`, `USER_UID`, `USER_GID`
- **Dependencies**: None (base layer)

### `node.Dockerfile`
- **Stage Name**: `layer-node`
- **Purpose**: Node.js runtime via NVM
- **Includes**: NVM, Node.js, npm, TypeScript, ts-node
- **Build Args**: `NODE_VERSION` (default: 18.17.0)
- **Dependencies**: Requires `layer-base`

### `python.Dockerfile`
- **Stage Name**: `layer-python`
- **Purpose**: Python runtime via apt
- **Includes**: Python, pip, setuptools, wheel
- **Build Args**: `PYTHON_VERSION` (default: 3.11)
- **Dependencies**: Requires `layer-base`

### `ruby.Dockerfile`
- **Stage Name**: `layer-ruby`
- **Purpose**: Ruby runtime via RVM
- **Includes**: RVM, Ruby, bundler
- **Build Args**: `RUBY_VERSION` (default: 3.2.0)
- **Dependencies**: Requires `layer-base`

## Usage Approaches

### Approach 1: Direct Multi-Stage Composition

Create a main Dockerfile that chains the layers together:

```dockerfile
# syntax=docker/dockerfile:1
# .devcontainer/Dockerfile

# Build arguments
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000
ARG NODE_VERSION=18.17.0
ARG RUBY_VERSION=3.2.0
ARG PYTHON_VERSION=3.11

# Build base layer
FROM ubuntu:22.04 AS layer-base
ENV DEBIAN_FRONTEND=noninteractive
ARG USERNAME
ARG USER_UID
ARG USER_GID

RUN apt-get update && apt-get install -y --no-install-recommends \
        git curl wget build-essential \
        libssl-dev libreadline-dev zlib1g-dev \
        libbz2-dev libsqlite3-dev libffi-dev liblzma-dev \
        libncurses5-dev libncursesw5-dev libgdbm-dev libgdbm6 libdb-dev libyaml-dev \
        libnss3-dev libtinfo5 \
        vim sudo ca-certificates gnupg software-properties-common \
    && apt-get autoremove -y && apt-get clean -y && rm -rf /var/lib/apt/lists/*

RUN groupadd --gid ${USER_GID} ${USERNAME} && \
    useradd --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} && \
    echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} && \
    chmod 0440 /etc/sudoers.d/${USERNAME}

USER ${USERNAME}
WORKDIR /home/${USERNAME}
SHELL ["/bin/bash", "-lc"]

# Add Node.js layer
FROM layer-base AS layer-node
ARG NODE_VERSION=18.17.0

RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash && \
    echo 'export NVM_DIR="$HOME/.nvm"' >> ~/.bashrc && \
    echo '[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"' >> ~/.bashrc && \
    echo '[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"' >> ~/.bashrc && \
    bash -ic "nvm install ${NODE_VERSION} && nvm use ${NODE_VERSION} && nvm alias default ${NODE_VERSION}" && \
    npm config set prefix ~/.npm-global && \
    echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.bashrc && \
    bash -ic "npm install -g typescript ts-node @types/node"

RUN bash -ic "node --version && npm --version && tsc --version"

# Add Ruby layer
FROM layer-node AS layer-ruby
ARG RUBY_VERSION=3.2.0

RUN gpg --keyserver keyserver.ubuntu.com --recv-keys 409B6B1796C275462A1703113804BB82D39DC0E3 7D2BAF1CF37B13E2069D6956105BD0E739499BDB && \
    curl -sSL https://get.rvm.io | bash -s stable && \
    source ~/.rvm/scripts/rvm && \
    rvm autolibs disable && \
    rvm install ${RUBY_VERSION} --disable-binary && \
    rvm use ${RUBY_VERSION} --default && \
    gem install bundler && \
    echo 'source ~/.rvm/scripts/rvm' >> ~/.bashrc && \
    echo "rvm use ${RUBY_VERSION} --default" >> ~/.bashrc && \
    echo 'export PATH=$HOME/.rvm/bin:$PATH' >> ~/.bashrc

RUN bash -lc "ruby --version && gem --version && bundler --version"

# Add Python layer
FROM layer-ruby AS layer-python
ARG PYTHON_VERSION=3.11

RUN sudo apt-get update && sudo apt-get install -y --no-install-recommends \
        python${PYTHON_VERSION} \
        python${PYTHON_VERSION}-dev \
        python${PYTHON_VERSION}-venv \
        python3-pip \
    && sudo apt-get autoremove -y && sudo apt-get clean -y && sudo rm -rf /var/lib/apt/lists/*

RUN sudo ln -sf /usr/bin/python${PYTHON_VERSION} /usr/bin/python && \
    sudo ln -sf /usr/bin/python${PYTHON_VERSION} /usr/bin/python3 && \
    python -m pip install --upgrade pip setuptools wheel

RUN python --version && pip --version

# Final development image
FROM layer-python AS dev
WORKDIR /workspace

CMD ["/bin/bash"]
```

### Approach 2: Using Docker Build with External Dockerfiles

You can use Docker's `--file` flag to build from the layer files directly, then compose them:

```dockerfile
# syntax=docker/dockerfile:1
# .devcontainer/Dockerfile

ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000
ARG NODE_VERSION=18.17.0
ARG RUBY_VERSION=3.2.0
ARG PYTHON_VERSION=3.11

# Build base layer using external file
FROM --platform=linux/amd64 ubuntu:22.04 AS layer-base
# Copy and include base.Dockerfile content here, or use docker build with --file

# Continue with other layers...
```

**Note**: Docker doesn't support directly importing external Dockerfiles in a single build. You would need to either:
1. Copy the layer file contents inline (as shown in Approach 1)
2. Use a build script to compose the layers
3. Use Docker Compose with multiple build contexts

### Approach 3: Conditional Layer Inclusion

Create a Dockerfile that conditionally includes layers based on build arguments:

```dockerfile
# syntax=docker/dockerfile:1
# .devcontainer/Dockerfile

ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000
ARG WITH_NODE=true
ARG WITH_RUBY=true
ARG WITH_PYTHON=true
ARG NODE_VERSION=18.17.0
ARG RUBY_VERSION=3.2.0
ARG PYTHON_VERSION=3.11

# Base layer (always included)
FROM ubuntu:22.04 AS base
# ... base layer content ...

# Node.js layer (conditional)
FROM base AS node
ARG WITH_NODE
ARG NODE_VERSION
RUN if [ "$WITH_NODE" = "true" ]; then \
        # ... node installation commands from node.Dockerfile ... \
    fi

# Ruby layer (conditional)
FROM node AS ruby
ARG WITH_RUBY
ARG RUBY_VERSION
RUN if [ "$WITH_RUBY" = "true" ]; then \
        # ... ruby installation commands from ruby.Dockerfile ... \
    fi

# Python layer (conditional)
FROM ruby AS python
ARG WITH_PYTHON
ARG PYTHON_VERSION
RUN if [ "$WITH_PYTHON" = "true" ]; then \
        # ... python installation commands from python.Dockerfile ... \
    fi

# Final stage
FROM python AS dev
WORKDIR /workspace
CMD ["/bin/bash"]
```

## Configuring devcontainer.json

### Basic Configuration

```json
{
  "name": "Full Stack Dev Container",
  "build": {
    "dockerfile": "Dockerfile",
    "context": "..",
    "args": {
      "USERNAME": "vscode",
      "USER_UID": "1000",
      "USER_GID": "1000",
      "NODE_VERSION": "18.17.0",
      "RUBY_VERSION": "3.2.0",
      "PYTHON_VERSION": "3.11"
    }
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "ms-python.python",
        "dbaeumer.vscode-eslint",
        "rebornix.ruby"
      ]
    }
  },
  "remoteUser": "vscode",
  "workspaceFolder": "/workspace"
}
```

### Conditional Layer Configuration

If using conditional layers (Approach 3):

```json
{
  "name": "Node.js Only Dev Container",
  "build": {
    "dockerfile": "Dockerfile",
    "context": "..",
    "args": {
      "WITH_NODE": "true",
      "WITH_RUBY": "false",
      "WITH_PYTHON": "false",
      "NODE_VERSION": "20.10.0"
    }
  },
  "remoteUser": "vscode",
  "workspaceFolder": "/workspace"
}
```

## Customizing Layer Versions

You can override default versions by passing build arguments:

```json
{
  "build": {
    "args": {
      "NODE_VERSION": "20.10.0",
      "RUBY_VERSION": "3.3.0",
      "PYTHON_VERSION": "3.12"
    }
  }
}
```

## Layer Composition Patterns

### Sequential (All Layers)
```
base → node → ruby → python → dev
```

### Parallel (Independent Layers)
```
base → node → dev
base → ruby → dev
base → python → dev
```
(Requires merging in final stage)

### Selective (Conditional)
```
base → [node?] → [ruby?] → [python?] → dev
```

## Best Practices

1. **Always start with base**: The `base.Dockerfile` provides essential system dependencies and user setup.

2. **Layer order matters**: If layers depend on each other, build them sequentially. For example, if you need Node.js tools to build Ruby gems, build node before ruby.

3. **Use build cache**: Docker will cache each layer, so rebuilding only affected layers is faster.

4. **Test each layer**: Verify each layer works independently before composing them.

5. **Keep layers focused**: Each layer should have a single, clear purpose.

6. **Document dependencies**: Note which layers depend on others in your documentation.

## Troubleshooting

### Layer Not Found Error
- Ensure the base layer (`layer-base`) is built before dependent layers
- Check that stage names match exactly (case-sensitive)

### Build Arguments Not Passed
- Verify build args are defined in both the Dockerfile and devcontainer.json
- Use `ARG` before `FROM` for build-time only args, or in each stage that needs them

### User Permissions Issues
- Ensure the base layer sets up the user correctly
- Verify `USER` directive is set in the base layer

### Shell Environment Issues
- Layers using NVM/RVM/pyenv need `SHELL ["/bin/bash", "-lc"]` to load properly
- Ensure `.bashrc` modifications are in place before using tools

## Example: Minimal Node.js Devcontainer

```dockerfile
# syntax=docker/dockerfile:1
FROM ubuntu:22.04 AS layer-base
# ... base content ...

FROM layer-base AS layer-node
ARG NODE_VERSION=18.17.0
# ... node content ...

FROM layer-node AS dev
WORKDIR /workspace
CMD ["/bin/bash"]
```

## Example: Python + Node.js (No Ruby)

```dockerfile
# syntax=docker/dockerfile:1
FROM ubuntu:22.04 AS layer-base
# ... base content ...

FROM layer-base AS layer-node
# ... node content ...

FROM layer-node AS layer-python
# ... python content ...

FROM layer-python AS dev
WORKDIR /workspace
CMD ["/bin/bash"]
```

## Additional Resources

- [Docker Multi-Stage Builds](https://docs.docker.com/build/building/multi-stage/)
- [VS Code Dev Containers](https://code.visualstudio.com/docs/devcontainers/containers)
- [Dockerfile Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)

