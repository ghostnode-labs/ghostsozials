# GhostSocials (neu) – Plan

Stand: 20.12.2026 · Status: **nur Plan, nichts gebaut** · Auftrag der Besitzerin vom 20.12.2026 · Repo `ghostnode-labs/ghostsozials`.
**Wichtig:** Abschnitte 2–17 beschreiben Option **L** (Laravel/Pixelfed-Fork, Entscheidung Frage 5). Die Besitzerin prüft noch Option **R** (Mastodon-Fork in Ruby, Abschnitt 2b,
Empfehlung von Opus) – **Frage 0**; bis dahin läuft nur B0.
Markierung **„unsicher“** = nicht geprüft oder Schätzung mit großer Spanne – vor dem Bau nachsehen.
Grundlage Protokoll: `docs/ghostcommunity-activitypub-plan.md` der Webseite (Zweig `origin/backup/gc-activitypub`, Abschnitte 1–18.2);
dieser Plan übernimmt dessen Protokollteil und ersetzt dessen Weg A („GhostCommunity wird selbst AP-Server“) durch „GhostSocials ist der
eine AP-Server“. Der 18+-Teil steht nur im nicht öffentlichen Dokument; hier nur die Einhängepunkte (Abschnitt 9).

---

## 0. Entscheidungen der Besitzerin (20.12.2026)

- **Frage 0: Option R** – GhostSocials wird unser Mastodon-Fork (`ghostnode-labs/mastodon`, Zweig `ghostnode`, Ruby on Rails + React) mit Pixelfed-Funktionen, GhostNode-Layout (volle Breite, Aufbau wie Mastodon) und Webseiten-Anbindung. Kein Mastodon-Umzug. Abschnitte 2–17 (Option L) gelten nur noch als Referenz; maßgeblich sind §2b (Etappen R0–R9), §5a, §6a, §8, §9, §11a, §12.
- **Code-Ort (Lead):** Code im Fork `ghostnode-labs/mastodon` (volle Upstream-Historie, Merges möglich); dieses Repo ist die Projekt-Heimat (Plan, Regeln, Doku, Werkzeuge). Ein Umzug des Codes hierher ist später möglich (Repo umbenennen), aber nicht nötig.
- **Frage 8 (Lead, Empfehlung):** bei Namensgleichheit behält das Mastodon-Konto den Namen; das andere bekommt einen Umbenennungs-Vorschlag und eine Nachricht.
- **Frage 9 (Lead, Empfehlung):** Direktnachrichten aus GhostPictures ziehen mit um (nur für die Beteiligten sichtbar).
- **Frage 10:** offen (verschlüsselte Backups mit Schlüssel außerhalb des Servers) – Besitzerin entscheidet.
- **Frage 7** entfällt (nur Option L).

## 1. Ziel

Ein eigenes föderiertes soziales Netzwerk **GhostSocials** (ActivityPub) mit zwei Hälften:
- **Mikroblog** (Mastodon-Idee): Beiträge, Antworten, Boosts, Favoriten, Lesezeichen, Inhaltswarnung, Sichtbarkeiten, Hashtags, Listen von
  Timelines (Start/Lokal/Föderiert), Benachrichtigungen, Moderation.
- **Fotos** (Pixelfed-Idee): Beitrag mit bis zu **10 Bildern**, Alt-Text je Bild, Profil-Raster, Alben/Sammlungen, Entdecken-Raster.

Zusammen mit den Entscheidungen der Besitzerin (20.12.): offene Föderation mit Sperrliste, Anmeldung nur mit GhostID, Rechte/Sperren/
Panik/18+-Tor von der Webseite, etwa **halb übernommener, halb eigener Code** (Mastodon: Ruby → PHP portiert; Pixelfed: PHP angepasst), jede übernommene Stelle gekennzeichnet (Abschnitt 12).

**Fusion (Entscheidung der Besitzerin 20.12.2026):** am Ende sind **drei Dienste eine App** (`ghostsozials`):
1. **GhostSocials** (Mastodon auf `social.<domain>`) → **Ersatz an Ort und Stelle** (gleiche Domain, URLs, Schlüssel; Abschnitt 11) – Frage 1 = ja.
2. **GhostPictures** (Pixelfed auf seiner Subdomain) → Konten, Follower, Beiträge/Bilder, Sammlungen werden übernommen; die Pixelfed-Domain läuft im **Alt-Domain-Modus** weiter
   und zieht die Konten per `Move` in das GhostSocials-Konto derselben GhostID (Abschnitt 11a).
3. **GhostCommunity-Mikroblog** der Webseite (`comm_posts`) geht in GhostSocials auf – Frage 3 = ja; die Webseiten-Föderation 9.2 wird mit `Move` abgelöst – Frage 4 = ja (Abschnitt 10).
Clubs/Events bleiben in der Webseite und werden über GhostSocials veröffentlicht. **GhostStrip ist nicht Teil der Fusion** (eigener Dienst, nur der neutrale interne Einhängepunkt, Abschnitt 9).
Ziel: **eine föderierende Identität je Person** (`@name@social.<domain>`), alte Adressen bleiben erreichbar.
Namensbedeutung: Ghost = Datenschutz/Unabhängigkeit von Big Tech, Node = dezentrales Netz, Labs = Open Source – daher: selbst betrieben, kein
Tracking, kein US-Cloud-Dienst.

**Nicht-Ziele (V1):** Relays, Video/Audio-Hosting (Frage 6), Umfragen
erstellen, Zitate, Livestreaming, Stories, Direktnachrichten als eigenes Chatsystem (`direct` = Erwähnung wie bei Mastodon; GhostChat bleibt Chat).

---

## 2. Architekturentscheidungen (mit Begründung)

**Entscheidung der Besitzerin 20.12.2026 (Frage 5): Laravel** („Laravel x Mastodon“) – die Abhängigkeit vom Framework ist akzeptiert.
Damit wird Pixelfeds Laravel-Code (Modelle, Controller, Föderation, Medien, Sammlungen, Mastodon-Client-API) direkt nutzbar; Mastodons Ruby-Logik wird in die Laravel-Struktur portiert.

**Bewertung Fork vs. neue Laravel-App (Opus, 20.12.2026):**
| | **F: Pixelfed-Fork als Basis** (Empfehlung) | N: neue Laravel-App, Pixelfed-Teile übernehmen |
|---|---|---|
| Start | sofort lauffähig: Föderation (AP, WebFinger, NodeInfo, Signaturen), Medien-Pipeline, Sammlungen, Entdecken, Moderation/Admin, **Mastodon-Client-API v1/v2 (≈ 80 Routen) + OAuth (Passport)**, GhostID-OIDC-Anmeldung (`user_oidc_mappings`), ~380 Testdateien | leeres Gerüst; jede übernommene Pixelfed-Datei zieht Modelle/Services/Redis-Aufrufe nach sich |
| GhostPictures-Umzug | **gleiches Schema** → Übernahme fast 1 : 1 (Abschnitt 11a) | eigener Importer |
| Apps (Tusky/Ivory) | großteils schon da → Lücken vor dem Cutover schließen | alles neu |
| Merge-Last | Upstream-Updates (Sicherheit!) mergen, ≈ 1–2 PT je Pixelfed-Release; begrenzt durch Patch-Disziplin (unten) | keine Merges, aber Sicherheitskorrekturen von Pixelfed von Hand nachziehen |
| Ballast | Vue-Oberfläche, Horizon/Valkey, US-Integrationen (Expo, Pusher, Resend, Mailgun, S3) – abschalten/entfernen | nur was gebraucht wird |
| Aufwand (B0–E12) | **≈ 78–103 PT** | ≈ 110–140 PT |
Empfehlung **F**, weil Tempo, „halb Pixelfed / halb eigen“ und der GhostPictures-Umzug damit am billigsten werden; die Merge-Last ist bezahlbar, wenn eigene Änderungen gekapselt bleiben:
**Patch-Disziplin:** Upstream als Git-Remote `upstream`, Basis = gepinnter Upstream-Commit; eigener Code in `app/Ghost/**`, `routes/ghost.php`, `config/ghost.php`, `database/migrations/ghost_*`,
`resources/ghost/**`; Eingriffe in Pixelfed-Dateien nur klein und markiert (`// GHOSTNODE: <Grund>` … `// /GHOSTNODE`), jede Änderung an einer Upstream-Datei steht in `docs/upstream-patches.md`;
Upstream-Merge nur je Pixelfed-Release als eigener Zweig `work/upstream-<tag>` mit Opus-Prüfung (Föderation/Sicherheit).

| Frage | Entscheidung | Begründung | Alternative (verworfen) |
|---|---|---|---|
| Basis | **Fork von Pixelfed** im Repo `ghostsozials`, Upstream-Historie per `git merge --allow-unrelated-histories` (E0), Basis-Commit: **Tag v0.15.2 = `b19607f1315b`** (dieselbe Version wie GhostPictures in Betrieb) – **unsicher**: Laravel-Version im Tag prüfen; der Klon-Stand `665d9f9cc4` (dev, 30.11.2026) nutzt Laravel 13.43.0 | siehe Bewertung | neue Laravel-App (N) |
| Sprache/Framework | **PHP 8.4 + Laravel** (Version exakt aus der `composer.lock` des Basis-Commits, im dev-Stand `laravel/framework v13.43.0`, **MIT** – mit AGPL-3.0-only vereinbar); alle Pakete per `composer.lock` gepinnt | Pixelfed läuft so schon auf dem Server (PHP-8.4-FPM) | eigener Kern ohne Framework (bis 20.12. geplant, durch Frage 5 ersetzt) |
| Lizenzen der Abhängigkeiten | geprüft in `composer.lock` (dev-Stand): 133 MIT, 7 BSD-3, 2 BSD-2, 3 Apache-2.0, 1 LGPL-2.1+, 1 LGPL-3.0+, 2 Mehrfachlizenz (BSD-3/GPL) → **alle mit AGPL-3.0-only vereinbar**; Liste in `THIRD-PARTY.md` (Werkzeug erzeugt sie aus `composer.lock`) | Regel der Webseite | – |
| Datenbank | **MariaDB in Produktion**; Tests auf **SQLite im Speicher** (wie Pixelfeds `phpunit.xml`) **und** MariaDB (Lead/CI) | Pixelfed-Migrationen sind MySQL/PostgreSQL-orientiert → SQLite nur für Tests, kein SQLite-Betrieb | SQLite-Kleinstbetrieb (entfällt) |
| Warteschlange/Cache | **Laravel-Queue + Horizon auf Valkey** (eigene Instanz, nur Unix-Socket, BSD-3, wie bei GhostPictures schon in Betrieb) | Pixelfed ruft Redis an ~240 Stellen direkt auf (`Redis::` in 30 Dateien) – DB-Treiber nur mit großem Umbau; Valkey ist selbst betrieben, kein US-Dienst | Laravel-DB-Queue (würde den Fork stark verändern) |
| Medien | lokal (`storage/`), Neukodierung mit Intervention Image (vips), EXIF weg; später optional Storage Box (Hetzner) | Datensparsamkeit | S3 (US-Cloud-Gefahr; Pixelfeds S3-Treiber bleibt aus) |
| Oberfläche | Aufbau wie Mastodon, eigenes GhostNode-Design, volle Breite (Abschnitt 6a); Pixelfeds Vue-Bausteine werden umgebaut | Entscheidung der Besitzerin 20.12. | Pixelfed-Oberfläche unverändert |
| Anmeldung | nur GhostID über OIDC der Webseite (Pixelfeds OIDC-Anmeldung, Dienst-App `ghostsozials`, Recht `social.access`); eigene Registrierung, Passwort-Login und lokale 2FA **aus** | Regel der Besitzerin | – |
| US-Integrationen | Expo-Push, Pusher, Resend, Mailgun, S3 per Konfiguration **aus** und aus dem Standard entfernt; Web-Push nur Opt-in (5a.9) | CLOUD-Act-Regel | – |
| Domain | Betrieb auf `social.<domain>` mit **derselben URL-Struktur wie Mastodon v5** – **beide** Schemata je Konto (`id_scheme`): alt `/users/<name>[/statuses/<id>]`, neu (Standard seit Mastodon 4.5) `/ap/users/<konto-id>[/statuses/<id>]`; dazu `/inbox`, `/actor`, `/@name`, `/@name/<id>`, `/contexts/<a>-<b>`; Pixelfed-Pfade (`/p/…`, `/c/…`, `/f/inbox`, `/i/actor`) bleiben | Umzug ohne Identitätswechsel (Abschnitt 11) | neue Struktur + Move für alle |


### 2b. Vergleich: Option R (Ruby – unseren Mastodon-Fork ausbauen) vs. Option L (Laravel – Pixelfed-Fork + Mastodon-Port)

