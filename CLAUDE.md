# GhostSocials (ghostsozials) – working rules

- Answer the owner in **German**; decide sensibly yourself instead of asking ("wähle immer die logische Anforderung").
- GhostSocials = the new federated social network of GhostNode (ActivityPub): microblogging (Mastodon-like) + photos (Pixelfed-like).
  It will **replace the Mastodon instance** on `social.<domain>`; until the planned cutover Mastodon keeps running unchanged.
  The plan is `docs/PLAN.md` (German) – stages E0…En; work stage by stage, one branch `work/<stage>` each.
- Part of the GhostNode online system; website rules apply (see ghostnode-labs/ghostenode `CLAUDE.md`). Adapted for this repo:
  - PHP 8.4 **without a framework**, every change must work on **SQLite and MariaDB/MySQL** (test both). Schema only through the migration list in `src/Db/migrations/`, additive, never drop user data.
  - No secrets in code, Git or chat (server env / `/etc/ghostnode/ghostsozials.env`, 0640). Never ask for passwords. Never publish the owner's e-mail address.
  - Sign-in **only with GhostID** (website OIDC). Roles, bans, panic/Not-Aus, 18+ gate and 2FA rules come from the website through the signed server-to-server API (`docs/PLAN.md` §8) – never decided locally, **fail closed** when the website is unreachable.
  - **No US cloud dependency – CLOUD Act / FISA (owner, 2026-12-06):** own server or EU providers; US services only optional and clearly labelled.
  - **Names:** system **GhostNode**; services **Ghost{Dienst}**: this one is **GhostSocials** (Mastodon replacement), GhostStrip = 18+ Darkroom, GhostID = account. UI texts German.
  - **Layout:** 4-column grid (`sz-s|m|l|xl`, masonry), windows/pop-ups between the sidebars; **design basics** (Apple HIG as principles: text ≥ 12px, contrast ≥ 4.5:1, hit targets ≥ 28/44px, visible focus, keyboard, reduced motion/transparency) – follow the skills `apple-design` and `brand-guidelines` (GhostNode look dark/cyan/gold default, theme "Warm" optional). No inline scripts (CSP).
- **Own code + open-source rule (owner, 2026-12-07 and 2026-12-20):** roughly half of GhostSocials is adapted/ported from **Mastodon** (AGPL-3.0, Ruby → PHP) and **Pixelfed** (AGPL-3.0, PHP/Laravel), half is own code. Allowed: code from OSI-approved open-source licences compatible with **AGPL-3.0-only** (MIT, BSD-2/3, ISC, Zlib, Unlicense/0BSD, Apache-2.0, MPL-2.0 file-level, LGPL, GPL-3.0(+), AGPL-3.0; **not** GPL-2.0-only, EPL, CDDL, EUPL, unclear). Conditions for **every** adapted part:
  1. file/block header: `Copyright` line of the original, `SPDX-License-Identifier`, `Ported-from: <project> <path> @ <version/commit>`, short note what changed;
  2. a row in `THIRD-PARTY.md` **and** a `code` entry for the website page "Quellen & Lizenzen" (`inc/data/third-party.json` in ghostnode-labs/ghostenode) – `tools/check-provenance.php` must stay green;
  3. understood and tested like own code; never pass off as own, never remove notices, never rename to hide the origin;
  4. never copy assets, names, logos, mascots, emoji sets or trademarks of Mastodon/Pixelfed; never code of unclear licence or from closed-source tools.
  Reference clones: `ghostnode-labs/mastodon` (branch `ghostnode`, upstream v5.0.4) and `ghostnode-labs/pixelfed`; port from the **upstream tag/commit**, not from GhostNode patches (those are own code anyway).
