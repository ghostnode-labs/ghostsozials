#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only
# GhostSocials Test-Umgebung (Option R): Ruby + PostgreSQL + Redis + Bundle fuer die RSpec-Suite des Mastodon-Forks.
#
#   tools/test-env.sh <checkout> [setup]              Umgebung herstellen (idempotent), nichts ausfuehren
#   tools/test-env.sh <checkout> rspec [Pfade/Optionen]   Specs ausfuehren (stellt die Umgebung bei Bedarf her)
#   tools/test-env.sh <checkout> shell [Befehl ...]    Befehl (oder bash) in der Test-Umgebung ausfuehren
#   tools/test-env.sh <checkout> env                   Umgebungsvariablen zum Einlesen ausgeben (eval "$(... env)")
#
# <checkout> = Mastodon-Fork-Verzeichnis (auch ein Worktree). Nur Mocks, keine echten Konten/Server (WebMock in der Suite).
# Netz: nur Paketquellen (apt, rubygems, npm), github.com (ruby-build), cache.ruby-lang.org (Ruby), nodejs.org (Node). Keine Geheimnisse.
# Anpassbar per Umgebungsvariable: GS_RUBIES (/opt/rubies), GS_NODES (/opt/node), GS_PG_DIR (/var/lib/ghostsozials-pg), GS_PG_PORT (5432),
# GS_REDIS_PORT (6379), GS_DB_USER (mastodon), GS_SKIP_APT=1, GS_JOBS (Compile-Jobs).
set -euo pipefail

RUBY_BUILD_TAG="v20261209"                 # gepinnter ruby-build-Tag (Commit e60a7cdf7c)
RUBY_BUILD_REPO="https://github.com/rbenv/ruby-build.git"
# Fallback fuer Ruby-Versionen, die ruby-build noch nicht kennt: SHA-256 aus dem offiziellen Index cache.ruby-lang.org/pub/ruby/index.txt.
declare -A RUBY_SHA256=(
  [4.0.10]="b53eef3371fa5d3e3b74340edcd015f06d5d8853968d4e539a5264fce41ed9f1"
)
GS_RUBIES="${GS_RUBIES:-/opt/rubies}"
GS_NODES="${GS_NODES:-/opt/node}"
GS_PG_DIR="${GS_PG_DIR:-/var/lib/ghostsozials-pg}"
GS_PG_PORT="${GS_PG_PORT:-5432}"
GS_REDIS_PORT="${GS_REDIS_PORT:-6379}"
GS_DB_USER="${GS_DB_USER:-mastodon}"
GS_JOBS="${GS_JOBS:-$(nproc)}"

log() { printf '[test-env] %s\n' "$*" >&2; }
die() { printf '[test-env] FEHLER: %s\n' "$*" >&2; exit 1; }
need_root() { [ "$(id -u)" = 0 ] || die "root noetig fuer: $1 (oder GS_SKIP_APT=1 und Pakete selbst installieren)"; }

