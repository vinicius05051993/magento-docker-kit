#!/bin/bash

set -e

echo ""
echo "========================================"
echo " Magento Environment Preparation "
echo "========================================"
echo ""

#
# OS CHECK
#

if [ ! -f /etc/os-release ]; then
    echo "Unsupported OS"
    exit 1
fi

source /etc/os-release

if [ "$ID" != "ubuntu" ] && [ "$ID" != "debian" ]; then
    echo "This script currently supports Ubuntu/Debian only."
    exit 1
fi

#
# APT UPDATE
#

echo ""
echo "Updating apt repositories..."

sudo apt update

#
# BASIC PACKAGES
#

echo ""
echo "Installing required packages..."

sudo apt install -y \
    curl \
    wget \
    ca-certificates \
    gnupg \
    lsb-release \
    openssl \
    make \
    libnss3-tools

#
# DOCKER
#

if ! command -v docker >/dev/null 2>&1; then

    echo ""
    echo "Installing Docker..."

    sudo mkdir -p /etc/apt/keyrings

    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
        sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

    echo \
      "deb [arch=$(dpkg --print-architecture) \
      signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | \
      sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    sudo apt update

    sudo apt install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin

else

    echo ""
    echo "Docker already installed."

fi

#
# DOCKER GROUP
#

echo ""
echo "Configuring Docker permissions..."

sudo usermod -aG docker "$USER" || true

#
# MKCERT
#

if ! command -v mkcert >/dev/null 2>&1; then

    echo ""
    echo "Installing mkcert..."

    sudo apt install -y mkcert

else

    echo ""
    echo "mkcert already installed."

fi

#
# SYSCTL
#

echo ""
echo "Checking vm.max_map_count..."

CURRENT_MAX_MAP=$(sysctl -n vm.max_map_count)

if [ "$CURRENT_MAX_MAP" -lt "262144" ]; then

    echo "Updating vm.max_map_count..."

    sudo sysctl -w vm.max_map_count=262144

else

    echo "vm.max_map_count already configured."

fi

echo ""
echo "Checking fs.inotify.max_user_watches..."

CURRENT_INOTIFY=$(sysctl -n fs.inotify.max_user_watches)

if [ "$CURRENT_INOTIFY" -lt "524288" ]; then

    echo "Updating fs.inotify.max_user_watches..."

    sudo sysctl -w fs.inotify.max_user_watches=524288

else

    echo "fs.inotify.max_user_watches already configured."

fi

#
# ENV
#

echo ""
echo "Checking .env..."

if [ ! -f .env ]; then

    cp .env.example .env

    echo ".env created."

else

    echo ".env already exists."

fi

#
# DONE
#

echo ""
echo "========================================"
echo " Environment prepared successfully "
echo "========================================"
echo ""

echo "Next steps:"
echo ""
echo "1. Configure your .env"
echo "2. Execute:"
echo ""
echo "make install"
echo ""
echo "make up"
echo ""