Frage der Besitzerin 20.12.2026: „Was wäre, wenn wir Ruby mit nutzen?“ – **Option R** = GhostSocials wird **unser bestehender Mastodon-Fork** `ghostnode-labs/mastodon`
(Rails + React, PostgreSQL + Valkey + Sidekiq, läuft schon auf `social.<domain>`; enthält bereits GhostID-Anmeldung mit Namen aus GhostNode, GhostNode-Theme, einstellbare Beitragslänge,
Rollen-Abzeichen, Nachladen fremder Beiträge, Merges v5.0.1/v5.0.4) und bekommt die Pixelfed-Funktionen, das GhostNode-Layout, Tore/Webseiten-API, die GhostPictures-Übernahme und den
`Move` der Webseiten-Föderation. **Option L** = Abschnitte 2–17 dieses Plans (Laravel, Pixelfed-Fork, Mastodon-Logik portiert, Mastodon an Ort und Stelle ersetzt).

| Kriterium | **R: Mastodon-Fork (Ruby)** | L: Pixelfed-Fork (Laravel) |
|---|---|---|
| Aufwand bis zur fertigen Fusion | **≈ 52–74 PT** (Tabelle unten) | ≈ 78–103 PT (Abschnitt 17) |
| Größtes Risiko | Layout-Umbau im React-Frontend (Merge-Last), Fotofunktionen neu | **Identitätsübernahme** von Mastodon (Schlüssel aus `keypairs` mit Rails-Verschlüsselung, zwei URL-Schemata, Aktivitäts-IDs, Medienpfade) + Kopplung an `APP_URL` |
| Umzug Mastodon | **entfällt ganz** – Konten, Schlüssel, IDs, Follows bleiben, wo sie sind | Cutover 1 mit Importer, Staging, Generalprobe, Rückfall-Fenster |
| Umzug GhostPictures | Pixelfed kann selbst `Move` (`ProfileMigration`, `MovePipeline` im Klon): Alias im GhostSocials-Konto setzen → Pixelfed-Konto zieht Follower um; alte Beiträge per Importer als **nicht zugestellte** lokale Beiträge (Archiv im Profil); GhostPictures bleibt 12 Monate nur lesend als Alt-Domain (kein Eigenbau) | Übernahme gleiches Schema + eigener Alt-Domain-Modus |
| Apps (Tusky/Ivory) | **funktionieren sofort** (Referenz-API) | Pixelfeds Teilmenge, Lücken in E11 |
| Reife der Föderation | **Referenzumsetzung** im Fediverse, aktive Sicherheitsfreigaben | Pixelfed weniger reif (Sichtbarkeitsfehler 2025), Pflicht-Härtung E2a |
| Upstream-Merges | schon geübt (2 Merges in diesem Monat); Backend-Patches klein; **Layout-Umbau im Frontend erhöht die Last** → als eigener Baum `app/javascript/ghostnode/**` mit wenigen Einhängestellen | Pixelfed-Merges je Release, ähnliche Disziplin |
| Server-RAM | Mastodon läuft schon (Puma, Sidekiq, Streaming, PostgreSQL, Valkey ≈ 2–3 GB); GhostPictures fällt nach 12 Monaten weg | zusätzlich PHP-Stack + Valkey; nach beiden Cutovern fallen Mastodon **und** Pixelfed weg → langfristig ≈ 1,5–2,5 GB weniger (**unsicher**) |
| Lizenz | AGPL-3.0-or-later (Mastodon) → Fork bleibt so oder wird als AGPL-3.0-only ausgegeben; Pixelfed-Ideen nach Ruby portiert mit Kopfzeilen | AGPL-3.0-only |
| Testbarkeit mit Mocks | RSpec + WebMock (Mastodon-Suite, sehr umfangreich) | Pest/PHPUnit + `Http::fake` |
| GhostNode-Regeln | „SQLite + MySQL testen“ gilt nur für die Webseite, nicht für einen eigenen Dienst; PostgreSQL ist selbst betrieben (keine US-Cloud); Helfer arbeiten in Ruby/TypeScript | gleiche Sprache wie die Webseite (PHP) |
| Tore/18+/Webseiten-API | in Ruby neu (Concern + Before-Action + Sidekiq-Job für Audit) – Aufwand wie in L; GhostID-Anbindung existiert schon | in PHP, Muster der Webseite direkt übertragbar |
| Clubs als Gruppen | Mastodon kennt keine lokalen Group-Actors → Club als Dienstkonto (`Service`-Actor, teilt Club-Beiträge) oder Group-Actor neu bauen (**unsicher**, 6–8 PT) | Pixelfed hat Gruppen (Beta), FEP-1b12 einfacher |
| Bilder je Beitrag | Konstante `Status::MEDIA_ATTACHMENTS_LIMIT = 4` auf 10 (kleiner Patch, wie die Zeichengrenze); fremde Mastodon-Server zeigen weiterhin höchstens 4 – **gilt für beide Optionen** | 10 vorhanden |
| Oberfläche | Mastodon-Aufbau ist schon da (Abschnitt 6a = genau dieses Layout); nur volle Breite/Raster + Design ändern | Aufbau wie Mastodon neu bauen |

**Empfehlung (Opus): Option R.** Sie streicht den gefährlichsten Teil des ganzen Vorhabens (Identitätsübernahme von Mastodon) ersatzlos, Apps und Föderation laufen ab dem ersten Tag,
der Fork mit GhostID-Anmeldung existiert und wird schon gepflegt, und der Aufwand ist etwa ein Drittel kleiner. Der Preis: GhostSocials wird ein Ruby/React-Dienst neben der PHP-Webseite,
der Layout-Umbau im React-Frontend muss gekapselt bleiben, und „halb Pixelfed“ heißt dann: Pixelfed-**Ideen und -Logik** nach Ruby portiert (Fotofunktionen) statt Pixelfed-Code direkt.
L bleibt die bessere Wahl nur, wenn die Besitzerin **PHP/Laravel als Pflicht** für alle Dienste will oder den Mastodon-Stack (PostgreSQL/Sidekiq/Node-Streaming) dauerhaft loswerden möchte.
→ **Frage 0** (Abschnitt 19). Bis zur Antwort startet **keine** Bau-Etappe (B0 ist für beide Optionen gleich und darf laufen).

**Etappen Option R** (gleiche Regeln wie Abschnitt 17: ein Sonnet je Etappe, Opus prüft Sicherheit/18+, Haiku Texte):
| Etappe | Inhalt | Abhängig von | Aufwand | Abnahme | Routing |
|---|---|---|---|---|---|
| **B0** Bestandsaufnahme | wie Abschnitt 17 (nur Zählungen) | – | 0,5 | `docs/bestand.md` | Lead |
| **R0 Fork-Basis** | Repo `ghostsozials` = Mastodon-Fork (Zweig `ghostnode` übernehmen oder Repo umziehen – Lead entscheidet), REUSE/Provenance wie Abschnitt 12, `docs/upstream-patches.md`, CI (RSpec mit WebMock), US-Integrationen aus (z. B. Übersetzungs-/Push-Anbieter nur Opt-in) | – | 3–4 | RSpec grün; Provenance grün | Sonnet; Opus Lizenz/US |
| **R1a** Webseite: sozapi | wie E1a | Vertrag §8 | 3–4 | Testvektoren grün | Sonnet; **Opus Pflicht** |
| **R1b** Tore + Webseiten-API in Rails | Concern `GhostGate` (gate/perm/state, fail-closed, 5-min-Schreibgrenze), `/siteapi`-Empfänger, Audit-Sidekiq-Job, `user.changed` beendet Sitzungen; bestehende GhostID-Anmeldung prüfen (PKCE/state/nonce) | R0, R1a | 4–5 | wie E1b | Sonnet; **Opus Pflicht** |
| **R2** Härtung + Schlüssel | Durchsicht der GhostNode-Patches, Netzwächter-Regeln (Mastodon hat schon SSRF-Schutz – prüfen), Medien-Proxy-/Upload-Grenzen, 10 Bilder je Beitrag | R0 | 3–4 | Lecktests, SSRF-Tests | Sonnet; **Opus Pflicht** |
| **R3** Layout volle Breite | Abschnitt 6a im React-Frontend: volle Breite, 4-Spalten-Raster für Timelines/Profil/Medien, Pop-ups zwischen den Leisten, gekapselt in `app/javascript/ghostnode/**` | R0 | 7–9 | Bildschirmfotos 1400/390, Raster ohne Lücken, a11y | Sonnet; Haiku i18n |
| **R4** Fotofunktionen | Profil-Raster, Alben (neues Modell + AP-Collection), Entdecken-Raster, Alt-Text-Erinnerung (Logik nach Pixelfed-Vorbild, Kopfzeilen) | R3 (UI), R2 | 7–9 | 10 Bilder, Alben bei Gegenstelle sichtbar, EXIF weg | Sonnet; Opus prüft Upload |
| **R5a** Moderation | Admin an Webseiten-Rechte/Audit, Recht `federation.moderate`, Server-Stufen | R1b | 3–4 | wie E6a | Sonnet; **Opus Pflicht** |
| **R5b** 18+-Einhängepunkte | Abschnitt 9 in Rails | R1b, R5a | 3–4 | Lecktests Tor | Sonnet; **Opus Pflicht** (high) |
| **R6a** GhostPictures-Fusion | Alias + Pixelfed-`Move` (gestaffelt), Importer Pixelfed (MariaDB) → Mastodon (PostgreSQL) als Archiv-Beiträge ohne Zustellung, Sammlungen → Alben, GhostPictures danach nur lesend | R4 | 5–7 | Trockenlauf; Follower ziehen bei Testinstanz um | Sonnet; **Opus Pflicht** (high) |
| **R6b** Webseiten-Föderation + Community | `Move` der Webseiten-Actors (wie E10b), `community.php`-Anbindung | R1b | 3–4 | wie E10b | Sonnet; Opus prüft |
| **R7** Clubs/Events | Dienstkonto je Club oder Group-Actor (Entscheidung im Bau-Auftrag), Events | R1b | 5–8 (**unsicher**) | wie E10a | Sonnet; Opus prüft |
| **R8** Betrieb | bestehende Rolle `37-mastodon.sh` erweitern (Backup-Hook, `check`, Theme/Assets bauen) | R0 | 2–3 | Mock-Test grün | Sonnet; **Opus Pflicht** |
| **R9** Abschluss | Texte, i18n, a11y-Durchgang, Quellenseite, Lasttest | alle | 4–5 | wie E12 | Haiku/Sonnet/Opus |
Summe ≈ **52–74 PT** (mit B0; **unsicher** ±40 %), kritischer Pfad B0 → R0 → R3 → R4 → R6a → R9; kein Mastodon-Cutover, nur der gestaffelte GhostPictures-`Move`.

---

## 3. Module (Verzeichnisse siehe `CLAUDE.md`)

Herkunft je Modul: **P** = Pixelfed (im Fork vorhanden, ggf. gehärtet), **M** = aus Mastodon portiert, **E** = eigen.
1. **Kern** (P): Laravel, Pixelfed-Modelle, Migrationen; eigene Migrationen nur additiv als `ghost_*`.
2. **Site** (E): GhostID-only-Anmeldung, signierte Webseiten-API (Client + Empfänger), Middleware `gate_check`/`perm_check`, Audit-Weitergabe (Job).
3. **Konten/Actor** (P + E): Actor-Dokument, WebFinger, NodeInfo, Instanz-Actor; **E**: mehrere Schlüssel je Konto (`ghost_profile_keys`, Fragment-keyId), Mastodon-URL-Schemata, Alt-Domain-Modus.
4. **Signaturen** (P gehärtet + M): cavage rein/raus, RFC 9421 rein, Digest, Zeitfenster, keyId↔Actor (Abschnitt 5a).
5. **Netzwächter** (E): SSRF-Schutz als Guzzle-/HTTP-Client-Middleware für **jede** ausgehende Anfrage – Vorbild eigene Webseite `netguard.php`.
6. **Inhalte** (P + M): Bereinigung (Purify), Linkify/Erwähnungen/Hashtags (M `text_formatter`), Inhaltswarnung, Emoji fremder Server (nur über Proxy).
7. **Medien** (P gehärtet): Upload ≤ 10 Bilder, Alt-Text, Fokus, Blurhash, EXIF weg; Medien-Proxy (E, 5a.5).
8. **Beiträge/Sichtbarkeit** (P + M): Text- **und** Bildbeiträge, 4 Sichtbarkeiten, Antworten, Boosts, Favoriten, Lesezeichen, Bearbeitung, Löschen mit Tombstone.
9. **Timelines** (P + M): Start, Lokal, Föderiert, Hashtag, Profil, Entdecken, Thread, Listen.
10. **Föderation** (P + M): Zustellung, Inbox, Abruf, Folgen/Accept/Reject/Undo/Move/Flag/Block, `followers_synchronization`.
11. **Moderation** (P + E): Pixelfed-Admin (Domain-Sperren, Meldungen, Autospam) an Webseiten-Rechte/Audit gebunden, Stufe `adult`, Recht `federation.moderate`.
12. **Fotos** (P): Profil-Raster, Sammlungen/Alben, Entdecken, Alt-Text-Erinnerung.
13. **Benachrichtigungen** (P): Liste, Filter, Web-Push nur Opt-in (5a.9), E-Mail nie.
14. **Import/Export** (E + M): Mastodon-Importer, GhostPictures-Übernahme, Konto-Export, `Move`.
15. **Client-API** (P + E): Mastodon-Client-API (Pixelfed `ApiV1Controller` u. a.), Lücken für Tusky/Ivory schließen, OAuth (Passport) mit GhostID-Anmeldung.
16. **Betrieb** (E): Root-Script-Modul, Backup-Hook, Horizon/Valkey, Prüfung (`ghostnode check`).

