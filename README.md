# Magento Docker Kit

Professional Docker-based local development environment for Magento 2.4 using Docker Compose, PHP-FPM 8.3, Nginx, MariaDB, Redis, OpenSearch and RabbitMQ.

Designed for modern Magento development workflows with automated bootstrap, HTTPS local setup and optimized developer experience.

---

# Summary

- [Features](#features)
- [Stack](#stack)
  - [Local Machine Requirements](#local-machine-requirements)
  - [Dockerized Services](#dockerized-services)
- [Supported Platforms](#supported-platforms)
  - [Important](#important)
- [Project Structure](#project-structure)
- [Installation](#installation)
  - [1. Clone repository](#1-clone-repository)
  - [2. Prepare local environment](#2-prepare-local-environment)
  - [3. Configure environment variables](#3-configure-environment-variables)
  - [4. Install Magento](#4-install-magento)
- [Access URLs](#access-urls)
  - [Storefront](#storefront)
  - [Admin Panel](#admin-panel)
- [HTTPS Local Certificates](#https-local-certificates)
- [Docker Services](#docker-services)
  - [Nginx](#nginx)
  - [PHP-FPM](#php-fpm)
  - [MariaDB](#mariadb)
  - [Redis](#redis)
  - [OpenSearch](#opensearch)
  - [RabbitMQ](#rabbitmq)
- [Magento Bootstrap Flow](#magento-bootstrap-flow)
- [Makefile Commands](#makefile-commands)
  - [Install environment](#install-environment)
  - [Start containers](#start-containers)
  - [Stop containers](#stop-containers)
  - [Restart environment](#restart-environment)
  - [View logs](#view-logs)
  - [Access PHP container](#access-php-container)
  - [Reset Magento](#reset-magento)
  - [Destroy environment](#destroy-environment)
  - [Reindex Magento](#reindex-magento)
  - [Flush cache](#flush-cache)
- [PHP Configuration](#php-configuration)
- [Performance Recommendations](#performance-recommendations)
- [Security Notes](#security-notes)
- [Best Practices](#best-practices)
- [Contributing](#contributing)
- [License](#license)

---

# Features

- Magento 2.4 automated installation
- Dockerized local infrastructure
- PHP 8.3 support
- Nginx reverse proxy
- MariaDB 10.6
- Redis cache/session/page-cache
- OpenSearch integration
- RabbitMQ integration
- Local HTTPS using mkcert
- Automated static content deployment
- Automated Magento bootstrap
- Developer mode enabled by default
- Automated environment preparation
- Persistent database volumes
- Docker Compose orchestration

---

# Stack

## Local Machine Requirements

The following tools must be installed on the host machine:

| Tool | Purpose |
|---|---|
| Docker | Container runtime |
| Docker Compose | Multi-container orchestration |
| Make | Development workflow automation |
| mkcert | Trusted local HTTPS certificates |

---

## Dockerized Services

The following services run inside Docker containers:

| Service | Purpose |
|---|---|
| Nginx | Reverse proxy and static assets |
| PHP-FPM 8.3 | Magento runtime |
| MariaDB 10.6 | Magento database |
| Redis | Cache, sessions and page cache |
| OpenSearch | Catalog search engine |
| RabbitMQ | Queue broker |

---

# Supported Platforms

The Docker environment itself can run on:

- Linux
- macOS
- Windows with WSL2

> Native Windows without WSL2 is not officially supported.

---

## Important

The automated environment preparation script:

```bash
prepare.sh
```

currently supports **ONLY**:

- Ubuntu
- Debian-based Linux distributions

The script relies on:

- `apt`
- Debian package repositories
- Debian-based system utilities

Running `prepare.sh` on unsupported operating systems may fail.

Users on:
- macOS
- Fedora
- Arch Linux
- Windows

must manually install:
- Docker
- Docker Compose
- Make
- mkcert

---

# Project Structure

```txt
.
├── docker/                                   # Docker-related configuration files
│
│   ├── php/                                  # PHP-FPM container configuration
│   │
│   │   ├── Dockerfile                        # Builds the custom PHP 8.3 image with all Magento dependencies
│   │   │                                     # Installs required PHP extensions, Composer and system packages
│   │   │
│   │   ├── php.ini                           # Custom PHP configuration
│   │   │                                     # Defines memory_limit, upload limits, opcache and other PHP settings
│   │   │
│   │   └── init-magento.sh                   # Container startup script
│   │                                         # Responsible for:
│   │                                         # - waiting for services
│   │                                         # - downloading Magento
│   │                                         # - installing dependencies
│   │                                         # - running setup:install
│   │                                         # - configuring Redis/OpenSearch
│   │                                         # - static content deployment
│   │                                         # - reindexing
│   │                                         # - cache management
│   │
│   ├── nginx/                                # Nginx configuration files
│   │
│   │   └── default.conf                      # Nginx virtual host configuration
│   │                                         # Handles HTTPS, rewrites, static assets and PHP proxying
│   │
│   └── certs/                                # Local HTTPS certificates directory
│       │                                     # Certificates generated automatically by mkcert
│       │
│       ├── localhost.pem                     # Local SSL certificate
│       └── localhost-key.pem                 # Local SSL private key
│
├── src/                                      # Magento source code directory
│   │                                         # The Magento application is installed here automatically
│   │                                         # Contains:
│   │                                         # - app/
│   │                                         # - vendor/
│   │                                         # - pub/
│   │                                         # - generated/
│   │                                         # - var/
│   │                                         # - bin/
│   │                                         # - composer.json
│   │                                         # - Magento modules and themes
│
├── prepare.sh                                # Local environment bootstrap script
│   │                                         # Installs and validates:
│   │                                         # - Docker
│   │                                         # - Docker Compose
│   │                                         # - Make
│   │                                         # - mkcert
│   │                                         # - Linux sysctl configuration
│
├── Makefile                                  # Development workflow automation
│   │                                         # Provides commands such as:
│   │                                         # - make install
│   │                                         # - make up
│   │                                         # - make down
│   │                                         # - make logs
│   │                                         # - make php
│   │                                         # - make reset
│
├── docker-compose.yml                        # Main Docker Compose configuration
│   │                                         # Defines all infrastructure services:
│   │                                         # - nginx
│   │                                         # - php
│   │                                         # - mariadb
│   │                                         # - redis
│   │                                         # - opensearch
│   │                                         # - rabbitmq
│   │                                         # - volumes
│   │                                         # - ports
│   │                                         # - networks
│
├── .env.example                              # Environment variables template
│   │                                         # Contains example values for:
│   │                                         # - database credentials
│   │                                         # - Magento Marketplace keys
│   │                                         # - admin credentials
│   │                                         # - Redis/OpenSearch settings
│   │                                         # - Magento base URL
│
├── .env                                      # Local environment variables
│   │                                         # Created from .env.example
│   │                                         # Should NEVER be committed
│
├── .gitignore                                # Git ignored files configuration
│   │                                         # Prevents committing:
│   │                                         # - vendor/
│   │                                         # - generated/
│   │                                         # - cache
│   │                                         # - SSL certificates
│   │                                         # - .env
│
└── README.md                                 # Project documentation
                                              # Installation instructions
                                              # Architecture overview
                                              # Troubleshooting
                                              # Development workflow
```

---

# Installation

## 1. Clone repository

```bash
git clone <repository-url>

cd magento-docker-kit
```

---

## 2. Prepare local environment

```bash
bash prepare.sh
```

The prepare script automatically:

- installs Docker
- installs Docker Compose
- installs Make
- installs mkcert
- configures Linux sysctl

---

## 3. Configure environment variables

```bash
cp .env.example .env
```

Configure Magento Marketplace credentials:

```env
MAGENTO_PUBLIC_KEY=
MAGENTO_PRIVATE_KEY=
```

---

## 4. Install Magento

```bash
make install
make up
```

---

# Access URLs

## Storefront

```txt
https://localhost:8443
```

---

## Admin Panel

```txt
https://localhost:8443/painel
```

---

# HTTPS Local Certificates

This project uses `mkcert` to generate trusted local SSL certificates.

Generated certificates:

```txt
docker/certs/localhost.pem
docker/certs/localhost-key.pem
```

---

# Docker Services

## Nginx

Handles:

- HTTPS
- static assets
- Magento rewrites
- PHP proxy

---

## PHP-FPM

Responsible for:

- Magento runtime
- Composer
- Magento CLI
- static content deployment
- bootstrap scripts

---

## MariaDB

Stores:

- products
- customers
- orders
- Magento configuration

---

## Redis

Used for:

- cache backend
- sessions
- full page cache

---

## OpenSearch

Used for:

- catalog search
- indexing
- layered navigation

---

## RabbitMQ

Used for:

- asynchronous queues
- message broker
- consumers

---

# Magento Bootstrap Flow

During container startup:

1. Wait MySQL
2. Wait Redis
3. Wait OpenSearch
4. Configure Composer authentication
5. Download Magento
6. Install dependencies
7. Run `setup:install`
8. Configure Redis
9. Disable unnecessary modules
10. Run `setup:upgrade`
11. Deploy static content
12. Reindex
13. Flush cache
14. Start PHP-FPM

---

# Makefile Commands

## Install environment

```bash
make install
```

---

## Start containers

```bash
make up
```

---

## Stop containers

```bash
make down
```

---

## Restart environment

```bash
make restart
```

---

## View logs

```bash
make logs
```

---

## Access PHP container

```bash
make php
```

---

## Reset Magento

```bash
make reset
```

---

## Destroy environment

```bash
make destroy
```

---

## Reindex Magento

```bash
make reindex
```

---

## Flush cache

```bash
make cache-clean
```

---

# PHP Configuration

Custom PHP configuration is available in:

```txt
docker/php/php.ini
```

Typical configurations include:

- memory_limit
- max_execution_time
- upload_max_filesize
- post_max_size
- opcache
- timezone

---

# Performance Recommendations

Recommended Linux kernel settings:

```bash
sudo sysctl -w vm.max_map_count=262144

sudo sysctl -w fs.inotify.max_user_watches=524288
```

---

# Security Notes

This environment is intended for:

- local development only

Do not use this setup directly in production environments.

---

# Best Practices

- Do not commit `.env`
- Use `.env.example`
- Persist database volumes
- Use HTTPS locally
- Avoid committing generated Magento files

---

# Contributing

1. Fork repository
2. Create feature branch
3. Commit changes
4. Open Pull Request

---

# License

MIT