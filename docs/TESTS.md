# Tests der Option R (Mastodon-Fork, RSpec)

Skript: `tools/test-env.sh <checkout> [setup | rspec <Pfade/Optionen> | shell [Befehl] | env]`
(`<checkout>` = Mastodon-Fork oder dessen Worktree, z. B. `/home/user/mastodon/.claude/worktrees/r0`).

```bash
# einmal herstellen (idempotent; erster Lauf ca. 4 Minuten, danach ca. 1 Sekunde)
bash tools/test-env.sh /home/user/mastodon/.claude/worktrees/r0 setup
# Specs ausfuehren (stellt die Umgebung bei Bedarf selbst her)
bash tools/test-env.sh /home/user/mastodon/.claude/worktrees/r0 rspec spec/ghostnode/
bash tools/test-env.sh /home/user/mastodon/.claude/worktrees/r0 rspec            # komplette Suite
# Umgebung fuer eigene Befehle
eval "$(bash tools/test-env.sh <checkout> env)"
```

## Was das Skript tut
- **apt**: fehlende Pakete (Build-Werkzeuge, libpq/icu/idn/yaml/ssl, PostgreSQL, Redis, ffmpeg, ImageMagick, libvips, jq) – nur mit root.
- **Ruby**: Version aus `.ruby-version` nach `/opt/rubies/<ver>` per **ruby-build** (gepinnter Tag `v20261209`). Kennt ruby-build die Version noch nicht (z. B. 4.0.10), wird die Definition aus der naechstaelteren Patch-Version abgeleitet; die SHA-256 ist im Skript gepinnt bzw. kommt aus dem offiziellen Index `cache.ruby-lang.org/pub/ruby/index.txt`.
- **Node/Yarn**: Version aus `.nvmrc` nach `/opt/node/<ver>` (nodejs.org, SHA-256 geprueft), Yarn ueber corepack. Noetig, weil die Specs das Vite-Manifest (`public/packs`) brauchen: `bin/rails assets:precompile` laeuft nur bei Aenderungen an `app/javascript`, `yarn.lock` usw. neu (Stempel `tmp/.gs-assets-stamp`).
- **PostgreSQL**: eigener Test-Cluster in `/var/lib/ghostsozials-pg`, nur `127.0.0.1:5432`, `trust`-Anmeldung, Rolle `mastodon` (Superuser), `fsync=off` (Wegwerfdaten). Laeuft schon ein Server auf dem Port, wird er wiederverwendet.
- **Redis**: `127.0.0.1:6379`, ohne Speicherung.
- **Bundle**: `vendor/bundle` im Checkout (ohne Gruppe `production`), danach `db:create db:schema:load` fuer `mastodon_test`.
- Setzt `RAILS_ENV=test`, `DB_HOST/DB_USER/…`, `REDIS_HOST/PORT`. Keine Geheimnisse, kein Zugriff auf echte Konten oder Server (WebMock in der Suite).
- `vendor/bundle`, `node_modules`, `public/packs`, `log`, `tmp` werden lokal in `.git/info/exclude` des Checkouts eingetragen (nicht in `.gitignore`).

## Einstellungen (Umgebungsvariablen)
`GS_RUBIES`, `GS_NODES`, `GS_PG_DIR`, `GS_PG_PORT`, `GS_REDIS_PORT`, `GS_DB_USER`, `GS_JOBS`, `GS_SKIP_APT=1` (apt ueberspringen).

## Hinweise
- Der Lead fuehrt die komplette Suite selbst aus; Ergebnisse von Helfern ersetzen das nicht.
- Dienste und Installationen liegen im Container und sind nach einem Neustart weg – das Skript stellt sie neu her.
- Die `apt-get update`-Warnungen zu GPG/`/tmp` im Container sind harmlos (vorhandene Indizes werden benutzt).