---

---

## 4. Datenmodell (Pixelfed-Schema + additive `ghost_*`-Tabellen)

Grundlage ist das **Pixelfed-Schema** des Basis-Commits (`profiles`, `users`, `statuses`, `media`, `followers`, `follow_requests`, `likes`, `bookmarks`, `collections`,
`collection_items`, `notifications`, `user_filters`, `instances`, `reports`, `user_oidc_mappings`, …). Eigene Ergänzungen **nur additiv** als eigene Migrationen `ghost_*`
(Upstream-Migrationen bleiben unverändert, damit Merges sauber bleiben); nie Daten löschen.

**IDs:** Pixelfed vergibt Snowflake-IDs (`pixelfed/laravel-snowflake`, Epoche 10.02.2019, 22-Bit-Verschiebung → heute ≈ 1·10^18). Mastodon-IDs (48 Bit ms seit 1970 `<< 16`, heute ≈ 1,2·10^17)
liegen in einem **anderen Zahlenbereich** → importierte Mastodon-IDs bleiben unverändert (sie stecken in den URIs), neue IDs sortieren automatisch dahinter; eindeutige Indizes fangen Restfälle.
Die Snowflake-Worker-ID der neuen App unterscheidet sich von der GhostPictures-Instanz (keine Kollision bei der Übernahme). Instanz-Actor Mastodon = ID **−99** → eigene Zuordnung.
IDs in JSON/JS immer als **Text** (> 2^53).

Eigene Tabellen (Feldlisten im Bau-Auftrag der Etappe):
- `ghost_profile_keys` (wie Mastodon-`keypairs`): `profile_id`, `fragment` (`#main-key`, `#rsa-<hex>` – **keyId = Actor-URI + Fragment**), `type`, `public_key`, `private_key_enc`, `revoked`, `expires_at`.
  Pixelfeds `profiles.private_key` (Klartext) wird in diese Tabelle verschlüsselt überführt und danach leer gelassen (Migration mit Kopie im Backup davor).
- `ghost_identity`: `profile_id`, `id_scheme` (0 = `/users/<name>`, 1 = `/ap/users/<id>`, 2 = Pixelfed), `home_domain` (Haupt- oder Alt-Domain), `legacy_uri`, `moved_to`, `also_known_as`.
- `ghost_legacy_paths`: alte Pfade (`/system/media_attachments/…`, `/p/<name>/<id>` der Alt-Domain, `/c/<id>`) → Objekt.
- `ghost_activity_ids`: alte Aktivitäts-IDs von Follow/Block/Like (aus Mastodon `follows.uri` usw.) – ein späteres `Undo` muss sie nennen.
- `ghost_status_ext`: `adult_mark` (Einhängepunkt), Mastodon-Zusatzfelder ohne Pixelfed-Gegenstück (Kontext-URI, Zitat-Verweis zur Anzeige).
- `ghost_hosts`: Stufe (`none|silence|suspend|reject_media|adult`), ergänzt Pixelfeds `instances`.
- `ghost_site_nonce`, `ghost_audit_queue`, `ghost_sessions_gid` (GhostID-`sub` ↔ Sitzungen, für sofortiges Abmelden bei `user.changed`).
- `ghost_tombstones` (übernommene gelöschte URIs → 410).

---

## 5. Protokoll (aus dem Webseite-Plan übernommen)

Unverändert gelten (Webseite-Plan Abschnitte in Klammern): Grundregeln fail closed, eine Prüfstelle ausgehend/eingehend (2), Sichtbarkeit und Adressierung (4.2),
Note-Aufbau und Erweiterungen (4.3/4.4), Aktivitäten-Tabelle (4.5), Signaturen und Schlüssel (5), Zustellung und Eingang (6), Abruf/Proxy/Text-Bereinigung (7),
Timelines (8), Moderation (9), Datenschutz (10), Clubs als Gruppen (11), Performance (12). Änderungen gegenüber dem Webseite-Plan:

1. **Eine Instanz, ein Konto je Person**: keine zweite föderierende Identität (Abschnitt 10).
2. **Mastodon-Kompatibilität der URLs** (Abschnitt 11) – je Konto beide Schemata wie Mastodon v5.0.4 (`config/routes.rb`): `/users/<name>` **und** `/ap/users/<id>` mit
   `…/statuses/<id>[/activity|/replies|/likes|/shares]`, `…/inbox|outbox|followers|following|collections/<featured|tags>|followers_synchronization`; `/inbox`, `/actor` (Instanz-Actor, ID −99);
   `/@name`, `/@name/<id>` (HTML-Adresse `url` jedes Beitrags – bleibt echte Seite, nie Hinweisseite), `/contexts/<a>-<b>`; HTML/JSON per `Accept`-Aushandlung (`Vary: Accept`).
3. **Vier Sichtbarkeiten** inkl. „nicht gelistet“ (`to` = Follower, `cc` = Public) – Entscheidung 18.1/4.
4. **Fotos**: `Note` mit bis zu 10 `Image`-Anhängen (`name` = Alt-Text, `blurhash`, `focalPoint`, `width`/`height`), wie Pixelfed/Mastodon sie senden und lesen (Pixelfed-Beiträge kommen als `Note`; `Image`/`Page`-Varianten beim Lesen akzeptieren – **unsicher**, am Fixture je Software prüfen).
5. **Abgeleitete Objekte**: `Announce` bei Boost; `Update` bei Bearbeitung; `Delete` mit `Tombstone`; `Move`; `Flag` über den Instanz-Actor; `Add/Remove` für `featured`.
6. **Gruppen und Events** (FEP-1b12, `Event`) liefert GhostSocials für die Clubs der Webseite (Abschnitt 10, Etappe E10a).
7. **Aufbewahrung** 60 Tage fremde Beiträge ohne Interaktion; Medien-Proxy ≤ 5 GB, 14 Tage; Favoriten-Akteure werden gespeichert (Entscheidungen 18.1/3,5).
8. **Offene Föderation mit Sperrliste**; allgemeine Sperrliste nicht öffentlich; eigenes Recht `federation.moderate`.
9. **Test- und Staging-Betrieb**: bis zum Umzug föderiert die neue Instanz **nur mit einer Freigabeliste eigener Instanzen** (Alt-GhostSocials, Test-Instanz), weil jede föderierte Identität dauerhaft in fremden Servern steht.
   Fremdkonten der Test-Domain, die dabei in Alt-GhostSocials (Mastodon) landen, überspringt der Importer.

### 5a. Sicherheitsfestlegungen (Vorgaben für die Bau-Aufträge, Opus-Prüfung 20.12.2026)

1. **Eingehende Signaturen:** cavage-12 (`rsa-sha256`/`hs2019`) und RFC 9421 (bei `Signature-Input`); Pflicht-Teile `(request-target)`/`@method`+`@target-uri`, `host`, `date`,
   bei POST `digest` bzw. `content-digest` (gegen den rohen Körper geprüft); Zeitfenster wie Mastodon (`date` ≤ 1 h Abweichung, ≤ 12 h alt; `signed_request.rb` v5.0.4).
   Der Besitzer der `keyId` muss **derselbe Actor** sein wie `actor` der Aktivität; Objekte fremder Herkunft (`id`-Host ≠ Actor-Host) werden nie geglaubt, sondern beim Ursprung abgerufen.
   Schlüsselwechsel: bei Fehlschlag einmal Actor neu holen (Rate-Limit je Host), dann verwerfen.
2. **Inbox:** Körper ≤ 1 MB, JSON-Tiefe ≤ 32, nur `application/activity+json`/`ld+json`; Signatur mit **zwischengespeichertem** Schlüssel sofort prüfen; fehlt der Schlüssel,
   wird als „ungeprüft“ eingereiht und erst im Worker nach Schlüsselabruf geprüft – **nie** ungeprüft verarbeitet. Rate-Limit je Host/IP, Host-Stufe vor jeder Arbeit.
3. **Ausgehend/Abruf:** jede Anfrage über den Netzwächter (https, 443, öffentliche IP inkl. IPv6/IPv4-mapped, kein 0.0.0.0/CGNAT/Link-Local, DNS-Antwort festgenagelt per `CURLOPT_RESOLVE`,
   jede Weiterleitung neu geprüft); ausgehende GETs mit dem Instanz-Actor signiert (Gegenstellen mit „authorized fetch“).
4. **Eigene Objekte abrufen:** „Nur Folgende“/„Direkt“-Beiträge per GET nur mit gültiger Signatur eines berechtigten Actors (Folgender bzw. Adressat), sonst 404 – Lecktest in E4.
5. **Medien-Proxy:** nur Adressen, die in gespeicherten Objekten vorkommen (Zuordnung per ID, **keine** frei übergebene URL), Proxy-Links mit HMAC; nur JPEG/PNG/WebP/GIF nach Magic-Bytes,
   **kein SVG**, neu kodiert; Auslieferung mit `X-Content-Type-Options: nosniff`, `Content-Security-Policy: default-src 'none'; sandbox`, `Content-Disposition: inline`.
6. **Uploads:** Größe vor dem Dekodieren prüfen (`getimagesize`, ≤ 40 Megapixel gegen Pixelbomben); Pixelfeds Intervention-Image/vips-Pipeline nur mit Formatliste JPEG/PNG/WebP/GIF und Speicher-/Zeitgrenzen (Imagick, falls genutzt, nur mit `policy.xml`); Video aus (Frage 6);
   Dateiname nie vom Nutzer, Speicherpfad außerhalb von `public/`.
7. **Schlüsselablage:** private Schlüssel nur `ghost_profile_keys.private_key_enc` (libsodium secretbox, Schlüssel-Version vorn; Pixelfeds Klartext-Spalte `profiles.private_key` wird geleert); Hauptschlüssel `GHOSTSOZIALS_KEY_SECRET` nur in
   `/etc/ghostnode/ghostsozials.env`; nie in Logs, Ausnahmen, Exporten oder Admin-HTML (Test „Schlüssel nie in Logs“).
8. **Prozesse:** Code gehört root (nur lesbar), FPM-Pool und Horizon-Worker laufen als Systembenutzer `ghostsozials` mit Schreibrecht nur auf `storage/` und `bootstrap/cache/`; Valkey nur per Unix-Socket; der Importer liest PostgreSQL
   mit einer eigenen **nur-lesen**-Rolle.
9. **Web-Push:** Zustellung läuft über den Push-Dienst des Browsers (Google, Apple, Mozilla = US-Anbieter) → **aus per Standard**, Einschalten nur durch die Person mit CLOUD-Act-Hinweis
   (Regel der Webseite); Inhalt Ende-zu-Ende verschlüsselt (RFC 8291), nur „neue Benachrichtigung“ ohne Text.

---

## 6. Fotofunktionen (Pixelfed-Teil)

Im Fork **vorhanden** (Pixelfed), werden übernommen und an Regeln/Design angepasst: Foto-Beitrag mit bis zu 10 Bildern (je Bild ≤ 10 MB Quelle, JPEG/PNG/WebP, GIF nur Standbild,
neu kodiert, EXIF/GPS entfernt, Blurhash, Alt-Text, Reihenfolge), Profil-Raster, Sammlungen/Alben (öffentliche föderiert), Entdecken-Raster (ohne Tracking, Sperren/Stufen gelten),
Hashtags. **Entscheidung der Besitzerin 20.12. (Frage 6): V1 = Text-Beiträge und Bilder (≤ 10 je Beitrag), noch keine Videos**; Beitragslänge wie die jetzige Mastodon-Instanz
(Wert in B0 ablesen, Standard 500). Pixelfeds Video-Upload, Stories, Filter/Effekte und Orte (Geo, Datenschutz) bleiben **aus**. Eigen dazu: Alt-Text-Erinnerung vor dem Senden,
fehlender Alt-Text sichtbar markiert.

