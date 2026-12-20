# Third-party code and sources

Every adapted or ported part of foreign open-source code is listed here **and** (kind `code`) on the website page
"Quellen & Lizenzen" (`inc/data/third-party.json` in ghostnode-labs/ghostenode). Each adapted file or block also carries, right
next to the code: copyright line, SPDX id, origin (project, file, version/commit) and a note what was changed.
`tools/check-provenance.php` (stage E0) fails the build if a file contains a `Ported-from:` header that is not listed below,
or if an entry below points to a file that no longer exists.

## Upstream projects (licences verified 2026-12-20 from the reference clones)

| Project | Version / commit checked | Licence | How we use it |
|---|---|---|---|
| Mastodon (github.com/mastodon/mastodon) | v5.0.4 (fork ghostnode-labs/mastodon, base 3a7570e946) | AGPL-3.0 (`LICENSE`; `package.json`: AGPL-3.0-or-later) | logic ported from Ruby to PHP (see table below); no assets, name, logo or mascot |
| Pixelfed (github.com/pixelfed/pixelfed) | dev after v0.15.0 (fork ghostnode-labs/pixelfed, commit 665d9f9cc4) | AGPL-3.0 (`LICENSE`; `composer.json`: AGPL-3.0-only) | PHP code adapted (Laravel parts rewritten); no assets, name or logo |

## Adapted code (one row per file or block)

| Our file | Origin (project, file) | Version/commit | Licence | Changes |
|---|---|---|---|---|
| _(none yet)_ | | | | |

## Libraries (pinned, licence checked)

| Library | Version | Licence | Purpose |
|---|---|---|---|
| _(none yet)_ | | | |

## Studied only (nothing copied)

W3C ActivityPub, ActivityStreams 2.0, RFC 7033 WebFinger, NodeInfo 2.1, draft-cavage-http-signatures-12, RFC 9421, RFC 3230,
FEP-1b12, FEP-8fcf, docs.joinmastodon.org (spec pages).
