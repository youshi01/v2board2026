#!/usr/bin/env bash
set -Eeuo pipefail

APP_ROOT=/var/www/html
RUNTIME_ROOT=${V2BOARD_RUNTIME_ROOT:-/runtime}
RUNTIME_CONFIG_ROOT="${RUNTIME_ROOT}/config"
RUNTIME_THEME_ROOT="${RUNTIME_CONFIG_ROOT}/theme"
RUNTIME_STORAGE_ROOT="${RUNTIME_ROOT}/storage"
RUNTIME_BOOTSTRAP_CACHE_ROOT="${RUNTIME_ROOT}/bootstrap-cache"
RUNTIME_ENV_FILE="${RUNTIME_ROOT}/.env"
RUNTIME_V2BOARD_CONFIG="${RUNTIME_CONFIG_ROOT}/v2board.php"

log() {
  printf '[v2board-entrypoint] %s\n' "$*"
}

fail() {
  log "ERROR: $*"
  exit 1
}

replace_with_symlink() {
  local target="$1"
  local link_path="$2"

  mkdir -p "$(dirname "$link_path")"

  if [ -L "$link_path" ]; then
    rm -f "$link_path"
  elif [ -e "$link_path" ]; then
    rm -rf "$link_path"
  fi

  ln -s "$target" "$link_path"
}

ensure_runtime_layout() {
  mkdir -p \
    "$RUNTIME_ROOT" \
    "$RUNTIME_CONFIG_ROOT" \
    "$RUNTIME_THEME_ROOT" \
    "$RUNTIME_STORAGE_ROOT/app/public" \
    "$RUNTIME_STORAGE_ROOT/framework/cache/data" \
    "$RUNTIME_STORAGE_ROOT/framework/sessions" \
    "$RUNTIME_STORAGE_ROOT/framework/views" \
    "$RUNTIME_STORAGE_ROOT/logs/queue" \
    "$RUNTIME_BOOTSTRAP_CACHE_ROOT"
}

wire_runtime_directories() {
  replace_with_symlink "$RUNTIME_STORAGE_ROOT" "$APP_ROOT/storage"
  replace_with_symlink "$RUNTIME_BOOTSTRAP_CACHE_ROOT" "$APP_ROOT/bootstrap/cache"
  replace_with_symlink "$RUNTIME_THEME_ROOT" "$APP_ROOT/config/theme"
}

wire_runtime_files() {
  local require_env="${1:-0}"

  if [ -f "$RUNTIME_ENV_FILE" ]; then
    if [ -L "$APP_ROOT/.env" ] || [ ! -e "$APP_ROOT/.env" ]; then
      rm -f "$APP_ROOT/.env"
      ln -s "$RUNTIME_ENV_FILE" "$APP_ROOT/.env"
    elif [ "$APP_ROOT/.env" != "$RUNTIME_ENV_FILE" ]; then
      rm -f "$APP_ROOT/.env"
      ln -s "$RUNTIME_ENV_FILE" "$APP_ROOT/.env"
    fi
  elif [ "$require_env" = "1" ]; then
    fail "Missing ${RUNTIME_ENV_FILE}. Run the installer first: docker compose --profile tools run --rm installer"
  fi

  if [ -f "$RUNTIME_V2BOARD_CONFIG" ]; then
    rm -f "$APP_ROOT/config/v2board.php"
    ln -s "$RUNTIME_V2BOARD_CONFIG" "$APP_ROOT/config/v2board.php"
  elif [ -L "$APP_ROOT/config/v2board.php" ]; then
    rm -f "$APP_ROOT/config/v2board.php"
  fi
}

fix_permissions() {
  chown -R www-data:www-data "$RUNTIME_ROOT"
}

prepare_runtime() {
  ensure_runtime_layout
  wire_runtime_directories
  wire_runtime_files 0
  fix_permissions
}

persist_generated_files() {
  if [ -f "$APP_ROOT/.env" ] && [ ! -L "$APP_ROOT/.env" ]; then
    mv "$APP_ROOT/.env" "$RUNTIME_ENV_FILE"
    ln -s "$RUNTIME_ENV_FILE" "$APP_ROOT/.env"
  fi

  if [ -f "$APP_ROOT/config/v2board.php" ] && [ ! -L "$APP_ROOT/config/v2board.php" ]; then
    mv "$APP_ROOT/config/v2board.php" "$RUNTIME_V2BOARD_CONFIG"
    ln -s "$RUNTIME_V2BOARD_CONFIG" "$APP_ROOT/config/v2board.php"
  fi

  fix_permissions
}

run_install() {
  if [ -f "$RUNTIME_ENV_FILE" ] || [ -e "$APP_ROOT/.env" ]; then
    fail "Installer cannot run because .env already exists. Remove the runtime volume if you want a fresh install."
  fi

  prepare_runtime
  log "Starting interactive installer"
  php artisan v2board:install
  persist_generated_files
  log "Installer finished. Runtime files were moved into ${RUNTIME_ROOT}."
}

run_auto_install() {
  local db_host="${V2BOARD_DB_HOST:-${DB_HOST:-mysql}}"
  local db_database="${V2BOARD_DB_DATABASE:-${MYSQL_DATABASE:-${DB_DATABASE:-v2board}}}"
  local db_username="${V2BOARD_DB_USERNAME:-${MYSQL_USER:-${DB_USERNAME:-v2board}}}"
  local db_password="${V2BOARD_DB_PASSWORD:-${MYSQL_PASSWORD:-${DB_PASSWORD:-v2board}}}"
  local admin_email="${V2BOARD_ADMIN_EMAIL:-admin@example.com}"

  prepare_runtime

  if [ -f "$RUNTIME_ENV_FILE" ]; then
    log "Runtime .env already exists. Skipping auto-install."
    return 0
  fi

  if [ -e "$APP_ROOT/.env" ]; then
    fail "App-root .env exists before auto-install. Remove the runtime volume if you want a fresh install."
  fi

  log "Starting non-interactive installer for ${admin_email}"
  printf '%s\n%s\n%s\n%s\n%s\n' \
    "$db_host" \
    "$db_database" \
    "$db_username" \
    "$db_password" \
    "$admin_email" \
    | php artisan v2board:install
  persist_generated_files
  log "Auto-install finished. Read 'docker compose logs init' to get the generated admin password."
}

run_scheduler() {
  while true; do
    php artisan schedule:run --verbose --no-interaction || true
    sleep "${SCHEDULE_INTERVAL:-60}"
  done
}

main() {
  local cmd="${1:-php-fpm}"

  case "$cmd" in
    install)
      shift || true
      run_install "$@"
      ;;
    install:auto)
      shift || true
      run_auto_install "$@"
      ;;
    php-fpm)
      shift || true
      prepare_runtime
      wire_runtime_files 1
      exec php-fpm "$@"
      ;;
    horizon)
      shift || true
      prepare_runtime
      wire_runtime_files 1
      exec php artisan horizon "$@"
      ;;
    scheduler)
      shift || true
      prepare_runtime
      wire_runtime_files 1
      run_scheduler "$@"
      ;;
    *)
      prepare_runtime
      wire_runtime_files 0
      exec "$@"
      ;;
  esac
}

main "$@"
