# Third-party code and sources

Every adapted or ported part of foreign open-source code is listed here and in the generated `docs/third-party.json`, which the website shows
on its separate page "GhostSocials" under "Quellen & Lizenzen" (the website's own `inc/data/third-party.json` keeps one summary entry).
Ported files/blocks carry, right next to the code: copyright line, SPDX id, origin (project, file, version/commit) and a dated note what was changed.
Unchanged files of the fork base are covered by `REUSE.toml` and `docs/upstream-manifest.txt`; changed upstream files by `GHOSTNODE` blocks and
`docs/upstream-patches.md`. `tools/check-provenance.php` (first build stage) and `reuse lint` fail the build on a `Ported-from:` header without a row below,
a row without a file, a missing SPDX/copyright line, an unmarked change to an upstream file, or a dependency with a licence not compatible with AGPL-3.0-only.
The stack (fork of Pixelfed in Laravel or of Mastodon in Rails) is decided by the owner – `docs/PLAN.md` §2b.

## Upstream projects (licences verified 2026-12-20 from the reference clones)

| Project | Version / commit checked | Licence | How we use it |
|---|---|---|---|
| Mastodon (github.com/mastodon/mastodon) | upstream tag v5.0.4 = ba8e15a133 (reference clone ghostnode-labs/mastodon; its head 3a7570e946 adds 18 GhostNode commits and is not the source) | AGPL-3.0-or-later (`LICENSE` AGPL-3.0; README "or any later version"; `package.json`) – Copyright (c) 2016-2026 Eugen Rochko & other Mastodon contributors | fork base (option R) or logic ported to PHP (option L); no assets, name, logo, icons or mascot in the UI |
| Pixelfed (github.com/pixelfed/pixelfed) | tag v0.15.2 = b19607f1315b (same as GhostPictures in production); reference clone ghostnode-labs/pixelfed is at dev 665d9f9cc4 (2026-11-30, reports 0.15.2, shallow) | AGPL-3.0-only (`LICENSE`; `composer.json`) – Copyright: Pixelfed project and contributors | fork base (option L) or logic ported to Ruby (option R); no assets, name or logo in the UI |

## Adapted code (one row per file or block)

| Our file | Origin (project, file) | Version/commit | Licence | Changes |
|---|---|---|---|---|
| fork `app/lib/ghostnode/purge_guard.rb` | Mastodon, `app/workers/scheduler/suspended_user_cleanup_scheduler.rb` | v5.0.4 (ba8e15a133) | AGPL-3.0-or-later, Copyright (c) 2016-2026 Eugen Rochko & other Mastodon contributors | loop of `process_deletion_requests!` reused, with website bans (Ghostnode::SiteSuspension) excluded in the query (2026-12-20) |

## Libraries (pinned, licence checked)

Generated from the lock file of the chosen fork base (`composer.lock` or `Gemfile.lock` + `yarn.lock`) in the first build stage.
Checked 2026-12-20 for the Pixelfed dev lock file: Laravel framework v13.43.0 (MIT) and 148 further packages – 133 MIT, 7 BSD-3-Clause, 2 BSD-2-Clause,
3 Apache-2.0, 1 LGPL-2.1-or-later, 1 LGPL-3.0-or-later, 2 dual BSD-3-Clause/GPL – all compatible with AGPL-3.0-only.

| Library | Version | Licence | Purpose |
|---|---|---|---|
| _(listed after the stack decision)_ | | | |

## Studied only (nothing copied)

W3C ActivityPub, ActivityStreams 2.0, RFC 7033 WebFinger, NodeInfo 2.1, draft-cavage-http-signatures-12, RFC 9421, RFC 3230,
FEP-1b12, FEP-8fcf, docs.joinmastodon.org (spec pages).