---

## 6a. Oberfläche (Entscheidung der Besitzerin 20.12.2026)

**Aufbau (Informationsarchitektur) wie die Mastodon-Weboberfläche, Aussehen eigenes GhostNode-Design.** Es wird nur das Layout-Prinzip übernommen – kein Mastodon-CSS,
keine Mastodon-Bilder/-Icons/-Logos; Icons aus einem eigenen oder sauber lizenzierten Satz (in `THIRD-PARTY.md`).
- **Linke Leiste:** Logo „GhostSozials“, Symbolzeile Start / Suche / Nachrichten / Benachrichtigungen / Profil, deutlicher Knopf **„Neuer Beitrag“** (die eine hervorgehobene Aktion),
  Navigation Entdecken / Öffentliche Feeds / Lesezeichen, einklappbar **„Eigene Feeds“** (Feed erstellen, eigene Feeds = Listen), **„Abonnierte Hashtags“**, Moderation/Administration
  (nur mit Recht), Fußzeile Über / Bedingungen / Datenschutz / Status / Verzeichnis + Version und **Quellcode-Link** (AGPL, Abschnitt 12).
- **Profilseite:** Banner, Avatar, Name/Handle, Knöpfe Direktnachricht / Folgen, Zähler Follower / Folge ich / Beiträge / Dabei seit, Bio, bestätigte Link-Felder (`rel=me`),
  Reiter Aktivitäten / Medien / Vorgestellt, Filter-Chips, angeheftete Beiträge.
- **Abweichend von Mastodon – volle Breite (Regel der Webseite):** keine schmale Mittelspalte; der Inhalt nutzt die **ganze Breite zwischen den Leisten** im **4-Spalten-Raster**
  (`sz-s|m|l|xl`): Beiträge in Timelines/Profil als Karten `sz-m` (Standard), Foto-Beiträge und der Reiter „Medien“ als Raster, Profilkopf `sz-xl`; optionale rechte Leiste
  (Trends/Benachrichtigungen) → „Leiste | Inhalt | Leiste“; Fenster/Pop-ups (Verfassen, Bildansicht) immer zwischen den Leisten; 2 Spalten schmal, 1 Spalte am Telefon.
- **Design:** GhostNode-Look (dunkel, Cyan/Gold) Standard, Theme „Warm“ optional; Apple-HIG-Grundsätze (Text ≥ 12 px, Kontrast ≥ 4,5 : 1 in jedem Theme, Trefferflächen ≥ 28/44 px,
  sichtbarer Fokus, Tastatur, reduzierte Bewegung/Transparenz), keine Inline-Skripte (CSP). Texte Deutsch (i18n de/en/fr/ja).
- **18+:** Feeds/Einträge eines geschützten Bereichs erscheinen nur nach bestandenem Tor; sonst steht nichts davon im HTML (Abschnitt 9).
- **Abnahme der Oberflächen-Etappe:** Bildschirmfotos bei **1400 px und 390 px** Breite für Start, Profil, Medien-Reiter, Entdecken, Verfassen-Fenster; Raster **ohne Lücken und
  Überlappungen**; automatische Prüfung Kontrast/Name-Rolle/Tastatur; kein Mastodon-Asset im Build (Prüfung per Liste).

---

## 7. Mastodon-Anteil (Ruby → PHP/Laravel)

Referenz: **Upstream-Tag v5.0.4 = Commit `ba8e15a133`** (der Fork-Stand `3a7570e946` enthält 18 GhostNode-Commits und ist nicht die Quelle); jeweils mit Kopfzeile (Abschnitt 12).
Portiert wird **nur, was Pixelfed nicht oder schwächer hat** – Ergebnis der Lückenanalyse in E4 (Sonnet, Liste in `docs/luecken.md`), voraussichtlich:
`app/lib/activitypub/{activity/*,parser/*,tag_manager}` dort, wo Pixelfed Mastodon-Objekte nicht vollständig liest (Sichtbarkeit „nicht gelistet“/„Direkt“, CW, `Update`, `Move`, Kontext),
`app/services/activitypub/{synchronize_followers,prepare_followers_synchronization}`, `app/lib/text_formatter`, `app/validators/{status_length,status_pin}`, Sichtbarkeits-Regeln
(`app/models/concerns`, `app/policies`), Listen/Filter/abonnierte Hashtags, soweit Pixelfed sie nicht hat. Ziel in Laravel: Services/Jobs/Policies unter `app/Ghost/**`.
`linked_data_signature` **nicht** in V1 (weitergeleitete Objekte werden beim Ursprung neu abgerufen – kein JSON-LD-Kanonisieren als Angriffsfläche).
**Nicht** portiert: React-Frontend, SCSS/Design, Maskottchen/Logos/Emoji-Sets/Icons, Sidekiq, Streaming-Server.
Lizenz: **AGPL-3.0-or-later** (README „either version 3 … or any later version“, `package.json`) → im AGPL-3.0-only-Gesamtwerk zulässig (Wahl der Version 3); portierte Dateien behalten `AGPL-3.0-or-later`.

---

## 8. Webseiten-API (Vertrag)

Muster wie `botapi.php` / `siteapi.js`: **HMAC-SHA256 über den rohen JSON-Text** (Kopfzeile, base64url, Vergleich mit `hash_equals`), `ts` und `n` **im signierten Körper**,
Zeitstempel ± 120 s, Einmal-Nummer (128 Bit, gespeichert 10 min, atomar per eindeutigem Index), Körper ≤ 64 KB, `act` aus fester Liste.
Transport: Ziel-Adresse fest aus der Konfiguration (nie aus Daten), entweder Loopback (`127.0.0.1`, gleicher Server) oder HTTPS mit Zertifikatsprüfung; **keine Weiterleitungen, kein Proxy**.
**Antwort ebenfalls signiert und an die Anfrage gebunden** (enthält `n` der Anfrage + eigenes `ts`; der Client verwirft Antworten mit fremder Einmal-Nummer – sonst ließe sich ein altes `{ok:true}` wiederverwenden).
Schlüssel aus einem gemeinsamen Geheimnis (`GHOSTSOZIALS_SITE_SECRET`, ≥ 32 Byte Zufall, `/etc/ghostnode/ghostsozials.env`, 0640 root:ghostsozials; auf der Webseite in deren env)
per `hash_hkdf('sha256', …)` mit zwei Kontexten: `ghostsozials-to-site-v1` und `site-to-ghostsozials-v1` (Richtungen nie vertauschbar). Wechsel des Geheimnisses: Kopf `kid`, zwei Schlüssel gleichzeitig gültig während des Wechsels.
Neues Modul `inc/modules/sozapi.php` + Endpunkt `sozapi.php` auf der Webseite; Empfänger `POST /siteapi` in GhostSocials. Jeder Aufruf: Audit auf beiden Seiten.

**GhostSocials → Webseite** (`POST https://<web>/sozapi.php`, `{"act": …}`):
| act | Zweck | Antwort |
|---|---|---|
| `user.get` (`sub`) | Konto-Stand: `active`, `banned`, `username` (preferred_username), `display`, `locale`, `roles[]`, `perms[]` (nur `social.*`, `federation.moderate`), `twofa_ok`, `deleted` | JSON |
| `gate.check` (`sub`, `area`) | Tor je Bereich (Einhängepunkt, Abschn. 9): `ok` bool, `reason` | `{ok, reason, ttl}` |
| `state.get` | globaler Zustand: `maintenance`, `panic` (Not-Aus), `adult_off`, Version | JSON |
| `perm.check` (`sub`, `perm`) | Live-Prüfung vor sensiblen Aktionen (Sperren, Admin) | `{ok}` |
| `audit.write` (`sub`, `action`, `target`, `meta`) | Audit der Webseite (Moderation, Rollen, Sperren, Tor-Entscheidungen) | `{id}` |
| `club.list` / `club.events` (E10a) | öffentliche, gelistete Clubs/Events zum Föderieren (nie Mitgliederlisten, nie 18+) | JSON |
| `report.adult` (`rid`, `cnt`) (R5c/R5d) | Meldung mit markierten Beiträgen: nur Meldungsnummer + Anzahl (ganze Zahlen ≥ 1, sonst 400); Webseite speichert je `rid` (Upsert), Protokoll nur im maskierten 18+-Log, Anzeige nur für wirksame 18+-Moderatoren (`adult.moderate` + eigenes Verified 18+); bearbeitet wird in GhostSocials | `{ok}` |

**Webseite → GhostSocials** (`POST /siteapi`):
| act | Zweck |
|---|---|
| `user.changed` (`sub`, Feld) | Rolle, Name, Bann, Löschung → Sitzungen sofort beenden; Bann/Löschung → Föderation (Delete Actor) anstoßen |
| `state.changed` | Panik/Not-Aus/Wartung/Stufe geändert → Caches leeren, Zustellung ggf. anhalten |
| `club.sync` (E10a) | Club angelegt/geändert/entfernt → Group-Actor und Events aktualisieren |
| `ping` | Gesundheitsprüfung |

Regeln: **fail closed** – antwortet die Webseite nicht innerhalb 2 s, gilt „nicht erlaubt“ für Tor, Moderation und Admin, und `state.get` gilt als „Panik an / 18+ aus“
(Lesen öffentlicher Seiten bleibt möglich). **Schreiben** (Beitrag, Folgen, Hochladen) braucht einen `user.get`-Stand ≤ 5 min; älter → nur Lesen, bis die Webseite wieder antwortet
(sonst könnte ein gebanntes Konto bei Webseiten-Ausfall weiter posten). Caches kurz (Rollen 30 s, Tor 15 s, Zustand 5 s); Rechte werden nie dauerhaft lokal gespeichert;
`audit.write` bei Ausfall → lokale Warteschlange, nachgeliefert, nie verworfen; die Webseite vergibt nie über diese API Verified 18+. Moderations-/Admin-Rechte wirken nur mit
`twofa_ok` (Regel der Webseite: Zentrale-Rechte nur mit 2FA); RootAdmin/Besitzerin-Regeln der Webseite gelten unverändert, weil `perms[]` von dort kommt.
Anmeldung: OIDC Authorization Code **mit PKCE S256, `state` und `nonce`** (`oidc_service_client('ghostsozials', …, perm 'social.access')`, Weiterleitung exakt
`https://social.<domain>/auth/oidc/callback`); `id_token` geprüft: nur RS256, Schlüssel aus JWKS der Webseite (`kid`), `iss` exakt, `aud` = Client-ID, `exp`/`iat`, `nonce`.
Sitzung serverseitig (Laravel-Sitzung, Treiber Valkey/Datenbank), Cookie `__Host-`, `Secure`, `HttpOnly`, `SameSite=Lax`, neue Sitzungs-ID nach Login; **CSRF-Marke (Laravel-Middleware, keine Ausnahmen außer Inbox/`/siteapi`) + `Origin`-Prüfung auf jedem ändernden Aufruf**; API-Tokens (Passport) nur für die Client-API (E11).
Konto-Schlüssel `sub` = GhostID-Nummer; Benutzername **neuer** Konten = `preferred_username` mit Ausweichregel wie im Mastodon-Fork (Kollision/gesperrt → Nummer); importierte Konten
behalten ihren Mastodon-Namen unverändert (URL-Stabilität). Keine zweite Passwort-/2FA-Abfrage (Regel der Webseite: 2FA beim Login).

---

## 9. 18+-Einhängepunkte (neutral)

Genau **eine** Stelle `gate_check(sub, area)` (ruft `gate.check`, frisch je Anfrage, kein Dauer-Cache > 15 s) – alle anderen Stellen rufen sie, nie eigene Logik.
- Die Markierung „🔞 18+-Inhalt“ je Beitrag (Schalter beim Verfassen, Hinweisabfrage bei Verdacht, Meldegrund „nicht als 18+ markiert“) setzt `statuses.adult_mark`; markierte Beiträge
  erscheinen nur hinter dem Tor und werden **im allgemeinen Bereich nie föderiert** (eine ausgehende Prüfstelle).
- Server der Stufe `adult` verhalten sich im allgemeinen Bereich wie `suspend`; die Liste ist nur hinter dem Tor sichtbar (nichts in HTML/Suche/Feeds/OG/API/Föderation für andere).
- Panik/Not-Aus der Webseite schaltet sofort (`state.changed`); Test: keine Ausgabe markierter Inhalte bei Panik.
- Ein interner Anschluss weiterer GhostNode-Dienste (nur lokal, hinter dem Tor, nie öffentliche Föderation) ist als Einhängepunkt `internal_peers` vorgesehen; Einzelheiten stehen im nicht öffentlichen Dokument.
- Texte für 18+-Bereiche schreibt die Besitzerin (Felder mit festen Schlüsseln, Abschnitt Regeln der Webseite).
Bau Sonnet, **Prüfung Opus (high)**, Tests: Leck-Tests (nichts im HTML, Suche, Feed, OG, API, Föderation für ungeprüfte Personen).

