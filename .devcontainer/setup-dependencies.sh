#!/bin/bash

# ============================================================================
# DEPRECATED: This script is no longer used by devcontainer initialization
# ============================================================================
# This script has been replaced by per-subproject setup-dependencies.sh scripts
# that live in each subproject directory (e.g., project-livewire/setup-dependencies.sh)
#
# The new approach:
# - Each subproject has its own setup-dependencies.sh script
# - Scripts detect Node version from .nvmrc or package.json
# - Scripts use uv for Python dependency management
# - Scripts are self-contained and portable
#
# To use: cd <subproject> && ./setup-dependencies.sh
# ============================================================================

# Install dependencies for the full-stack-py-js project
echo "Installing dependencies..."

# Install and setup Node.js using nvm
echo "Setting up Node.js with nvm..."

# Check if nvm is already installed
if ! command -v nvm &> /dev/null; then
    echo "Installing nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
    
    # Load nvm in current session
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
    
    # Add to .bashrc for permanent access
    if ! grep -q "export NVM_DIR" ~/.bashrc; then
        echo 'export NVM_DIR="$HOME/.nvm"' >> ~/.bashrc
        echo '[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"' >> ~/.bashrc
        echo '[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"' >> ~/.bashrc
    fi
    
    echo "nvm installed successfully!"
else
    echo "nvm is already installed."
    # Load nvm in current session
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
fi

# Install and use Node.js 20 (LTS)
echo "Installing Node.js 20 (LTS)..."
nvm install 20
nvm use 20
nvm alias default 20

# Get the exact version for .nvmrc
NODE_VERSION=$(nvm current)
echo "Using Node.js version: $NODE_VERSION"

# Create .nvmrc file in frontend directory for auto-switching
echo "Creating .nvmrc file for auto-switching..."
if [ -f "frontend/.nvmrc" ]; then
    echo "frontend/.nvmrc already exists, checking if it matches current version..."
    CURRENT_NVMRC=$(cat frontend/.nvmrc | tr -d '[:space:]')
    if [ "$CURRENT_NVMRC" != "$NODE_VERSION" ]; then
        echo "Updating frontend/.nvmrc from $CURRENT_NVMRC to $NODE_VERSION"
        echo "$NODE_VERSION" > frontend/.nvmrc
    else
        echo "frontend/.nvmrc already matches current version ($NODE_VERSION)"
    fi
else
    echo "Creating new frontend/.nvmrc with version $NODE_VERSION"
    echo "$NODE_VERSION" > frontend/.nvmrc
fi

# Add auto-switching to .bashrc if not already present
if ! grep -q "nvm use" ~/.bashrc; then
    echo 'cd() { builtin cd "$@"; if [[ -f .nvmrc ]]; then nvm use; fi }' >> ~/.bashrc
fi

echo "Node.js version: $(node --version)"
echo "npm version: $(npm --version)"

# Install frontend dependencies
echo "Installing frontend dependencies..."
cd frontend
npm install
cd ..

# Install Python dependencies
echo "Installing Python dependencies..."

# Check if uv is already installed
if ! command -v uv &> /dev/null; then
    echo "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    
    # Add uv to PATH for current session
    export PATH="$HOME/.local/bin:$PATH"
    
    # Add to .bashrc for permanent access
    if ! grep -q "export PATH=\"\$HOME/.local/bin:\$PATH\"" ~/.bashrc; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
    fi
    
    echo "uv installed successfully!"
else
    echo "uv is already installed."
fi

# Initialize backend project if pyproject.toml doesn't exist
if [ ! -f "backend/pyproject.toml" ]; then
    echo "Initializing backend project..."
    cd backend
    export PATH="$HOME/.local/bin:$PATH"
    uv init .
    cd ..
fi

# Install Claude code globally
echo "Installing Claude code globally..."
npm install -g @anthropic-ai/claude-code

echo "All dependencies installation completed!"