- **18+ (details only in the non-public 18+ document):** nothing 18+ in public text, HTML, search, feeds, OG data, public APIs, federation or `site-dict.js`. 18+ content only behind the website gate (`v18_allowed`, lever `adult_stage`, panic) – one check point (`gate_check()`), checked fresh per request. Authors must mark 18+ content ("🔞 18+-Inhalt"); marked posts are never federated in the general area. Remote servers on the 18+ server list are suspended for the general area. Never weaken age verification, owner lock or the panic switch. Texts for 18+ areas are written by the owner with Grok – only editable text fields with fixed keys, never prose from us.
- **Security work** (HTTP signatures, keys, SSRF guard, media proxy, auth, permissions, 18+ gates, bans, backups, importer): built by Sonnet, **always reviewed by Opus (effort high) before merge**. Fail closed on every exception in a check point.
- **Tests (owner):** mocks only, never against real accounts or real servers. Fake transport via `$GLOBALS['__net_http']` / `__net_resolve`, own fixtures in `tests/fixtures/`. The lead runs the full suite on SQLite **and** MariaDB, `bash tools/tests/server_root_test.sh < /dev/null` for the root-script role, and compatibility checks only against our own instances. Helper results never replace the lead's own run.
- **Helper agents & model routing (owner):** the lead plans, writes self-contained briefs, reviews, merges, runs tests and is the only one who pushes. **Sonnet** builds (effort medium), **Opus** reviews security/18+ (effort high; max only when the owner says so), **Haiku** does documentation, research, translation (effort low); Fable never. At most **6 Sonnet, 4 Haiku, 2 Opus** at the same time (owner, 2026-12-20; check the website CLAUDE.md for the night-time limit). Before every routing decision load the skill `anthropic-skills:model-routing`. Helpers work only in their own worktree under `.claude/worktrees/` (excluded via `.git/info/exclude`), never push, never bump versions, report "unsicher" instead of guessing. Short description of every helper: **"Helfer: Aufgabe"** in German.
- **Commands from the owner** (literal, case-insensitive): "bereithalten" (no new helpers, back up results), "Speichern" (commit every worktree incl. WIP, push as `work/*`/`backup/*`, handover note, stop helpers), "Stopp"/"Pause", "Weiter", "Status".
- Commit messages neutral. No PRs unless asked. Never force-push `main`.

## What the parts do (target layout, see PLAN.md §4)
- `public/index.php` – front controller; `src/Http` router + controllers (HTML, ActivityPub, WebFinger, NodeInfo, siteapi).
- `src/Db` – DB layer (SQLite + MariaDB), migrations, `src/Federation` – actors, signatures (cavage + RFC 9421), delivery, inbox, fetch, SSRF guard, host policy.
- `src/Content` – sanitiser, linkify, hashtags, mentions, media pipeline (re-encode, EXIF strip, blurhash).
- `src/Site` – GhostID/OIDC client and the signed website API client/server (`gate_check`, `perm_check`, audit).
- `src/Timeline`, `src/Notify`, `src/Moderation`, `src/Import` (Mastodon importer), `bin/worker.php` (queue worker), `bin/ghostsozials` (CLI).
- `server/` – root-script module `NN-ghostsozials.sh` (role `ghostnode ghostsozials install|update|backup|status|remove|import-mastodon|rollback`) – copied into ghostnode-labs/ghostenode at integration.
- `tests/` – mocked tests, fixtures; `tools/` – provenance check, i18n build, load test.

## Backup policy
- **Git is the backup for code.** Commit locally after every finished step; push (by the lead) as `work/<stage>`; `main` only with finished, tested stages. Risky operations (rebase, reset, mass replace, migrations) → `git branch backup/<date>-<topic>` first. Never force-push `main`.
- **Server data** (database, `storage/` media, `data/keys`, `/etc/ghostnode/ghostsozials.env`) goes into the daily `ghostnode-backup` via the hook `/etc/ghostnode/backup.d/` (14 days); run `ghostnode backup` before every update and before the Mastodon cutover. Never in Git: databases, media, keys, secrets, real user data.
- Migrations additive/backward-compatible on SQLite and MariaDB; the Mastodon data stays untouched (read-only) for at least 30 days after the cutover.

## Release / CI
- No release workflow yet. Planned (stage E9): CI runs the PHP suite on SQLite + MariaDB and `tools/check-provenance.php`; the server installs from a pinned tag/commit via the root script, not from CI artifacts. Version in `VERSION`.