---

## 10. Verhältnis zur Webseite (GhostCommunity)

**Entscheidung der Besitzerin 20.12.2026 (Fusion, Fragen 3 und 4 = ja):**
1. **GhostSocials ist der einzige föderierende Server.** Die Webseite föderiert nach dem Umzug **nicht mehr selbst** (`activitypub.php`/`ap.php` Version 9.2 werden abgelöst).
   Grund: „keine zwei föderierenden Identitäten je Person“, eine Prüfstelle, ein Schlüsselbund, eine Sperrliste. Die GhostNode-Föderation 8.1 (`federation.php`, Ed25519, Partner-Server) ist ein anderes Protokoll und bleibt unberührt.
2. **Bestehende Webseiten-Actors** (`@name@<hauptdomain>`): pro Konto, das bei der Webseite `ap_on` hat, wird beim Umzug ein GhostSocials-Konto angelegt (gleiche GhostID) und ein **`Move`** vom alten Actor gesendet (`movedTo`, `alsoKnownAs` beidseitig) – Follower ziehen mit. Die Webseite behält **12 Monate** nur eine schlanke „Alt-Antwort“: WebFinger, Actor-Dokument mit `movedTo`, 410/301 für Objekte, Schlüssel bleibt zum Signieren des `Move`; danach entfernen. Fremde Inhalte hat die Webseite nie gespeichert (9.2 „nur ausgehend“) – nichts zu migrieren außer Follower-Zeilen.
3. **Clubs und Events** bleiben in der Webseite (Verwaltung, Mitglieder, Rechte). GhostSocials veröffentlicht öffentliche, gelistete Clubs als **Group-Actors** und Events als `Event` über die Webseiten-API `club.*` (Etappe E10a) – nie Mitglieder, nie 18+. Die Club-Leitung schaltet „im Fediverse“ in der Webseite.
4. **Mikroblog der Webseite** (`comm_posts` in `community.php`): **entschieden** – der öffentliche Beitragsstrom wandert nach GhostSocials (Fusion); `community.php` zeigt Links/einen eingebetteten Strom (signierte Lese-API oder Link, **unsicher**: Aufwand) und behält Profile, Clubs, Events, Chat. Alte `comm_posts` werden **nicht** föderiert migriert (Frage 3 wie empfohlen); auf Wunsch später ein Archiv-Import als lokale, nicht föderierte Beiträge (eigene kleine Aufgabe in E10b).
5. Profil „GhostProfile“ der Webseite verlinkt das GhostSocials-Konto (`rel=me`, `alsoKnownAs`), nur auf Wunsch der Person; Bildquelle `picture`-Claim als Startavatar.
6. **GhostStrip** (18+ Darkroom): **nicht Teil der Fusion**, bleibt eigener Dienst; nur der interne Einhängepunkt aus Abschnitt 9 – öffentlich keine Föderation.

---

## 11. Umzug von Mastodon (Schritt für Schritt)

**Ausgangslage:** Mastodon v5.0.4 (Fork) auf `social.<domain>`, PostgreSQL, Valkey, Medien unter `/var/lib/ghostnode-mastodon`; Konten per GhostID-SSO.

**Kernidee: Ersatz an Ort und Stelle statt Umzug per Move.** Bleibt die Domain `social.<domain>` und werden die Actor-/Objekt-URLs von Mastodon exakt übernommen
(`https://social.<domain>/users/<name>`, `…/statuses/<id>`, gleiche Inbox-Pfade, gleiche **öffentliche Schlüssel**), merken fremde Server nichts: bestehende Follows, Follower-
Listen und zwischengespeicherte Beiträge bleiben gültig. Nötig dafür:
(a) **alle Schlüssel** jedes lokalen Kontos **und des Instanz-Actors (ID −99)** übernehmen. In Mastodon v5.0.4 liegen sie **nicht mehr** in `accounts.private_key` (Spalte entfernt,
`db/post_migrate/20261016161747`), sondern in der Tabelle **`keypairs`** (mehrere je Konto, `type` rsa/ed25519/…, `local_fragment` = `#main-key` bei alten, `#rsa-<hex>` bei neueren Konten,
`revoked`, `expires_at`), der private Teil **mit Rails-ActiveRecord-Encryption verschlüsselt** (Schlüssel in `/etc/ghostnode/mastodon.env`). Weg: Export **innerhalb des Mastodon-Containers**
über `bin/rails runner` (Mastodon entschlüsselt selbst), direkt per Pipe in den Importer, der sofort mit secretbox neu verschlüsselt – nie als Klartext-Datei, nie im Log; kein Nachbau der
Rails-Kryptografie in PHP. Ohne die Schlüssel würden fremde Server den neuen Schlüssel erst nach Signaturfehler/`Update` neu holen (Mastodon tut das, andere nicht alle – **unsicher**).
(b) je Konto das **URL-Schema** (`accounts.id_scheme`: 0 = `/users/<name>`, 1 = `/ap/users/<id>`; seit Mastodon 4.5 ist 1 Standard für neue Konten – auf dieser jungen Instanz vermutlich
fast alle) und alle Beitrags-IDs/-URIs unverändert übernehmen (`statuses.uri` ist bei lokalen Beiträgen gespeichert; lokale Konto-URIs berechnet Mastodon aus Schema + ID/Name);
(c) Follower-Inboxen (`follows` + `accounts.inbox_url/shared_inbox_url` fremder Konten) importieren, damit sofort zugestellt wird, **mit den Aktivitäts-IDs** (`follows.uri`,
`follow_requests.uri`, `blocks.uri`, Favoriten-IDs) – ein `Undo` nach dem Umzug muss die alte ID nennen;
(d) `WebFinger`/NodeInfo-Antworten kompatibel, `followers_synchronization` (FEP-8fcf) und `/contexts/…` bedient;
(e) **alte Medien-Adressen** (`/system/media_attachments/…`, `/system/accounts/avatars|headers/…`) bleiben abrufbar (Zuordnungstabelle oder gleicher Pfad), weil fremde Server sie verlinken;
(f) gelöschte Beiträge/Konten als `tombstones` übernehmen (410 statt 404, IDs nie neu vergeben);
(g) `Move` nur für Konten, deren Handle sich ändert (Namensänderung) und für die Webseiten-Actors (Abschnitt 10).
Was bei geänderten Actor-URLs möglich wäre: nur `Move` (Follower müssen zustimmen/folgen neu, Beiträge bleiben am alten Konto) – daher wird die URL-Struktur gehalten.
**Bestandsaufnahme vor E2** (Lead, nur lesend, nur Zählungen, keine Inhalte): Anteil `id_scheme` 0/1, `keypairs` nach `type`/`local_fragment`, Anzahl Zitate (`quotes`), Sammlungen,
Umfragen, Listen, Filter – das Ergebnis legt das Router-Schema in E3 fest, nicht erst im Importer (B0).
**Nicht übernommen (Datensparsamkeit):** Passwort-Hashes, OTP-/WebAuthn-Daten, Sitzungen, OAuth-Tokens/-Apps, Web-Push-Abos, IP-Adressen (`users.*_ip`, `login_activities`,
`session_activations`, `ip_blocks`), E-Mail-Adressen (gehören zur GhostID), Admin-Notizen nur nach Entscheidung.

**Schritte:**
1. **Vorbereitung** (vor E8a, Zählungen schon in B0): Bestandsaufnahme (Anzahl Konten, Beiträge, Medien-GB, Follower-Hosts, benutzte Funktionen: Listen, Umfragen, Filter, Boosts), Abzug der Mastodon-Tabellen auf Testserver, Ankündigung an alle Konten (≥ 30 Tage), Hinweis: Apps müssen neu angemeldet werden, Lücken der Client-API siehe E11.
2. **Importer** `ghostnode ghostsozials import-mastodon` (Lesezugriff auf PostgreSQL über `pdo_pgsql` mit eigener nur-lesen-Rolle; Schlüssel über den Container-Export aus (a)): `accounts`/`users` (GhostID über `identities`/OIDC-`sub`, `id_scheme`, `keypairs`, Profil, Felder), `statuses` (+ `media_attachments`, `mentions`, `tags`, `status_edits`, `polls` nur Anzeige), `follows`, `follow_requests`, `blocks`, `mutes`, `favourites`, `bookmarks`, `account_domain_blocks`, `domain_blocks` (→ `ghost_hosts`-Stufen), `custom_filters`, Fremdkonten als Referenz – Ziel ist das Pixelfed-Schema + `ghost_*` (Abschnitt 4), IDs unverändert; Medien aus Paperclip-/Pfaden kopieren und neu kodieren. **Trockenlauf** mit Bericht (Zahlen, Fehler, nicht übertragbare Teile), idempotent, wiederholbar (Delta-Lauf).
3. **Staging**: GhostSocials auf eigener Test-Subdomain **auf demselben Server** mit Kopie des Abzugs, **Föderation hart aus** (Worker ohne Zustellung + Netzsperre nach außen – die Kopie enthält die echten
   privaten Schlüssel; eine einzige Zustellung von dort wäre nicht rückholbar), Zugriff nur Lead/Besitzerin, Kopie samt Schlüsseln nach der Probe löschen (personenbezogene Daten).
   Prüfung: Stichproben von Konten/Beiträgen/Medien, Schlüssel-Gleichheit (öffentlicher Teil je keyId), URL-Gleichheit, Leistungsmessung.
4. **Generalprobe** mit Test-Konto auf eigener Gegenstelle (Mock + eigene Testinstanz, Namensauflösung der echten Domain nur dort per Hosts-Eintrag auf die Staging-Instanz): Follow, Antwort, Boost, Unfollow (`Undo` mit alter ID), Löschen über die übernommenen URLs.
5. **Cutover-Fenster**: `ghostnode backup`; Mastodon auf Wartung/nur lesen (nginx 503 mit `Retry-After` für Schreibwege **und** Inbox – fremde Server stellen später erneut zu); Sidekiq-Zustellwarteschlange
   **abarbeiten lassen** bis leer (nicht löschen), dann stoppen; Delta-Import; nginx `social.<domain>` auf GhostSocials umstellen; Federation einschalten; Beobachtung (Zustellungen, Fehlerquote, Inbox-Verkehr) 2 h.
6. **Nach dem Umzug**: Mastodon-Container gestoppt, **Daten 30 Tage unverändert aufbewahrt** (Backup bleibt; mit der 14-Tage-Rotation liegen sie also bis zu 44 Tage vor), danach Rolle `social` stilllegen
   (`ghostnode mastodon remove` behält Daten laut bestehender Regel); `/@name/<id>` und `/@name` bleiben **echte Seiten** (das ist die `url` jedes Beitrags im Fediverse); nur `/web/…`, `/api/…`,
   `/settings/…`, `/auth/…` → Hinweisseite; `/api/v1|v2/…` bedient die Client-API (E11).
7. **Rückfall (Rollback)**: innerhalb der ersten 24 h: nginx zurück auf Mastodon, Mastodon-Daten unverändert → Beiträge, die in der Zwischenzeit nur in GhostSocials entstanden, gehen per Export (Outbox-JSON) und Wiedereinspielung **nicht automatisch** zurück (Bekanntgabe vorher). Danach nur Vorwärtskorrektur. Importer ändert Mastodon nie.
   Grenzen ehrlich: bereits gesendete `Delete`/`Undo`/`Accept` sind draußen nicht rückholbar, in GhostSocials angenommene Follows fehlen in Mastodon, Inbox-Eingänge dieser Zeit fehlen dort ebenfalls.
   **Empfehlung:** die ersten 2 h (Beobachtung) als **Schreibsperre** für lokale Konten fahren (Lesen + Inbox an) – dann ist der Rückfall in dieser Zeit fast verlustfrei; Inbox-Rohdaten dieser Zeit
   werden aufgehoben (7 Tage), um sie bei Rückfall prüfen zu können.
8. **Ausnahmen**: Konten mit abweichendem Handle (Umbenennung) → `Move`; Konten ohne GhostID (Notzugang des Besitzers: Passwortanmeldung `/auth/sign_in` entfällt, Ersatz: GhostID-Anmeldung der Besitzerin); Mastodon-Funktionen ohne Gegenstück (Listen/Filter teils, Umfragen nur Anzeige – späte Stimmen fremder Server werden verworfen, **Zitate** und Mastodon-5-**Sammlungen** nur als Link/Anzeige, `quote_authorizations` bleiben abrufbar – **unsicher**, am Abzug zählen) in der Ankündigung nennen.