[ $# -ge 1 ] || die "Aufruf: $0 <mastodon-checkout> [setup|rspec ...|shell ...|env]"
CHECKOUT="$(cd "$1" && pwd)" || die "Verzeichnis fehlt: $1"
shift
CMD="${1:-setup}"; [ $# -gt 0 ] && shift || true
[ -f "$CHECKOUT/.ruby-version" ] && [ -f "$CHECKOUT/Gemfile" ] || die "$CHECKOUT ist kein Mastodon-Checkout"
RUBY_VER="$(tr -d '[:space:]' < "$CHECKOUT/.ruby-version")"
RUBY_PREFIX="$GS_RUBIES/$RUBY_VER"
NODE_VER="$(tr -d '[:space:]v' < "$CHECKOUT/.nvmrc" 2>/dev/null || true)"
# .nvmrc kann "26.13" (ohne Patch) enthalten: dann den neuesten bereits installierten Patch nehmen, sonst 0 (-> wird aufgeloest)
if [[ "$NODE_VER" =~ ^[0-9]+\.[0-9]+$ ]]; then
  _have="$(ls "$GS_NODES" 2>/dev/null | grep -E "^${NODE_VER//./\\.}\.[0-9]+$" | sort -V | tail -1 || true)"
  NODE_VER="${_have:-$NODE_VER}"
fi
NODE_PREFIX="$GS_NODES/$NODE_VER"

# ---------------------------------------------------------------- 1. apt
APT_PKGS=(build-essential git curl ca-certificates jq xz-utils pkg-config autoconf bison
  libssl-dev zlib1g-dev libyaml-dev libreadline-dev libffi-dev libgdbm-dev libgdbm-compat-dev libgmp-dev
  libpq-dev libicu-dev libidn-dev libxml2-dev libxslt1-dev
  postgresql postgresql-client redis-server ffmpeg imagemagick libvips42t64 libjemalloc2 file)
install_apt() {
  [ "${GS_SKIP_APT:-0}" = 1 ] && return 0
  local missing=() p
  for p in "${APT_PKGS[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); done
  [ ${#missing[@]} -eq 0 ] && return 0
  need_root "apt-get install ${missing[*]}"
  log "apt: installiere ${missing[*]}"
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq --no-install-recommends "${missing[@]}" >/dev/null
}

# ---------------------------------------------------------------- 2. Ruby (ruby-build)
install_ruby() {
  if [ -x "$RUBY_PREFIX/bin/ruby" ]; then return 0; fi
  need_root "Ruby nach $GS_RUBIES installieren"
  local tmp; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' RETURN
  log "ruby-build $RUBY_BUILD_TAG holen"
  git clone -q --depth 1 --branch "$RUBY_BUILD_TAG" -c advice.detachedHead=false "$RUBY_BUILD_REPO" "$tmp/ruby-build"
  local defs="$tmp/ruby-build/share/ruby-build" def="$RUBY_VER"
  if [ ! -f "$defs/$RUBY_VER" ]; then
    local sha="${RUBY_SHA256[$RUBY_VER]:-}" minor="${RUBY_VER%.*}"
    if [ -z "$sha" ]; then
      log "keine ruby-build-Definition fuer $RUBY_VER, hole SHA-256 aus dem offiziellen Ruby-Index"
      sha="$(curl -fsS https://cache.ruby-lang.org/pub/ruby/index.txt | awk -F'\t' -v v="ruby-$RUBY_VER" '$1==v && $2 ~ /\.tar\.gz$/ {print $4; exit}')"
      [ -n "$sha" ] || die "SHA-256 fuer ruby-$RUBY_VER nicht gefunden"
    fi
    # Definition aus der naechstaelteren Patch-Version ableiten (OpenSSL-Zeile + enable_shared), nur Version/SHA ersetzen
    local base; base="$(ls "$defs" | grep -E "^${minor//./\\.}\.[0-9]+$" | sort -V | tail -1)"
    [ -n "$base" ] || die "keine Basis-Definition fuer Ruby $minor in ruby-build"
    log "Definition $RUBY_VER aus $base abgeleitet (SHA-256 $sha)"
    { grep -v '^install_package "ruby-' "$defs/$base"
      echo "install_package \"ruby-$RUBY_VER\" \"https://cache.ruby-lang.org/pub/ruby/$minor/ruby-$RUBY_VER.tar.gz#$sha\" enable_shared standard"
    } > "$defs/$RUBY_VER"
  fi
  log "kompiliere Ruby $RUBY_VER nach $RUBY_PREFIX (make -j$GS_JOBS)"
  mkdir -p "$GS_RUBIES"
  MAKE_OPTS="-j$GS_JOBS" RUBY_CONFIGURE_OPTS="--disable-install-doc ${RUBY_CONFIGURE_OPTS:-}" \
    "$tmp/ruby-build/bin/ruby-build" "$def" "$RUBY_PREFIX" >&2
}

# ---------------------------------------------------------------- 2b. Node (nodejs.org) + Yarn (corepack) -- die Specs brauchen das Vite-Manifest
install_node() {
  [ -n "$NODE_VER" ] || return 0
  [ -x "$NODE_PREFIX/bin/node" ] && return 0
  need_root "Node nach $GS_NODES installieren"
  local full="$NODE_VER"
  if [[ "$full" =~ ^[0-9]+\.[0-9]+$ ]]; then   # x.y -> neuester Patch laut nodejs.org/dist/index.json
    full="$(curl -fsS https://nodejs.org/dist/index.json | jq -r --arg p "v$full." '[.[].version | select(startswith($p))][0] | ltrimstr("v")')"
    [ -n "$full" ] && [ "$full" != null ] || die "keine Node-Version $NODE_VER gefunden"
    NODE_PREFIX="$GS_NODES/$full"; [ -x "$NODE_PREFIX/bin/node" ] && return 0
  fi
  [[ "$full" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die ".nvmrc muss eine volle Version enthalten (x.y.z), gefunden: $NODE_VER"
  local tmp; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' RETURN
  local f="node-v$full-linux-x64.tar.xz" base="https://nodejs.org/dist/v$full"
  log "Node $full holen"
  curl -fsS -o "$tmp/$f" "$base/$f"
  ( cd "$tmp" && curl -fsS "$base/SHASUMS256.txt" | grep " $f\$" | sha256sum -c - >/dev/null ) || die "SHA-256 von $f stimmt nicht"
  mkdir -p "$GS_NODES"; tar -xJf "$tmp/$f" -C "$tmp"; mv "$tmp/node-v$full-linux-x64" "$NODE_PREFIX"
  "$NODE_PREFIX/bin/corepack" enable --install-directory "$NODE_PREFIX/bin"
}

# ---------------------------------------------------------------- 3. PostgreSQL (eigener Cluster, trust, nur 127.0.0.1)
PG_BIN="$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1 || true)"
as_postgres() { if [ "$(id -u)" = 0 ]; then setpriv --reuid=postgres --regid=postgres --init-groups "$@"; else "$@"; fi; }
start_postgres() {
  if pg_isready -q -h 127.0.0.1 -p "$GS_PG_PORT" 2>/dev/null; then :; else
    [ -n "$PG_BIN" ] || die "PostgreSQL-Server nicht installiert"
    need_root "PostgreSQL starten"
    if [ ! -f "$GS_PG_DIR/PG_VERSION" ]; then
      log "initdb in $GS_PG_DIR"
      mkdir -p "$GS_PG_DIR"; chown postgres:postgres "$GS_PG_DIR"; chmod 700 "$GS_PG_DIR"
      as_postgres "$PG_BIN/initdb" -D "$GS_PG_DIR" -E UTF8 --locale=C.UTF-8 -A trust >/dev/null
    fi
    mkdir -p /run/ghostsozials-pg; chown postgres:postgres /run/ghostsozials-pg
    log "starte PostgreSQL auf 127.0.0.1:$GS_PG_PORT"
    # Test-Cluster: fsync aus (nur Wegwerf-Daten) fuer Geschwindigkeit
    as_postgres "$PG_BIN/pg_ctl" -D "$GS_PG_DIR" -w -l "$GS_PG_DIR/server.log" \
      -o "-p $GS_PG_PORT -c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/ghostsozials-pg -c fsync=off -c synchronous_commit=off -c full_page_writes=off" start >/dev/null
  fi
  psql -h 127.0.0.1 -p "$GS_PG_PORT" -U postgres -d postgres -Atc "select 1 from pg_roles where rolname='$GS_DB_USER'" 2>/dev/null | grep -q 1 \
    || psql -h 127.0.0.1 -p "$GS_PG_PORT" -U postgres -d postgres -qc "create role \"$GS_DB_USER\" superuser login" >/dev/null
}

# ---------------------------------------------------------------- 4. Redis
start_redis() {
  if redis-cli -h 127.0.0.1 -p "$GS_REDIS_PORT" ping 2>/dev/null | grep -q PONG; then return 0; fi
  log "starte Redis auf 127.0.0.1:$GS_REDIS_PORT"
  redis-server --bind 127.0.0.1 --port "$GS_REDIS_PORT" --save "" --appendonly no --daemonize yes \
    --logfile /var/log/ghostsozials-redis.log >/dev/null 2>&1 || redis-server --bind 127.0.0.1 --port "$GS_REDIS_PORT" --save "" --appendonly no --daemonize yes >/dev/null
  for _ in 1 2 3 4 5 6 7 8 9 10; do redis-cli -h 127.0.0.1 -p "$GS_REDIS_PORT" ping 2>/dev/null | grep -q PONG && return 0; sleep 0.5; done
  die "Redis startet nicht"
}

# ---------------------------------------------------------------- 5. Umgebung
export_env() {
  export PATH="$RUBY_PREFIX/bin:$PATH"
  [ -x "$NODE_PREFIX/bin/node" ] && export PATH="$NODE_PREFIX/bin:$PATH"
  export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
  export RAILS_ENV=test NODE_ENV=test
  export DB_HOST=127.0.0.1 DB_PORT="$GS_PG_PORT" DB_USER="$GS_DB_USER" DB_PASS=
  export REDIS_HOST=127.0.0.1 REDIS_PORT="$GS_REDIS_PORT"
  export BUNDLE_PATH="$CHECKOUT/vendor/bundle" BUNDLE_WITHOUT="production" BUNDLE_JOBS="$GS_JOBS"
  export DISABLE_SIMPLECOV=true
  export MALLOC_ARENA_MAX=2
  # libjemalloc nicht vorladen (Ruby-Tests brauchen es nicht)
  unset LD_PRELOAD || true
}

# Gem-Verzeichnisse lokal ignorieren (nicht in .gitignore des Forks)
exclude_local() {
  local common; common="$(git -C "$CHECKOUT" rev-parse --git-common-dir 2>/dev/null)" || return 0
  case "$common" in /*) ;; *) common="$CHECKOUT/$common" ;; esac
  mkdir -p "$common/info"; touch "$common/info/exclude"
  local p; for p in /vendor/bundle /.bundle /log/ /tmp/ /coverage/ /public/assets/ /public/packs/ /public/packs-test/ /node_modules/; do
    grep -qxF "$p" "$common/info/exclude" || echo "$p" >> "$common/info/exclude"
  done
}

setup_app() {
  cd "$CHECKOUT"
  exclude_local
  export_env
  bundle config set --local path vendor/bundle >/dev/null
  bundle config set --local without production >/dev/null
  if ! bundle check >/dev/null 2>&1; then
    log "bundle install (-j$GS_JOBS)"
    bundle install --jobs "$GS_JOBS" --retry 3 >&2
  fi
  # Frontend einmal bauen (Vite-Manifest in public/packs), neu nur wenn sich JS/yarn.lock aendern
  local stamp; stamp="$( (cd "$CHECKOUT"; find app/javascript config/vite vite.config.mts yarn.lock package.json -type f -print0 2>/dev/null | sort -z | xargs -0 sha256sum | sha256sum) | cut -d' ' -f1)"
  if [ ! -f public/packs/.vite/manifest.json ] || [ "$(cat tmp/.gs-assets-stamp 2>/dev/null)" != "$stamp" ]; then
    log "yarn install + assets:precompile"
    yarn install --immutable >&2
    bin/rails assets:precompile >&2
    mkdir -p tmp; echo "$stamp" > tmp/.gs-assets-stamp
  fi
  local db="${DB_NAME:-mastodon}_test"
  if ! psql -h 127.0.0.1 -p "$GS_PG_PORT" -U "$GS_DB_USER" -d postgres -Atc "select 1 from pg_database where datname='$db'" | grep -q 1; then
    log "db:create db:schema:load (test)"
    bin/rails db:create db:schema:load >&2
  fi
}

case "$CMD" in
  env) export_env; export -p | grep -E ' (PATH|RAILS_ENV|NODE_ENV|DB_[A-Z]+|REDIS_[A-Z]+|BUNDLE_[A-Z]+|DISABLE_SIMPLECOV|MALLOC_ARENA_MAX)=' ; exit 0 ;;
esac

install_apt
install_ruby
install_node
start_postgres
start_redis
setup_app

case "$CMD" in
  setup) log "fertig. Ruby $("$RUBY_PREFIX/bin/ruby" -v | cut -d' ' -f2), PostgreSQL :$GS_PG_PORT, Redis :$GS_REDIS_PORT" ;;
  rspec) cd "$CHECKOUT"; exec bundle exec rspec "$@" ;;
  shell) cd "$CHECKOUT"; if [ $# -gt 0 ]; then exec "$@"; else exec bash; fi ;;
  *) die "unbekannter Befehl: $CMD (setup|rspec|shell|env)" ;;
esac
