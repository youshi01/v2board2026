<img src="https://avatars.githubusercontent.com/u/56885001?s=200&v=4" alt="logo" width="130" height="130" align="right"/>

[![](https://img.shields.io/badge/TgChat-@UnOfficialV2board讨论-blue.svg)](https://t.me/unofficialV2board)

## 本分支支持的后端
 - [修改版V2bX](https://github.com/wyx2685/V2bX)
 - [v2node](https://github.com/wyx2685/v2node)

## 原版迁移步骤

按以下步骤进行面板代码文件迁移：

    git remote set-url origin https://github.com/wyx2685/v2board  
    git checkout master  
    ./update.sh  


按以下步骤配置缓存驱动为redis，然后刷新设置缓存，重启队列:

    sed -i 's/^CACHE_DRIVER=.*/CACHE_DRIVER=redis/' .env
    php artisan config:clear
    php artisan config:cache
    php artisan horizon:terminate

最后进入后台重新保存主题： 主题配置-选择default主题-主题设置-确定保存

# **V2Board**

- PHP7.3+
- Composer
- MySQL5.5+
- Redis
- Laravel

## Demo
[Demo_user](https://v2bdemo.v-50.me/)
[Demo_admin](https://v2bdemo.v-50.me/admindashboard)
邮箱和密码可随意输入

## Document
[Click](https://v2board.com)

## Sponsors
Thanks to the open source project license provided by [Jetbrains](https://www.jetbrains.com/)

## Community
🔔Telegram Group: [@unofficialV2board](https://t.me/unofficialV2board)  

## Docker Quick Start

This repository now includes a Docker-based deployment layout with separate services for:

- nginx
- php-fpm app
- Horizon queue worker
- Laravel scheduler
- MySQL
- Redis

`docker-compose.yml` now defaults to the published GHCR images, so you do **not** need to build locally to deploy.

### 1. One-click pull

```bash
docker compose pull
```

Published images:

- `ghcr.io/youshi01/v2board2026-app:latest`
- `ghcr.io/youshi01/v2board2026-nginx:latest`

Each successful `main` build also publishes a commit-specific `sha-...` tag.

### 2. First deployment

Start MySQL and Redis first:

```bash
docker compose up -d mysql redis
```

Default database credentials used by `docker-compose.yml` are:

- `DB_HOST=mysql`
- `DB_PORT=3306`
- `DB_DATABASE=v2board`
- `DB_USERNAME=v2board`
- `DB_PASSWORD=v2board`

Run the installer once:

```bash
docker compose --profile tools run --rm installer
```

The installer is interactive. It will create `.env`, import `database/install.sql`, and create the initial admin account.

Then start the full stack:

```bash
docker compose up -d
```

### 3. One-click update / restart

After the first install, use the following command to pull the latest GHCR images and restart everything:

```bash
docker compose pull && docker compose up -d
```

### 4. Persistent runtime data

Runtime-generated files are persisted outside the image in the Docker runtime volume, including:

- `.env`
- `config/v2board.php`
- `config/theme/*.php`
- `storage/`
- `bootstrap/cache/`

### 5. Custom image tags or port

The site is exposed on port `8080` by default. You can override the default image tags or port with a compose env file:

```bash
cp docker/.env.docker.example .env.docker
```

Example values:

```bash
V2BOARD_HTTP_PORT=8080
V2BOARD_APP_IMAGE=ghcr.io/youshi01/v2board2026-app:latest
V2BOARD_NGINX_IMAGE=ghcr.io/youshi01/v2board2026-nginx:latest
```

Then run compose with that file:

```bash
docker compose --env-file .env.docker pull
docker compose --env-file .env.docker up -d
```

### 6. Reinstall from scratch

Because installation imports `database/install.sql` directly, a clean reinstall should use fresh Docker volumes.

## How to Feedback
Follow the template in the issue to submit your question correctly, and we will have someone follow up with you.