**Risiko:** Schlüssel-/ID-Übernahme ist der heikelste Teil (Opus-Prüfung, Sicherheit); Importer läuft nur mit Backup davor.
**Backups:** der Backup-Tar enthält DB-Dump (mit `private_key_enc`) **und** `/etc/ghostnode` (mit dem Hauptschlüssel) – die Verschlüsselung schützt also nicht gegen jemanden mit dem Backup.
Backups deshalb wie Geheimnisse behandeln (0600, nur root, Ablage nur eigener Server/Storage Box); ob `ghostnode-backup` verschlüsselt, prüft E7 (**unsicher**, Frage 10).
**Datenschutz:** gleicher Verantwortlicher, gleicher Zweck, neues System → Ankündigung ≥ 30 Tage, Datenschutzerklärung (Besitzerin) vor dem Cutover anpassen, Ausschlussliste oben.

---

## 11a. Umzug von GhostPictures (Pixelfed) – Fusion

**Ausgangslage:** Pixelfed v0.15.2 (Commit `b19607f1…`) auf `pixel.<domain>` (Webseiten-Modul `66-pixelfed.sh`), MariaDB (eigene DB), Valkey, Medien unter `/var/lib/ghostnode-pixelfed`;
Anmeldung per GhostID (Tabelle `user_oidc_mappings` = OIDC-`sub`, Recht `pixelfed.access`). Pixelfed-Adressen (geprüft im Klon, `routes/*.php`, `app/Models/{Profile,Status}.php`):
Actor `https://pixel.<domain>/users/<name>` (keyId `#main-key`), Profil-HTML `/<name>`, Beitrag `/p/<name>/<id>` (+ `/activity`), Sammlung `/c/<id>`, Shared Inbox `/f/inbox`,
Konto-Inbox `/users/<name>/inbox`, Instanz-Actor `/i/actor`, `followers_synchronization` vorhanden. Schlüssel liegen **unverschlüsselt** in `profiles.private_key` (bzw. Instanz-Actor-Tabelle).
IDs: Pixelfed-Snowflake (`config/snowflake.php`, Epoche 10.02.2019) – **gleiches Verfahren wie die neue App** (Fork), andere Worker-ID (Abschnitt 4).

**Was fremde Follows am Leben hält (Analyse):** Ein fremder Server kennt die Person als `@name@pixel.<domain>` (Actor-URI + Schlüssel). Drei Wege:
| Weg | Was bleibt | Was bricht | Bewertung |
|---|---|---|---|
| A **Alt-Domain-Modus + `Move`** (Empfehlung) | GhostSocials bedient `pixel.<domain>` als **zweite lokale Domain nur für Altbestand**: WebFinger, Actor (Schlüssel übernommen), alte Beitrags-/Sammlungs-URLs, Inboxen. Dann sendet jeder Alt-Actor ein `Move` auf das GhostSocials-Konto derselben GhostID (`alsoKnownAs` vorher gesetzt). Follower auf Mastodon/Misskey/Pixelfed-Servern mit Move-Unterstützung ziehen automatisch um; alte Beiträge bleiben unter ihren URIs abrufbar und gehören weiter dem Alt-Actor | Server ohne Move-Unterstützung: Follower bleiben am Alt-Actor (der Alt-Actor zeigt `movedTo`, neue Beiträge kommen dort nicht mehr an) | erfüllt „eine Identität je Person“, kein Bruch für die meisten Gegenstellen |
| B Alt-Domain dauerhaft als eigene Identität | alles | zwei Identitäten je Person, zwei Profile, Fusion nur in der Oberfläche | widerspricht dem Ziel |
| C nur Weiterleitung (301) + `Move` ohne laufenden Alt-Actor | nichts Verlässliches | `Move` muss vom Alt-Actor signiert und dessen Actor-Dokument mit `movedTo` abrufbar sein; ohne laufenden Actor scheitert die Prüfung beim Empfänger | nicht machbar |

**Schritte (Weg A):**
1. **Vorbereitung:** Bestandsaufnahme nur lesend (Konten, Beiträge, Medien-GB, Sammlungen, Stories, Videos, Follower-Hosts, Konten **ohne** GhostSocials-Gegenstück, Namenskonflikte).
2. **Übernahme** `ghostnode ghostsozials import-pixelfed` (nur lesen, eigene MariaDB-nur-lesen-Rolle). Weil GhostSocials ein Pixelfed-Fork ist, ist es **dasselbe Schema** (Version vorher
   angleichen: GhostPictures läuft auf v0.15.2 = Fork-Basis): Zeilen werden mit **gleichen IDs** übernommen (`users`, `profiles`, `statuses`, `media` + Dateien, `followers`, `follow_requests`,
   `likes`, `bookmarks`, `collections` + `collection_items`, `user_filters`, `instances` → `ghost_hosts`), GhostID über `user_oidc_mappings`, Schlüssel sofort in `ghost_profile_keys`
   verschlüsselt, jedes übernommene Konto bekommt in `ghost_identity` `home_domain = pixel.<domain>`, `id_scheme = 2` (URIs bleiben exakt). Videos (Frage 6: V1 ohne Video): Datei wird
   übernommen und weiter ausgeliefert, nur neue Video-Uploads sind aus. Trockenlauf, idempotent, Delta.
3. **Zuordnung je Person:** gleiche GhostID mit GhostSocials-Konto → Pixelfed-Konto wird **Alt-Actor dieses Kontos** (Profilreiter „Fotos“ zeigt die alten Bilder mit); ohne GhostSocials-Konto →
   GhostSocials-Konto wird angelegt (Benutzername: Pixelfed-Name, bei Kollision Regel aus Frage 8); Pixelfed-Konten ohne GhostID (Altbestand) → nur Archiv, kein `Move`.
4. **Staging/Generalprobe** wie Abschnitt 11 (Schritte 3–4), zusätzlich: `Move` an eigene Testinstanz, Follower ziehen um.
5. **Cutover** (erst **nach** dem Mastodon-Cutover, weil die Ziel-Konten auf `social.<domain>` existieren müssen): Pixelfed auf Wartung, Warteschlangen abarbeiten, Delta-Import, nginx
   `pixel.<domain>` → GhostSocials (Alt-Domain-Modus), Prüfung, dann `Move` **gestaffelt** (≤ 50 Konten/h, damit fremde Server nicht drosseln).
6. **Danach:** Alt-Domain-Modus bleibt **mindestens 12 Monate** (wie die Webseiten-Actors), danach nur noch WebFinger + Actor mit `movedTo` + 410; Pixelfed-Daten 30 Tage unverändert, dann
   Rolle stilllegen (`ghostnode pixelfed remove` behält Daten). Rückfall: in den ersten 24 h nginx zurück auf Pixelfed – **vor** dem ersten `Move`; nach `Move` nur Vorwärtskorrektur.
7. **Nicht übernommen:** Passwörter, 2FA, Sitzungen, OAuth-Tokens/-Apps, IPs, E-Mails, Stories (laufen ohnehin ab), Direktnachrichten (Frage 9, Empfehlung: übernehmen), Pixelfed-Gruppen (Beta).

**Technische Folge für den Kern (E3):** „lokal“ heißt **Domain-Liste** (`social.<domain>` = Hauptdomain, `pixel.<domain>` = Alt-Domain nur für Altbestand/`Move`; die Webseiten-Actors
der Hauptdomain behält die Webseite selbst, Abschnitt 10.2); Router, WebFinger, Signaturen und URI-Erzeugung arbeiten mit dem Host der Anfrage bzw. `ghost_identity.home_domain` (Risiko 6). Neue Konten nur auf der Hauptdomain.

---

## 12. Lizenzanalyse und Kennzeichnung

| | Mastodon | Pixelfed | GhostSocials |
|---|---|---|---|
| Lizenz (geprüft in den Klonen 20.12.2026) | **AGPL-3.0-or-later** (`LICENSE` AGPL-3.0; README „or any later version“; `package.json`) | **AGPL-3.0-only** (`LICENSE`; `composer.json`) | **AGPL-3.0-only** |
| Stand | Upstream-Tag v5.0.4 = `ba8e15a133` (Referenzklon `ghostnode-labs/mastodon`; Fork-Stand `3a7570e946` ist **nicht** die Quelle) | Tag v0.15.2 = `b19607f1315b` (Basis des Forks, wie GhostPictures); Klon-Stand dev `665d9f9cc4` (30.11.2026, meldet 0.15.2) | Fork von Pixelfed + Mastodon-Ports + eigener Code |
| Kompatibilität | gleiche Lizenzfamilie (AGPL-3.0); „or later“ erlaubt die Wahl 3.0 → mit AGPL-3.0-only vereinbar | AGPL-3.0-only = identisch | Gesamtwerk AGPL-3.0-only |

Abhängigkeiten (Composer, dev-Stand): alle mit AGPL-3.0-only vereinbar (Abschnitt 2); Laravel = MIT.

**Kennzeichnung (verbindlich, an den Fork angepasst):**
1. **Unveränderte Pixelfed-Dateien** behalten ihren Upstream-Zustand (keine Kopfzeilen hineinschreiben – das würde jeden Merge brechen). Herkunft und Lizenz stehen maschinenlesbar in
   **`REUSE.toml`** (FSFE-REUSE-Standard: Pfade → `SPDX-FileCopyrightText: Pixelfed-Projekt und Beitragende`, `SPDX-License-Identifier: AGPL-3.0-only`, Basis-Commit) und in
   `docs/upstream-manifest.txt` (Pfad + Git-Blob-Hash am Basis-Commit, vom Werkzeug erzeugt).
2. **Von uns geänderte Pixelfed-Dateien:** markierte Blöcke `// GHOSTNODE: <Grund>` … `// /GHOSTNODE` plus Eintrag in `docs/upstream-patches.md` (Datei, Datum, Grund) – das erfüllt AGPL § 5 a
   („prominent notices stating that you modified it, and giving a relevant date“).
3. **Aus Mastodon portierte Dateien/Blöcke:** Kopf `Copyright (c) 2016-2026 Eugen Rochko & other Mastodon contributors`, `SPDX-License-Identifier: AGPL-3.0-or-later`,
   `Ported-from: mastodon <Pfad> @ v5.0.4 (ba8e15a133)`, `Changes (JJJJ-MM-TT): <kurz>`; ein Block je Herkunft.
4. **Eigene Dateien:** `SPDX-License-Identifier: AGPL-3.0-only`, `SPDX-FileCopyrightText: GhostNode Labs`.
5. **`tools/check-provenance.php`** (E0, läuft in der Suite und CI; zusätzlich `reuse lint`): Fehler bei `Ported-from:` ohne Eintrag in `THIRD-PARTY.md`, Eintrag ohne Datei,
   fehlendem SPDX/Copyright, nicht erlaubter Lizenz, geänderter Upstream-Datei ohne `GHOSTNODE`-Markierung/`upstream-patches.md`-Eintrag (Vergleich mit dem Manifest), und
   Composer-Paket ohne erlaubte Lizenz (aus `composer.lock`).
6. **Quellenseite der Webseite:** die Besitzerin wünscht eine **gesonderte Seite** „GhostSocials“ unter „📜 Quellen & Lizenzen“. Damit nicht zwei Listen von Hand gepflegt werden:
   GhostSocials erzeugt `docs/third-party.json` im Feldformat der Webseite (`kind`, `name`, `version`, `where`, `source_url`, `licence`, `licence_note`, `copyright`, `note`, `date`,
   `adult: false`) aus `THIRD-PARTY.md` + `composer.lock` + Manifest; die Webseite liest sie für die gesonderte Seite ein und führt in ihrer eigenen `inc/data/third-party.json` nur
   **einen** Sammeleintrag `kind: programm` „GhostSocials“ (Verweis auf die Seite). Stand 20.12.: `inc/data/third-party.json` existiert bisher nur auf dem Webseiten-Zweig
   `work/lizenzseite` (gesichert als `origin/backup/lizenzseite`), noch nicht auf `main`; dort gibt es schon einen `code`-Eintrag zu Pixelfed v0.15.2.
7. Marken: Namen „Mastodon“/„Pixelfed“, Logos, Maskottchen, Emoji-Sets, Schriften werden in der Oberfläche **nicht** benutzt (Pixelfed-Branding im Fork wird ersetzt); genannt nur auf
   „Über“/Quellenseite. Übersetzungen aus Pixelfed (`resources/lang`) dürfen bleiben (AGPL, Herkunft über `REUSE.toml`).
8. Gesamt-Hinweis in der Oberfläche (Fußzeile/„Über“): Quelltext-Link auf **genau die laufende Version** (Tag/Commit, AGPL § 13), Hinweis auf Mastodon/Pixelfed als Grundlage.

---

## 13. Moderation, Datenschutz

