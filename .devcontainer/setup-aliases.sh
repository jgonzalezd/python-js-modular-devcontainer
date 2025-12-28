#!/bin/bash

# Alias Setup Script
# This script sets up persistent aliases and fixes npm configuration for the devcontainer

echo "Setting up development environment..."

# Fix npm configuration issues with nvm
echo "Fixing npm configuration..."
if [ -f "/home/vscode/.npmrc" ]; then
    # Remove problematic globalconfig and prefix settings
    sed -i '/^globalconfig=/d' /home/vscode/.npmrc
    sed -i '/^prefix=/d' /home/vscode/.npmrc
    echo "Removed problematic npm config settings from .npmrc"
else
    echo "No .npmrc file found - npm config is clean"
fi

echo "Setting up development aliases..."

# Ensure login shells have RVM configuration (only if RVM is installed)
BASH_PROFILE_PATH="/home/vscode/.bash_profile"
if [ -f "/home/vscode/.rvm/scripts/rvm" ]; then
    if [ ! -f "$BASH_PROFILE_PATH" ]; then
        echo "Creating .bash_profile for RVM configuration..."
        echo '' >> $BASH_PROFILE_PATH
        echo '# RVM Configuration' >> $BASH_PROFILE_PATH
        echo '[ -s ~/.rvm/scripts/rvm ] && source ~/.rvm/scripts/rvm' >> $BASH_PROFILE_PATH
        echo "rvm use \${RUBY_VERSION:-3.2.2} --default 2>/dev/null || true" >> $BASH_PROFILE_PATH
        echo '' >> $BASH_PROFILE_PATH
        echo '# Source .bashrc for aliases and functions' >> $BASH_PROFILE_PATH
        echo 'if [ -f ~/.bashrc ]; then' >> $BASH_PROFILE_PATH
        echo '    . ~/.bashrc' >> $BASH_PROFILE_PATH
        echo 'fi' >> $BASH_PROFILE_PATH
    else
        echo "RVM detected but .bash_profile already exists - skipping RVM setup"
    fi
else
    echo "RVM not installed (WITH_RUBY=false) - skipping RVM configuration"
fi

# Create or append to .bashrc with development aliases
cat >> /home/vscode/.bashrc << 'EOF'

# Development Environment Aliases
alias switch-ruby='if command -v rvm >/dev/null 2>&1; then echo "Available Ruby versions:" && rvm list; else echo "Ruby/RVM not installed"; fi'
alias switch-python='if command -v pyenv >/dev/null 2>&1; then echo "Available Python versions:" && pyenv versions; else echo "Python/pyenv not installed"; fi'
alias switch-node='if command -v nvm >/dev/null 2>&1 || [ -s "$NVM_DIR/nvm.sh" ]; then echo "Available Node versions:" && nvm list; else echo "Node/nvm not installed"; fi'
EOF

echo "Development environment configured successfully!"
echo "- Fixed npm configuration issues with nvm"
echo "- Set up development aliases"
echo ""
echo "Available aliases:"
echo "  - switch-ruby: Show Ruby versions (if RVM installed)"
echo "  - switch-python: Show Python versions (if pyenv installed)"
echo "  - switch-node: Show Node versions (if nvm installed)"
