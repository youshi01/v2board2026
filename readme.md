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

## Docker Deployment Guide

This repository includes a ready-to-run Docker deployment layout with separate services for:

- nginx
- php-fpm app
- Horizon queue worker
- Laravel scheduler
- MySQL
- Redis

`docker-compose.yml` defaults to the published GHCR images, so you do **not** need to build locally.

Published images:

- `ghcr.io/youshi01/v2board2026-app:latest`
- `ghcr.io/youshi01/v2board2026-nginx:latest`

Each successful `main` build also publishes a commit-specific `sha-...` tag.

### 1. Requirements

Make sure the target machine already has:

- Docker
- Docker Compose plugin (`docker compose`)

### 2. One-click pull

Pull the latest published images:

```bash
docker compose pull
```

### 3. One-click deployment

`docker-compose.yml` now includes an `init` service that can auto-install the panel on first boot.

The shortest deployment path is:

```bash
docker compose up -d
```

This one command will:

- start `mysql`
- start `redis`
- run the `init` container once
- auto-install the panel if `.env` does not exist yet
- start `app`, `nginx`, `queue`, and `scheduler`

Default database values in `docker-compose.yml` are:

- `DB_HOST=mysql`
- `DB_PORT=3306`
- `DB_DATABASE=v2board`
- `DB_USERNAME=v2board`
- `DB_PASSWORD=v2board`

The default auto-install admin email is:

- `admin@example.com`

For a real deployment, you should change that before first boot by creating an env file:

```bash
cp docker/.env.docker.example .env.docker
```

Then edit at least:

```bash
V2BOARD_ADMIN_EMAIL=you@example.com
```

And deploy with:

```bash
docker compose --env-file .env.docker up -d
```

### 4. How to get the generated admin password

The one-click install still uses the project's original installer, so the admin password is generated automatically.

After first startup, read it from the init logs:

```bash
docker compose logs init
```

You will see output similar to:

- 管理员邮箱：...
- 管理员密码：...

After startup, open:

- `http://<your-server-ip>:8080`

If you changed the port, use your custom port instead.

### 5. One-click update / restart

After the first install, update and restart with:

```bash
docker compose pull && docker compose up -d
```

### 6. Persistent runtime data

Runtime-generated data is stored in Docker volumes, including:

- `.env`
- `config/v2board.php`
- `config/theme/*.php`
- `storage/`
- `bootstrap/cache/`

That means container recreation will not wipe your panel configuration by default.

### 7. Custom image tags or custom port

If you want to pin a specific image tag or change the HTTP port, create a compose env file:

```bash
cp docker/.env.docker.example .env.docker
```

Example:

```bash
V2BOARD_HTTP_PORT=8080
V2BOARD_APP_IMAGE=ghcr.io/youshi01/v2board2026-app:latest
V2BOARD_NGINX_IMAGE=ghcr.io/youshi01/v2board2026-nginx:latest
```

Then use it like this:

```bash
docker compose --env-file .env.docker pull
docker compose --env-file .env.docker up -d
```

If you want to lock deployment to a specific build, replace `latest` with a `sha-...` tag.

### 8. Common operations

#### View running containers

```bash
docker compose ps
```

#### View logs

```bash
docker compose logs -f
```

#### Restart services

```bash
docker compose restart
```

#### Stop services

```bash
docker compose down
```

### 9. Reinstall from scratch

Because installation imports `database/install.sql` directly, a clean reinstall should use fresh Docker volumes. If you really want a clean reset, remove the compose volumes and run the install process again.

## How to Feedback
Follow the template in the issue to submit your question correctly, and we will have someone follow up with you.