Moderation wie Webseite-Plan Abschnitt 9 + 18.1 (Stufen inkl. `adult`, Recht `federation.moderate`, Audit zur Webseite, Meldungen rein/raus, Filter, AutoMod, Konto-Sperren; Sanktionen der Webseite wirken sofort über `user.changed`).
Datenschutz wie Abschnitt 10 des Webseite-Plans: Opt-in-Hinweis (Konto anlegen = föderiert; Hinweis auf nur „Bitte um Löschen“ bei fremden Servern), Löschen föderiert, Aufbewahrung 60/14/30 Tage, Export, keine IPs fremder Server dauerhaft, Datenschutzerklärung ergänzt durch die Besitzerin. GhostID-Löschung → `Delete(Actor)` an alle Hosts.
Privatsphäre-Standard: neue Konten `discoverable` an, `indexable` aus (Entscheidung offen – kleine Frage im Bau, Standard datensparsam).

---

## 14. Teststrategie (nur Mocks)

- Pest/PHPUnit-Suite des Forks + eigene Tests unter `tests/Ghost/**` auf **SQLite im Speicher** (schnell, Helfer) **und MariaDB** (Lead vor jedem Merge, CI); Netz nur über
  `Http::fake()`/Guzzle-Mock-Handler und einen gefälschten DNS-Auflöser im Netzwächter, **eigene Fixtures** (10 aus Webseite-E0 + je Software „mastodon-v5-ähnlich“, „pixelfed-ähnlich“,
  „misskey-ähnlich“, „lemmy-Gruppe“, „mobilizon-Event“), nie echte Konten/Server.
- Sicherheit: Signatur-Rundlauf und Fehlerfälle, SSRF/DNS-Rebinding, Medien-Proxy kein offener Proxy, Sichtbarkeits-Lecktests (inkl. „Nur Folgende“ per GET ohne Signatur), Tor-Lecktests,
  Schlüssel nie in Logs, Importer-Schlüsseltest, CSRF/Sitzung, Webseiten-API-Testvektoren (gemeinsam mit der Webseite).
- Importer: selbst erzeugte kleine Mastodon- bzw. Pixelfed-Tabellenauszüge, Idempotenz, Trockenlauf, Delta.
- Upstream-Merges: vor jedem Merge volle Suite + Lecktests; Opus prüft Änderungen an Föderation/Signaturen/Sichtbarkeit.
- Oberfläche: Bildschirmfotos 1400/390 px, Raster ohne Lücken, Kontrast/Name-Rolle/Tastatur automatisch.
- Root-Skript: `tools/tests/server_root_test.sh` (Mock) für Rolle `ghostsozials`.
- Kompatibilität mit echten Servern **nur durch den Lead** gegen eigene Instanzen (Alt-GhostSocials, GhostPictures, Test-Instanz) mit Freigabeliste.
- Der Lead prüft vor jedem Merge selbst (Regel); Opus prüft Sicherheits-/18+-Etappen vor Merge.

---

## 15. Leistungsziele

Inbox p95 < 50 ms (prüfen + einreihen), Timeline-Seite p95 < 150 ms bei 100 000 Beiträgen, Zustellung an 5 000 Follower in < 5 min (Shared Inbox, Horizon-Worker),
Worker-Speicher < 256 MB je Prozess, Medien-Cache ≤ 5 GB, Valkey < 512 MB. Lasttest in E12. Kein SQLite-Betrieb.

---

## 16. Betrieb

Neue Root-Script-Rolle `ghostnode ghostsozials install|update|backup|status|remove|import-mastodon|import-pixelfed|cutover|rollback|check` als Modul `server/module/NN-ghostsozials.sh`
(Vorlage: das bestehende `66-pixelfed.sh` – gleiche Bausteine; eigene Mock-Testdatei): eigener Systembenutzer `ghostsozials`, **PHP-8.4-FPM-Pool**, eigene MariaDB-Datenbank/-Benutzer,
eigene **Valkey**-Instanz (nur Unix-Socket), systemd `ghostsozials-horizon.service` + Scheduler-Timer, nginx-vhost (nur `public/` und `index.php`), TLS wie die anderen Dienste,
feste Version (Git-Commit + Prüfung oben im Modul, `composer install --no-dev` aus der `composer.lock`), Backup-Hook `/etc/ghostnode/backup.d/` (DB-Dump + `storage/` ohne Cache/Logs),
`ghostnode check` meldet Warteschlange/Fehlerquote. Geheimnisse nur in `/etc/ghostnode/ghostsozials.env` (0640 root:ghostsozials, einmal erzeugt, nie überschrieben):
`APP_KEY`, DB-Passwort, `GHOSTSOZIALS_SITE_SECRET`, `GHOSTSOZIALS_KEY_SECRET`, OIDC-Client-Geheimnis, Passport-Schlüssel, VAPID-Schlüssel, HMAC-Schlüssel des Medien-Proxys –
die Laravel-`.env` im Code-Verzeichnis ist nur ein Verweis darauf. Vor Update immer `ghostnode backup`. Kein US-Cloud-Dienst. Domain-Umstellung nur über `cutover` (Abschnitte 11/11a).

---

## 17. Etappen

Aufwand in Arbeitstagen **einer Person inkl. Tests**, grob (**unsicher** ±40 %). Jede Etappe ist so geschnitten, dass **ein Sonnet-Helfer sie in einem Zug** schafft (≤ ~8 PT, eine klare
Abnahme), eigener Zweig `work/<etappe>`, eigener Worktree. Routing: Sonnet baut (effort medium); **Opus (high) prüft** alles zu Signaturen, Schlüsseln, Inbox/SSRF, Medien/Upload,
Anmeldung/Rechte, Tor/18+, Sperren, Löschen, Importer, Backups, Upstream-Merges; Haiku (low): Hilfe, Texte, Übersetzung, Quellenrecherche, THIRD-PARTY-Pflege. Grenze 6 Sonnet / 4 Haiku / 2 Opus.

| Etappe | Inhalt / Lieferung | Abhängig von | Parallel zu | Aufwand | Abnahme | Routing |
|---|---|---|---|---|---|---|
| **B0 Bestandsaufnahme** | nur lesende Zählungen auf Mastodon (PostgreSQL) und GhostPictures (MariaDB): `id_scheme` 0/1, `keypairs` nach Typ/Fragment, Zitate, Sammlungen, Umfragen, Listen, Filter, Beitragslänge, Videos, Stories, Konten je GhostID, Namenskonflikte Mastodon ↔ Pixelfed; Laravel-Version im Tag v0.15.2 – keine Inhalte | – | E0, E1a | 0,5 | Zahlen in `docs/bestand.md` (nur Zahlen) | **Lead** auf dem Server |
| **E0 Fork-Fundament** | Pixelfed-Basis-Commit mit Historie einbinden (`upstream`-Remote), `REUSE.toml` + Manifest + `check-provenance.php` + `reuse lint`, `THIRD-PARTY.md` aus `composer.lock`, Branding ersetzen (Name/Logo GhostSozials, keine Pixelfed-Bilder in der Oberfläche), US-Integrationen aus (Expo, Pusher, Resend, Mailgun, S3), Video/Stories/Geo aus, Konfiguration aus `/etc/ghostnode`, CI (Suite SQLite + MariaDB) | B0 (Basis-Commit) | E1a | 4–6 | Upstream-Suite grün auf SQLite + MariaDB; Provenance + `reuse lint` grün; keine US-Dienste im Standard (Test der Konfiguration) | Sonnet; **Opus prüft** (Lizenz, US-Regel); Haiku THIRD-PARTY |
| **E1a Webseite: sozapi** (Webseiten-Repo) | `inc/modules/sozapi.php` + `sozapi.php`, Recht `social.access`, OIDC-Dienst-App `ghostsozials`, `user.changed`/`state.changed`-Sender; **gemeinsame Testvektoren** (HMAC, Antwort-Bindung) | Vertrag §8 | E0 | 3–4 | Webseiten-Suite SQLite + MySQL grün; Testvektoren grün | Sonnet; **Opus Pflicht** |
| **E1b GhostID + Webseiten-API** | nur GhostID (Registrierung/Passwort/lokale 2FA aus), PKCE/state/nonce prüfen, `/siteapi`-Empfänger, Client, Middleware `gate_check`/`perm_check`, Audit-Job, Panik/Wartung, Rollen-Cache, Fail-closed inkl. 5-min-Schreibgrenze, Sitzungen bei `user.changed` beenden | E0, E1a (Testvektoren) | E2a, E2b, E4, E5 | 4–5 | Anmeldung nur mit GhostID; Bann/Rolle wirkt ≤ 30 s; Panik/Wartung wirkt; Webseite weg = Tor zu, Schreiben nach 5 min zu (Test) | Sonnet; **Opus Pflicht** |
| **E2a Föderation härten** | Durchsicht + Härtung der Pixelfed-Föderation nach 5a.1–5a.4: Signaturen (cavage, RFC 9421 rein), keyId↔Actor, Zeitfenster, Inbox-Grenzen, „nie ungeprüft verarbeiten“, Netzwächter als HTTP-Middleware, Abruf „Nur Folgende“ nur berechtigt | E0 | E1b, E2b, E4, E5 | 4–5 | Fehlerfall-, SSRF/DNS-Rebinding- und Lecktests grün | Sonnet; **Opus Pflicht** |
| **E2b Medien + Schlüssel** | Upload-Härtung (5a.6), Medien-Proxy (5a.5), `ghost_profile_keys` + Verschlüsselung (5a.7), Web-Push Opt-in (5a.9) | E0 | E1b, E2a, E4, E5 | 3–4 | EXIF/GPS weg, 40-MP-Grenze, kein SVG, kein offener Proxy; Schlüssel nie im Klartext/Log | Sonnet; **Opus Pflicht** |
| **E3 Mastodon-Identität + Alt-Domain** | Mastodon-URL-Schemata (`/users/…/statuses/…`, `/ap/users/…`, `/@name/<id>`, `/contexts`, `/actor`, `followers_synchronization`), mehrere Schlüssel je Actor, Host-bewusste URL-Erzeugung, Alt-Domain-Modus (Abschnitt 11a), `Move`/`alsoKnownAs` | E2a, B0 | E4, E5 | 4–5 | Actor/Beitrag gleicht Mastodon-v5- und Pixelfed-Fixture byte-genau in URIs/keyId; Alt-Domain liefert `movedTo` | Sonnet; **Opus Pflicht** |
| **E4 Mikroblog-Lücken (Mastodon-Port)** | Lückenanalyse Pixelfed ↔ Mastodon (`docs/luecken.md`), dann Port: reine Text-Beiträge, CW, 4 Sichtbarkeiten wie Mastodon, Antworten/Threads, Bearbeitung, Listen („Eigene Feeds“), Filter, abonnierte Hashtags, Beitragslänge aus B0, Anzeige von Umfragen/Zitaten | E0, B0 | E2a, E2b, E3, E5 | 6–8 | Lecktest „Folgende/Direkt nie öffentlich“; Fixture-Rundlauf Mastodon-Objekte; Provenance grün | Sonnet; Opus prüft Sichtbarkeit + Lizenz-Stichprobe |
| **E5 Oberfläche** | Abschnitt 6a: Aufbau wie Mastodon, volle Breite, 4-Spalten-Raster, GhostNode-Design, Theme „Warm“, CSP ohne Inline-Skripte, i18n de/en/fr/ja | E0 (Endabgleich nach E4) | E1b–E4 | 6–8 | Bildschirmfotos 1400/390 px, Raster ohne Lücken/Überlappung, a11y-Prüfung, kein Mastodon-Asset | Sonnet; Haiku i18n/Hilfe |
| **E6a Moderation** | Pixelfed-Admin an Webseiten-Rechte/Audit binden, Server-Stufen inkl. Sperrliste, Meldungen rein/raus, Filter/Autospam, Recht `federation.moderate` (nur mit `twofa_ok`) | E1b, E2a | E5, E7 | 4–5 | gesperrter Host: 0 Zustellung/0 Objekte; Meldung ohne Namen; alles im Audit | Sonnet; **Opus Pflicht** (high) |
| **E6b 18+-Einhängepunkte** | Abschnitt 9: Markierung + Meldegrund, Stufe `adult`, `gate_check`-Anbindung, Not-Aus, `internal_peers`-Haken (leer) | E1b, E6a | E7, E10a | 3–4 | Lecktests Tor (HTML, Suche, Feed, OG, API, Föderation); Panik = keine Ausgabe | Sonnet; **Opus Pflicht** (high) |
| **E7 Betrieb** | Root-Script-Rolle (Abschnitt 16), Backup-Hook, Horizon/Valkey, Update/Remove, `check`, Prozess-Rechte (5a.8), Logrotation | E0 | ab E1 alle | 5–6 | Mock-Test `server_root_test.sh` grün; Probe-Install auf Staging; Backup+Restore getestet | Sonnet; **Opus Pflicht** |
| **E8a Mastodon-Importer** | Abschnitt 11: nur lesen, Schlüssel-Export im Container, `id_scheme`, Aktivitäts-IDs, Medien + alte `/system/…`-Pfade, Tombstones, Ausschlussliste, Trockenlauf, Delta – Ziel Pixelfed-Schema + `ghost_*` | B0, E2b, E3, E4 | E6, E10a | 6–8 | Trockenlauf-Bericht ohne Fehler auf Fixture-Abzug; Schlüssel-/URL-Gleichheit 100 % | Sonnet; **Opus Pflicht** (high) |
| **E8b Mastodon-Cutover-Probe** | Staging ohne Zustellung, Generalprobe (inkl. `Undo` mit alter ID), Schreibsperre-Modus, Rollback-Skript, Ankündigungstexte | E8a, E7, E6a | E9a, E10b, E11 | 3–4 | Generalprobe grün; Rollback geprobt | Sonnet; **Opus Pflicht** (high); Haiku Ankündigung |
| **E9a GhostPictures-Übernahme** | Abschnitt 11a: gleiches Schema → Zeilen übernehmen, Schlüssel verschlüsseln, Zuordnung je GhostID, Alt-Domain-Markierung, Trockenlauf, Delta | E3, E8a | E8b, E10b | 3–4 | Trockenlauf-Bericht; alte `/p/<name>/<id>` und `/c/<id>` liefern | Sonnet; **Opus Pflicht** (high) |
| **E9b Alt-Domain + Move** | `pixel.<domain>` im Alt-Domain-Modus, `alsoKnownAs`, gestaffeltes `Move`, Staging/Generalprobe | E9a | E11, E12 | 3–4 | Follower ziehen bei Testinstanz um; Alt-Actor zeigt `movedTo` | Sonnet; **Opus Pflicht** (high) |
| **E10a Clubs/Events** | `club.*` API, Group-Actors (FEP-1b12), Club-Events, Verlinkung GhostProfile | E1b, E2a | E8a, E8b | 5–6 | Club-Beitrag bei fremdem Abonnenten (Mock + Testinstanz); nie Mitglieder/Nicht-Gelistetes im Ausgang | Sonnet; Opus prüft; Webseiten-Teil im Webseiten-Repo |
| **E10b Webseite-Rückbau + Community** | Rückbau Webseite-AP 9.2 mit `Move` + Alt-Antwort 12 Monate, `community.php` zeigt/verlinkt GhostSocials, optional Archiv der alten `comm_posts` (nicht föderiert) | E10a, E3 | E8b, E9a | 3–4 | Move zieht Follower (Testinstanz); Alt-Antwort liefert `movedTo` | Sonnet; Opus prüft; Webseiten-Teil im Webseiten-Repo |
| **E11 Client-API (Tusky/Ivory)** | Pixelfeds Mastodon-Client-API (≈ 80 Routen v1/v2, Passport) gegen Tusky/Ivory-Erwartungen prüfen, Lücken schließen (Text-Beiträge, Listen, Filter, Sichtbarkeiten), App-Anmeldung über GhostID | E1b, E4 | E8b, E9b | 3–5 | Mock-Client-Tests der Kern-Abläufe (Anmelden, Timeline, Posten, Antworten, Benachrichtigungen) | Sonnet; **Opus Pflicht** (OAuth) |
| **E12 Abschluss** | Lasttest, Datenschutz-/Hilfe-Texte, i18n-Durchgang, Barrierefreiheits-Durchgang, README/Changelog, Quellenseite „GhostSocials“ (`docs/third-party.json`), Freigabe für den Umzug | E5, E6b, E8b, E9b, E10b, E11 | – | 5–7 | Ziele Abschn. 15; alle Etappen abgenommen; THIRD-PARTY vollständig | Haiku Texte/Übersetzung, Sonnet Lasttest, Opus Gesamtprüfung Sicherheit |
| **Cutover 1: Mastodon** (Besitzerin entscheidet) | Abschnitt 11, Schritte 5–7; danach Webseite-`Move` (E10b) einschalten | E12 | – | 1 + 2 h Beobachtung | Zustellungsquote ≥ 95 % nach 2 h; keine Schlüsselfehler | Lead (Opus berät) |
| **Cutover 2: GhostPictures** (Besitzerin entscheidet) | Abschnitt 11a, Schritte 5–6, frühestens 1 Woche nach stabilem Cutover 1 | Cutover 1 | – | 1 + Move-Staffel | Alt-Domain antwortet; ≥ 95 % `Move` zugestellt | Lead (Opus berät) |
| **Laufend: Upstream-Merge** | je Pixelfed-Release Zweig `work/upstream-<tag>` | E0 | – | 1–2 je Release | Suite + Lecktests grün, `upstream-patches.md` aktuell | Sonnet; **Opus Pflicht** |

**Summe:** B0–E12 ca. **78–103 Personentage** (**unsicher**, ±40 %; vorher ohne Framework 115–147) – mit bis zu 6 parallelen Sonnet-Helfern etwa **5–7 Wochen** Kalenderzeit; Engpass sind die
Opus-Prüfungen (höchstens 2 gleichzeitig, 15 Etappen mit Prüfpflicht) und die Tests des Leads. Dazu laufend 1–2 PT je Pixelfed-Release.
**Kritischer Pfad:** B0 → E0 → E2a → E3 → E8a (braucht auch E2b, E4) → E8b → E12 → Cutover 1 → Cutover 2.
**Startwelle:** B0 (Lead) + E0 + E1a; nach E0 parallel **E1b, E2a, E2b, E4, E5, E7** (6 Sonnet); danach E3, E6a/E6b, E10a; dann E8a, E9a, E10b, E11.
Der Webseiten-Teil (`sozapi.php`, Recht `social.access`, OIDC-Dienst-App, Rückbau 9.2, Clubs, gesonderte Quellenseite) wird im Webseiten-Repo als eigene Zweige gebaut und vom Lead gemerged.

---

## 18. Risiken

1. **Aufwand/Umfang:** größtes Einzelprojekt; Gegenmittel: Fork-Basis, Etappen einzeln nutzbar, Mastodon und GhostPictures laufen bis zu ihrem Cutover unverändert.
2. **Kompatibilität** der Föderation (jede Software deutet ActivityPub anders): Fixtures je Software, Tests mit eigenen Instanzen, „unbekannt = verwerfen“.
3. **Identitätsübernahme:** Schlüssel-/ID-/URL-Fehler beim Cutover = fremde Server lehnen ab oder sehen neue Konten; Gegenmittel B0 früh, Generalprobe, Rollback in 24 h, Opus-Prüfung.
4. **Merge-Last des Forks:** Pixelfed ändert sich schnell (vor 1.0); Gegenmittel Patch-Disziplin (Abschnitt 2), eigener Code in `app/Ghost/**`, Merge je Release mit Opus-Prüfung. Fällt Pixelfed als Upstream aus,
   bleibt der Fork lauffähig (AGPL), Sicherheitskorrekturen dann selbst.
5. **Qualität der übernommenen Pixelfed-Föderation:** Pixelfed hatte öffentlich gewordene Sichtbarkeitsfehler (2025, Beiträge „Nur Folgende“ – Einzelheiten **unsicher**); Gegenmittel E2a als
   Pflicht-Durchsicht vor jeder Föderation nach außen, Lecktests.
6. **Kopplung an `APP_URL`:** Pixelfed erzeugt URIs an vielen Stellen aus einer einzigen Adresse (`config('app.url')`, > 200 Dateien mit `url(`) – Mastodon-Schemata und Alt-Domain brauchen eine
   Host-bewusste URI-Erzeugung; Aufwand in E3 **unsicher** (Rückfall: Alt-Domain als schlanke eigene Controller-Gruppe nur für Altbestand).
7. **Verlust von Apps** nach dem Umzug: gering, weil Pixelfed die Client-API großteils mitbringt (E11); App-Anmeldungen müssen neu gemacht werden (Tokens werden nicht übernommen).
8. **Nicht gekennzeichnete 18+-Inhalte von außen:** Sperrstufen, Meldungen, Autospam/AutoMod, Medien erst nach Klick bei unbekannten Hosts; Restrisiko bleibt.
9. **Last/Missbrauch:** Inbox-Fluten, Spam: Einreihen, Budgets, Rate-Limits, Host-Zustand.
10. **Rechtliches** (DSA-Pflichten für Hosting, Impressum, Meldewege): **unsicher**, vor Cutover klären.
11. **Lizenz-Fehler:** `check-provenance.php` + `reuse lint`, Opus-Lizenzprüfung vor Merge jeder Portierung.
12. **Valkey-Abhängigkeit:** zusätzlicher Dienst je Instanz (wie GhostPictures); Ausfall = Warteschlange steht; `ghostnode check` meldet es.

---

## 19. Offene Fragen an die Besitzerin (mit Empfehlung)

**Entschieden am 20.12.2026** (Abschnitte 2–17 beschreiben Option L; gilt bis zur Antwort auf Frage 0)**:** 1 Ersatz an Ort und Stelle auf `social.<domain>` = **ja** · 3 Community-Mikroblog geht auf = **ja** · 4 Webseiten-Föderation 9.2 mit `Move` ablösen = **ja** ·
5 Framework = **Laravel** (Empfehlung des Plans: Pixelfed-Fork als Basis, Abschnitt 2) · 6 V1 = **Text + Bilder (≤ 10), keine Videos**, Länge wie jetzt ·
2 (Lead, ohne Einwand) Cutover nicht von den Apps abhängig machen, Ankündigung ≥ 30 Tage; weil Pixelfed die Client-API großteils mitbringt, liegt E11 **vor** dem Cutover – wird sie nicht
rechtzeitig fertig, findet der Cutover trotzdem statt. · Oberfläche: Aufbau wie Mastodon, volle Breite, eigenes Design (Abschnitt 6a). · GhostStrip nicht Teil der Fusion.

**Noch offen:**
0. **Ruby oder Laravel (neu, wichtigste Frage):** GhostSocials als Ausbau unseres **Mastodon-Forks (Ruby, Option R)** statt Pixelfed-Fork in Laravel (Option L)? **Empfehlung: R**
   (kein Mastodon-Umzug, Apps und Föderation sofort, ≈ ⅓ weniger Aufwand; Vergleich Abschnitt 2b). Bei R entfallen die Fragen 7 und 8 bzw. werden kleiner (Namen bleiben auf Mastodon), Frage 9 betrifft dann den Archiv-Import.
7. **Fork-Basis bestätigen:** GhostSocials startet als **Fork von Pixelfed** (Tag v0.15.2, wie GhostPictures) statt als neue Laravel-App? **Empfehlung: ja** (≈ 25 PT weniger, GhostPictures-Umzug
   fast 1 : 1, Apps großteils sofort); Preis: Pixelfed-Updates regelmäßig einmergen, Valkey bleibt.
8. **Namenskonflikte bei der Fusion:** Hat dieselbe GhostID auf Mastodon und Pixelfed **verschiedene** Namen, behält das Konto den **Mastodon-Namen** (Hauptdomain), der Pixelfed-Name wird
   Alt-Actor mit `Move`. Gehört derselbe Name auf beiden Seiten **verschiedenen** Personen, behält ihn die Mastodon-Person, die andere wählt beim ersten Anmelden einen neuen. **Empfehlung: ja.**
9. **Direktnachrichten aus GhostPictures** mit übernehmen (als „Direkt“-Beiträge der Person)? **Empfehlung: ja** (eigene Daten der Personen, gleicher Betreiber; Ankündigung nennt es).
10. **Backups verschlüsseln:** Das tägliche Backup enthält Datenbank **und** Schlüssel-Geheimnis zusammen; sollen die Backup-Dateien verschlüsselt werden (Schlüssel nicht auf dem Server)?
    **Empfehlung: ja** – betrifft das ganze `ghostnode-backup`, nicht nur GhostSocials (eigene kleine Aufgabe im Webseiten-Repo).

---

## 20. Unsicher (Zusammenfassung)

Aufwandsschätzung ±40 %; Laravel-Version im Tag v0.15.2; Aufwand Host-bewusste URIs im Pixelfed-Code (E3); Umfang der Pixelfed-Client-API gegenüber Tusky/Ivory; Anteil `id_scheme` 0/1 und
Schlüssel-Fragmente in der Mastodon-DB (B0); Zitate/Sammlungen/Umfragen in der Mastodon-DB; Verhalten fremder Server bei Schlüsseländerung (daher Schlüsselübernahme); Move-Unterstützung
je Software; RFC-9421-Verbreitung; Einzelheiten der Pixelfed-Sichtbarkeitsfehler 2025; ob `ghostnode-backup` schon verschlüsselt; Rechtliches (DSA); Event-Darstellung bei Mastodon;
Aufwand für die `community.php`-Anbindung.
