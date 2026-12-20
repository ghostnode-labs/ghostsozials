# GhostSocials (neu) – Plan

Stand: 20.12.2026 · Status: **nur Plan, nichts gebaut** · Auftrag der Besitzerin vom 20.12.2026 · Repo `ghostnode-labs/ghostsozials`.
Markierung **„unsicher“** = nicht geprüft oder Schätzung mit großer Spanne – vor dem Bau nachsehen.
Grundlage Protokoll: `docs/ghostcommunity-activitypub-plan.md` der Webseite (Zweig `origin/backup/gc-activitypub`, Abschnitte 1–18.2);
dieser Plan übernimmt dessen Protokollteil und ersetzt dessen Weg A („GhostCommunity wird selbst AP-Server“) durch „GhostSocials ist der
eine AP-Server“. Der 18+-Teil steht nur im nicht öffentlichen Dokument; hier nur die Einhängepunkte (Abschnitt 9).

---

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

**Nicht-Ziele (V1):** Mastodon-Client-API für Apps (Tusky/Ivory – eigene Etappe E13, nach dem Umzug), Relays, Video/Audio-Hosting, Umfragen
erstellen, Zitate, Livestreaming, Stories, Direktnachrichten als eigenes Chatsystem (`direct` = Erwähnung wie bei Mastodon; GhostChat bleibt Chat).

---

## 2. Architekturentscheidungen (mit Begründung)

| Frage | Entscheidung | Begründung | Alternative (verworfen) |
|---|---|---|---|
| Sprache | **PHP 8.4** (Pixelfed verlangt `^8.4|^8.5`; auf dem Server läuft schon ein PHP-8.4-FPM-Pool für Pelican) | gleiche Sprache wie Webseite und Pixelfed → Pixelfed-Code lässt sich anpassen, Mastodon-Logik wird einmal von Ruby nach PHP übersetzt; Team kennt PHP | Ruby (Mastodon-Fork behalten): Doppelsystem, kein Gewinn |
| Framework | **keins** – eigener schlanker Kern (Router, DB-Schicht, Vorlagen, Warteschlange), Bibliotheken nur gezielt und gepinnt | Pixelfed hängt stark an Laravel (Eloquent, Horizon, Redis, Passport); Übernahme „halb halb“ heißt Logik portieren (Services, Validatoren, Builder), nicht das Gerüst. Ein Laravel-Fork würde 1 : 1 Pixelfed-Updates erzwingen und GhostID-/Tor-Logik an Fremdcode koppeln. Eigener Kern = kleiner, prüfbar, wie die Webseite | Laravel + Pixelfed-Fork: schnell am Anfang, dauerhaft Merge-Last, Redis/Horizon-Betrieb, Rechte-Hooks überall im Fremdcode |
| Datenbank | **MariaDB (Produktion) + SQLite (Entwicklung, Tests, Kleinstinstallation)** mit gemeinsamer SQL-Teilmenge, wie die Webseite | Regel der Webseite „SQLite und MySQL testen“; schnelle Tests ohne Dienst; MariaDB läuft schon auf dem Server (kein neues PostgreSQL/Valkey) | nur MariaDB (einfacher, aber langsame Tests); PostgreSQL (wie Mastodon, neuer Dienst) |
| Warteschlange | DB-Tabelle `jobs` + **Worker-Prozess** `ghostsozials-worker` (systemd, PHP-CLI, `curl_multi`, ≤ 8 parallel/≤ 2 je Host), MariaDB `SKIP LOCKED` (≥ 10.6, **unsicher**: Serverversion prüfen), SQLite: ein Worker | kein Redis/Sidekiq; ein Daemon statt Minuten-Cron (Föderation braucht Sekunden-Latenz); Rückfall: Cron-Aufruf `bin/worker.php --once` | Redis + Bibliothek: zusätzlicher Dienst |
| Cache | Datei/APCu + Tabelle `cache`; kein Redis | wenige tausend Konten, ein Server (Ziele Abschn. 15) | Valkey |
| Medien | lokal unter `storage/media`, Neukodierung (GD oder Imagick, EXIF weg), später optional Storage Box | Datensparsamkeit; Speicher-Anbieter der Webseite (Hetzner) | S3 (US-Cloud-Gefahr) |
| Oberfläche | serverseitig gerenderte Seiten + kleine Skripte (kein Single-Page-App-Zwang, keine Inline-Skripte), 4-Spalten-Raster, GhostNode-Look | Barrierefreiheit, CSP, kleiner Aufwand; Mastodon-React-Frontend wird **nicht** übernommen (Marke/Design/Umfang) | eigene React-App |
| Anmeldung | nur GhostID über OIDC der Webseite (Dienst-App `ghostsozials`, Recht `social.access`) | Regel der Besitzerin; kein Passwort im Dienst | – |
| Domain | Betrieb auf `social.<domain>` mit **derselben URL-Struktur wie Mastodon v5** – **beide** Schemata je Konto (`accounts.id_scheme`): alt `/users/<name>[/statuses/<id>]`, neu (Standard seit Mastodon 4.5) `/ap/users/<konto-id>[/statuses/<id>]`; dazu `/inbox`, `/actor`, `/@name`, `/@name/<id>`, `/contexts/<a>-<b>` | Umzug ohne Identitätswechsel (Abschnitt 11) | neue Struktur + Move für alle |

Nebenbedingungen: keine Cloud-Dienste von US-Anbietern; externe Bibliotheken nur mit geprüfter Lizenz, gepinnt, in `THIRD-PARTY.md`.

---

## 3. Module (Verzeichnisse siehe `CLAUDE.md`)

1. **Kern**: Konfiguration, Router, DB-Schicht + Migrationen, Vorlagen, i18n (de/en/fr/ja, `assets/i18n/*.tsv` wie die Webseite), Protokoll.
2. **Site**: OIDC-Client, signierte Webseiten-API (Client + Empfänger), `gate_check()`, `perm_check()`, Audit-Weitergabe.
3. **Konten/Actor**: lokale Konten, Schlüssel (RSA 2048, mehrere je Konto wie Mastodon `keypairs`, mit secretbox verschlüsselt), Actor-Dokument, WebFinger, NodeInfo, `host-meta`, Instanz-Actor.
4. **Signaturen**: cavage-12 rein/raus, RFC 9421 rein (bei `Signature-Input`), Digest, Wiederholungsschutz, Schlüsselwechsel.
5. **Netzwächter**: SSRF-Schutz (https, Port 443, öffentliche IP nach DNS festgenagelt, 10 s, 1 MB, ≤ 2 Weiterleitungen) – Vorbild eigene Webseite `netguard.php`.
6. **Inhalte**: Bereinigung (aus Webseite-E0), Linkify, Erwähnungen, Hashtags, Emoji-Anzeige fremder Server (nur Bild über Proxy), Inhaltswarnung.
7. **Medien**: Upload-Pipeline (≤ 10 Bilder, Alt-Text, Fokuspunkt, Blurhash, Größen, EXIF weg), Medien-Proxy (≤ 5 GB, 14 Tage).
8. **Beiträge/Sichtbarkeit**: Status-Modell, 4 Sichtbarkeiten (öffentlich, nicht gelistet, nur Folgende, Direkt), Antworten, Boosts, Favoriten, Lesezeichen, Bearbeitungsverlauf, Löschen mit Tombstone.
9. **Timelines**: Start, Lokal, Föderiert, Hashtag, Profil, Entdecken (Raster), Thread.
10. **Föderation raus/rein**: Zustellung (Shared Inbox, Parallelität, Host-Zustand), Inbox-Verarbeitung, Abruf, Folgen/Accept/Reject/Undo/Move/Flag/Block.
11. **Moderation**: Server-Stufen (`none|silence|suspend|reject_media|adult`), Meldungen, Filter, AutoMod-Wortlisten, Konto-Sperren, Audit, Recht `federation.moderate`.
12. **Fotos (Pixelfed-Teil)**: Foto-Beitrag, Profil-Raster, Sammlungen/Alben, Entdecken, Alt-Text-Erinnerung, Bildpipeline.
13. **Benachrichtigungen**: Liste, Filter, Web-Push (nur Opt-in mit US-Anbieter-Hinweis, Abschnitt 5a.9), E-Mail nie.
14. **Import/Export**: Mastodon-Importer, Konto-Export (Beiträge, Follower, Sperren), `Move`.
15. **Betrieb**: Root-Script-Modul, Backup-Hook, Update, Prüfung (`ghostnode check`), Metriken.

---

## 4. Datenmodell (additiv, SQLite + MariaDB)

Regeln wie in Plan Abschnitt 3 der Webseite: nur Ergänzen; eindeutige Schlüssel für lange URIs über `uri_h = sha256(uri)` (CHAR 64), URI als TEXT;
IDs als **Snowflake-artige 64-Bit-Zahlen im selben Aufbau wie Mastodon** (48 Bit Millisekunden `<< 16` | 16 Bit Folge/Zufall; Mastodon
`lib/mastodon/snowflake.rb`, nur Aufbau übernommen) – so liegen neue IDs zeitlich sortiert **hinter** den importierten, Kollision → eindeutiger Index + neuer Versuch.
Mastodon-IDs sind `bigint` (geprüft im Schema v5.0.4; Instanz-Actor hat die feste ID **−99**, also vorzeichenbehaftet speichern). IDs in JSON/JS immer als **Text** (> 2^53).

Kerntabellen (Auszug, Feldlisten im Bau-Auftrag der Etappe):
- `accounts` (lokal und fremd): `id`, `uri_h`, `uri`, `id_scheme` (0 = `/users/<name>`, 1 = `/ap/users/<id>`, je Konto fest), `username`, `domain` (NULL = lokal), `display`, `note`, `avatar`, `header`, `fields` JSON, `locked`, `bot`,
  `discoverable`, `indexable`, `moved_to`, `also_known_as` JSON, Zähler, `fetched_at`, `suspended`, `adult_mark` (Einhängepunkt).
- `account_keys` (wie Mastodon-`keypairs`, mehrere Schlüssel je Konto): `account_id`, `fragment` (lokal, z. B. `#main-key` oder `#rsa-<hex>` – **keyId = Actor-URI + Fragment**), `uri` (fremd),
  `type` (rsa/ed25519), `public_key`, `private_key_enc` (nur lokal, secretbox mit Schlüssel-Version), `revoked`, `expires_at`.
- `local_users`: `account_id`, `gid_sub` (GhostID-Nummer, eindeutig), `locale`, `role_cache`, `perm_cache_at`, `settings` JSON.
- `statuses`: `id`, `uri_h`, `uri`, `account_id`, `type` (note/photo), `text`, `html`, `summary` (CW), `sensitive`, `lang`, `visibility` (0 public, 1 unlisted, 2 followers, 3 direct),
  `reply_to_id`, `reply_to_account`, `conversation_id`, `boost_of_id`, `adult_mark` (Einhängepunkt), `edited_at`, `created_at`, `deleted_at`, `local`.
- `status_edits`, `media` (`id`, `status_id`, `ord` 0–9, `path`, `mime`, `w`, `h`, `alt`, `focus`, `blurhash`, `remote_url`), `mentions`, `tags` + `status_tags`.
- `follows`, `follow_requests`, `blocks`, `mutes`, `favourites`, `bookmarks`, `notifications`, `filters`, `lists` (optional E8), `collections` + `collection_items` (Alben).
  `follows`, `follow_requests`, `blocks` und `favourites` führen die **Aktivitäts-ID** (`uri`) – beim Import aus Mastodon übernommen, weil ein späteres `Undo` die alte ID nennen muss.
- `deliveries` (`jobs`): Ziel-Inbox, Körper, Priorität (Delete zuerst), Versuche, nächster Versuch.
- `inbox_queue`, `seen_activities` (7 Tage), `hosts` (Stufe, Software, Fehlerzähler, `dead_since`, Notiz), `reports`, `audit` (lokal; Kopie an Webseite), `tombstones`, `media_cache`, `cache`, `settings`.
- Übernahme aus Webseite-E0 (`ap_objects`, `ap_hosts`, `ap_follows`, `ap_inq`, `ap_notif`, `ap_interact`, `ap_reports_out`, `ap_media_cache`, `ap_groups`, `ap_tombstones`): **Entwurf übernehmen, Namen/Spalten an das neue Modell anpassen** (eigene Tabellen `statuses` statt Zwischenspeicher `ap_objects`, weil GhostSocials fremde Beiträge als eigene Zeilen führt, die nach 60 Tagen ohne Interaktion bereinigt werden).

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
6. **Gruppen und Events** (FEP-1b12, `Event`) liefert GhostSocials für die Clubs der Webseite (Abschnitt 10, Etappe E11).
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
6. **Uploads:** Größe vor dem Dekodieren prüfen (`getimagesize`, ≤ 40 Megapixel gegen Pixelbomben), GD bevorzugt; bei Imagick nur mit `policy.xml` (Formate JPEG/PNG/WebP/GIF, Speicher-/Zeitgrenzen);
   Dateiname nie vom Nutzer, Speicherpfad außerhalb von `public/`.
7. **Schlüsselablage:** private Schlüssel nur `account_keys.private_key_enc` (libsodium secretbox, Schlüssel-Version vorn); Hauptschlüssel `GHOSTSOZIALS_KEY_SECRET` nur in
   `/etc/ghostnode/ghostsozials.env`; nie in Logs, Ausnahmen, Exporten oder Admin-HTML (Test „Schlüssel nie in Logs“).
8. **Prozesse:** Code gehört root (nur lesbar), FPM-Pool und Worker laufen als Systembenutzer `ghostsozials` mit Schreibrecht nur auf `storage/` und `cache/`; der Importer liest PostgreSQL
   mit einer eigenen **nur-lesen**-Rolle.
9. **Web-Push:** Zustellung läuft über den Push-Dienst des Browsers (Google, Apple, Mozilla = US-Anbieter) → **aus per Standard**, Einschalten nur durch die Person mit CLOUD-Act-Hinweis
   (Regel der Webseite); Inhalt Ende-zu-Ende verschlüsselt (RFC 8291), nur „neue Benachrichtigung“ ohne Text.

---

## 6. Fotofunktionen (Pixelfed-Teil)

| Funktion | Umsetzung | Quelle |
|---|---|---|
| Foto-Beitrag, ≤ 10 Bilder | Upload-Pipeline (je Bild ≤ 10 MB Quelle, JPEG/PNG/WebP, GIF nur Standbild; neu kodiert, EXIF/GPS entfernt; Größen 2 560 px / 1 080 px / 400 px; Blurhash), Reihenfolge ändern, je Bild Alt-Text (Pflichthinweis, nicht Pflicht), Fokuspunkt | Pixelfed `app/Services/MediaPathService`, `app/Util/Media/*` (Anpassung, **unsicher** welche Teile ohne Laravel nutzbar); Bildneukodierung eigener Code |
| Profil-Raster | 3-Spalten-Raster der Foto-Beiträge im Profil + Registerkarten „Beiträge / Fotos / Antworten / Alben“ | eigen (Idee Pixelfed) |
| Sammlungen/Alben | benannte Sammlung eigener Foto-Beiträge, öffentlich/nicht gelistet/privat, Titelbild, Reihenfolge; föderiert als `featured`-ähnliche Collection (nur öffentliche) | Pixelfed `CollectionService`, `FeaturedCollectionService` (Anpassung) |
| Entdecken-Raster | Raster aus öffentlichen Foto-Beiträgen (lokal + bekannt fremd), Filter Sprache/Tag, ohne Algorithmus-Tracking; Moderation: Sperren/Stufen gelten | Pixelfed `DiscoverService`, `DiscoverController` (Logik nachbauen, **unsicher**) |
| Alt-Text | Erinnerung vor dem Senden, fehlender Alt-Text sichtbar markiert, Meldung „Beschreibung fehlt“ | eigen |
| Sichtbarkeit/CW | wie Mikroblog | – |
| Hashtags/Orte | Hashtags ja; Orte (Geo) **nein** (Datenschutz) | – |
| Filter/Effekte, Stories, Videos | **nicht** in V1 | – |

---

## 7. Mastodon-Anteil (Ruby → PHP)

Zu portierende Logik (Referenz: **Upstream-Tag v5.0.4 = Commit `ba8e15a133`** – der Fork-Stand `3a7570e946` enthält 18 GhostNode-Commits und ist nicht die Quelle; jeweils mit Kopfzeile, Abschnitt 12):
`app/lib/activitypub/{activity/*,parser/*,serializer,tag_manager}` (`linked_data_signature` **nicht** in V1: weitergeleitete Objekte werden stattdessen beim Ursprung neu abgerufen – kein JSON-LD-Kanonisieren als Angriffsfläche), `app/services/activitypub/{process_account,process_activity,fetch_remote_*,
synchronize_followers,prepare_followers_synchronization}`, `app/lib/{text_formatter,status_cache_hydrator(Idee),feed_manager (Idee, Fan-out-on-read in PHP)}`,
`app/validators/{status_length,status_pin,...}`, `app/models/concerns` (Sichtbarkeits-Regeln, `account_interactions`), `app/policies`, `app/lib/webfinger*`,
`app/lib/request` (Signieren). **Nicht** portiert: React-Frontend, SCSS/Design, Maskottchen/Logos/Emoji-Sets, Sidekiq, Streaming-Server (Eigenbau über SSE/`nexus-live`, später).
Mit „(Idee)“ markiert = nur gelesen, eigener Entwurf. Lizenz: **AGPL-3.0-or-later** (README „either version 3 … or any later version“, `package.json`) → in einem
AGPL-3.0-only-Gesamtwerk zulässig (Wahl der Version 3); portierte Dateien behalten im Kopf `AGPL-3.0-or-later`.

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
| `club.list` / `club.events` (E11) | öffentliche, gelistete Clubs/Events zum Föderieren (nie Mitgliederlisten, nie 18+) | JSON |

**Webseite → GhostSocials** (`POST /siteapi`):
| act | Zweck |
|---|---|
| `user.changed` (`sub`, Feld) | Rolle, Name, Bann, Löschung → Sitzungen sofort beenden; Bann/Löschung → Föderation (Delete Actor) anstoßen |
| `state.changed` | Panik/Not-Aus/Wartung/Stufe geändert → Caches leeren, Zustellung ggf. anhalten |
| `club.sync` (E11) | Club angelegt/geändert/entfernt → Group-Actor und Events aktualisieren |
| `ping` | Gesundheitsprüfung |

Regeln: **fail closed** – antwortet die Webseite nicht innerhalb 2 s, gilt „nicht erlaubt“ für Tor, Moderation und Admin, und `state.get` gilt als „Panik an / 18+ aus“
(Lesen öffentlicher Seiten bleibt möglich). **Schreiben** (Beitrag, Folgen, Hochladen) braucht einen `user.get`-Stand ≤ 5 min; älter → nur Lesen, bis die Webseite wieder antwortet
(sonst könnte ein gebanntes Konto bei Webseiten-Ausfall weiter posten). Caches kurz (Rollen 30 s, Tor 15 s, Zustand 5 s); Rechte werden nie dauerhaft lokal gespeichert;
`audit.write` bei Ausfall → lokale Warteschlange, nachgeliefert, nie verworfen; die Webseite vergibt nie über diese API Verified 18+. Moderations-/Admin-Rechte wirken nur mit
`twofa_ok` (Regel der Webseite: Zentrale-Rechte nur mit 2FA); RootAdmin/Besitzerin-Regeln der Webseite gelten unverändert, weil `perms[]` von dort kommt.
Anmeldung: OIDC Authorization Code **mit PKCE S256, `state` und `nonce`** (`oidc_service_client('ghostsozials', …, perm 'social.access')`, Weiterleitung exakt
`https://social.<domain>/auth/oidc/callback`); `id_token` geprüft: nur RS256, Schlüssel aus JWKS der Webseite (`kid`), `iss` exakt, `aud` = Client-ID, `exp`/`iat`, `nonce`.
Sitzung serverseitig (Tabelle), Cookie `__Host-`, `Secure`, `HttpOnly`, `SameSite=Lax`, neue Sitzungs-ID nach Login; **CSRF-Marke + `Origin`-Prüfung auf jedem ändernden Aufruf**.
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
3. **Clubs und Events** bleiben in der Webseite (Verwaltung, Mitglieder, Rechte). GhostSocials veröffentlicht öffentliche, gelistete Clubs als **Group-Actors** und Events als `Event` über die Webseiten-API `club.*` (Etappe E11) – nie Mitglieder, nie 18+. Die Club-Leitung schaltet „im Fediverse“ in der Webseite.
4. **Mikroblog der Webseite** (`comm_posts` in `community.php`): **entschieden** – der öffentliche Beitragsstrom wandert nach GhostSocials (Fusion); `community.php` zeigt Links/einen eingebetteten Strom (signierte Lese-API oder Link, **unsicher**: Aufwand) und behält Profile, Clubs, Events, Chat. Alte `comm_posts` werden **nicht** föderiert migriert (Frage 3 wie empfohlen); auf Wunsch später ein Archiv-Import als lokale, nicht föderierte Beiträge (eigene kleine Aufgabe in E11).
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
Umfragen, Listen, Filter – das Ergebnis legt das Router-Schema in E0/E2 fest, nicht erst in E10.
**Nicht übernommen (Datensparsamkeit):** Passwort-Hashes, OTP-/WebAuthn-Daten, Sitzungen, OAuth-Tokens/-Apps, Web-Push-Abos, IP-Adressen (`users.*_ip`, `login_activities`,
`session_activations`, `ip_blocks`), E-Mail-Adressen (gehören zur GhostID), Admin-Notizen nur nach Entscheidung.

**Schritte:**
1. **Vorbereitung** (vor E10): Bestandsaufnahme (Anzahl Konten, Beiträge, Medien-GB, Follower-Hosts, benutzte Funktionen: Listen, Umfragen, Filter, Boosts), Abzug der Mastodon-Tabellen auf Testserver, Ankündigung an alle Konten (≥ 30 Tage), Hinweis auf Verlust von Apps bis E13 (wenn Frage 2 so entschieden).
2. **Importer** `ghostnode ghostsozials import-mastodon` (Lesezugriff auf PostgreSQL über `pdo_pgsql` mit eigener nur-lesen-Rolle; Schlüssel über den Container-Export aus (a)): `accounts`/`users` (GhostID über `identities`/OIDC-`sub`, `id_scheme`, `keypairs`, Profil, Felder), `statuses` (+ `media_attachments`, `mentions`, `tags`, `status_edits`, `polls` nur Anzeige), `follows`, `follow_requests`, `blocks`, `mutes`, `favourites`, `bookmarks`, `account_domain_blocks`, `domain_blocks` (→ `hosts`-Stufen), `custom_filters`, Fremdkonten als Referenz; Medien aus Paperclip-/Pfaden kopieren und neu kodieren. **Trockenlauf** mit Bericht (Zahlen, Fehler, nicht übertragbare Teile), idempotent, wiederholbar (Delta-Lauf).
3. **Staging**: GhostSocials auf eigener Test-Subdomain **auf demselben Server** mit Kopie des Abzugs, **Föderation hart aus** (Worker ohne Zustellung + Netzsperre nach außen – die Kopie enthält die echten
   privaten Schlüssel; eine einzige Zustellung von dort wäre nicht rückholbar), Zugriff nur Lead/Besitzerin, Kopie samt Schlüsseln nach der Probe löschen (personenbezogene Daten).
   Prüfung: Stichproben von Konten/Beiträgen/Medien, Schlüssel-Gleichheit (öffentlicher Teil je keyId), URL-Gleichheit, Leistungsmessung.
4. **Generalprobe** mit Test-Konto auf eigener Gegenstelle (Mock + eigene Testinstanz, Namensauflösung der echten Domain nur dort per Hosts-Eintrag auf die Staging-Instanz): Follow, Antwort, Boost, Unfollow (`Undo` mit alter ID), Löschen über die übernommenen URLs.
5. **Cutover-Fenster**: `ghostnode backup`; Mastodon auf Wartung/nur lesen (nginx 503 mit `Retry-After` für Schreibwege **und** Inbox – fremde Server stellen später erneut zu); Sidekiq-Zustellwarteschlange
   **abarbeiten lassen** bis leer (nicht löschen), dann stoppen; Delta-Import; nginx `social.<domain>` auf GhostSocials umstellen; Federation einschalten; Beobachtung (Zustellungen, Fehlerquote, Inbox-Verkehr) 2 h.
6. **Nach dem Umzug**: Mastodon-Container gestoppt, **Daten 30 Tage unverändert aufbewahrt** (Backup bleibt; mit der 14-Tage-Rotation liegen sie also bis zu 44 Tage vor), danach Rolle `social` stilllegen
   (`ghostnode mastodon remove` behält Daten laut bestehender Regel); `/@name/<id>` und `/@name` bleiben **echte Seiten** (das ist die `url` jedes Beitrags im Fediverse); nur `/web/…`, `/api/…`,
   `/settings/…`, `/auth/…` → Hinweisseite (bis E13).
7. **Rückfall (Rollback)**: innerhalb der ersten 24 h: nginx zurück auf Mastodon, Mastodon-Daten unverändert → Beiträge, die in der Zwischenzeit nur in GhostSocials entstanden, gehen per Export (Outbox-JSON) und Wiedereinspielung **nicht automatisch** zurück (Bekanntgabe vorher). Danach nur Vorwärtskorrektur. Importer ändert Mastodon nie.
   Grenzen ehrlich: bereits gesendete `Delete`/`Undo`/`Accept` sind draußen nicht rückholbar, in GhostSocials angenommene Follows fehlen in Mastodon, Inbox-Eingänge dieser Zeit fehlen dort ebenfalls.
   **Empfehlung:** die ersten 2 h (Beobachtung) als **Schreibsperre** für lokale Konten fahren (Lesen + Inbox an) – dann ist der Rückfall in dieser Zeit fast verlustfrei; Inbox-Rohdaten dieser Zeit
   werden aufgehoben (7 Tage), um sie bei Rückfall prüfen zu können.
8. **Ausnahmen**: Konten mit abweichendem Handle (Umbenennung) → `Move`; Konten ohne GhostID (Notzugang des Besitzers: Passwortanmeldung `/auth/sign_in` entfällt, Ersatz: GhostID-Anmeldung der Besitzerin); Mastodon-Funktionen ohne Gegenstück (Listen/Filter teils, Umfragen nur Anzeige – späte Stimmen fremder Server werden verworfen, **Zitate** und Mastodon-5-**Sammlungen** nur als Link/Anzeige, `quote_authorizations` bleiben abrufbar – **unsicher**, am Abzug zählen) in der Ankündigung nennen.

**Risiko:** Schlüssel-/ID-Übernahme ist der heikelste Teil (Opus-Prüfung, Sicherheit); Importer läuft nur mit Backup davor.
**Backups:** der Backup-Tar enthält DB-Dump (mit `private_key_enc`) **und** `/etc/ghostnode` (mit dem Hauptschlüssel) – die Verschlüsselung schützt also nicht gegen jemanden mit dem Backup.
Backups deshalb wie Geheimnisse behandeln (0600, nur root, Ablage nur eigener Server/Storage Box); ob `ghostnode-backup` verschlüsselt, prüft E9 (**unsicher**).
**Datenschutz:** gleicher Verantwortlicher, gleicher Zweck, neues System → Ankündigung ≥ 30 Tage, Datenschutzerklärung (Besitzerin) vor dem Cutover anpassen, Ausschlussliste oben.

---

## 11a. Umzug von GhostPictures (Pixelfed) – Fusion

**Ausgangslage:** Pixelfed v0.15.2 (Commit `b19607f1…`) auf `pixel.<domain>` (Webseiten-Modul `66-pixelfed.sh`), MariaDB (eigene DB), Valkey, Medien unter `/var/lib/ghostnode-pixelfed`;
Anmeldung per GhostID (Tabelle `user_oidc_mappings` = OIDC-`sub`, Recht `pixelfed.access`). Pixelfed-Adressen (geprüft im Klon, `routes/*.php`, `app/Models/{Profile,Status}.php`):
Actor `https://pixel.<domain>/users/<name>` (keyId `#main-key`), Profil-HTML `/<name>`, Beitrag `/p/<name>/<id>` (+ `/activity`), Sammlung `/c/<id>`, Shared Inbox `/f/inbox`,
Konto-Inbox `/users/<name>/inbox`, Instanz-Actor `/i/actor`, `followers_synchronization` vorhanden. Schlüssel liegen **unverschlüsselt** in `profiles.private_key` (bzw. Instanz-Actor-Tabelle).
IDs: Pixelfed-Snowflake mit **eigener Epoche** (`config/snowflake.php`, 10.02.2019) – passt nicht zum Mastodon-Aufbau.

**Was fremde Follows am Leben hält (Analyse):** Ein fremder Server kennt die Person als `@name@pixel.<domain>` (Actor-URI + Schlüssel). Drei Wege:
| Weg | Was bleibt | Was bricht | Bewertung |
|---|---|---|---|
| A **Alt-Domain-Modus + `Move`** (Empfehlung) | GhostSocials bedient `pixel.<domain>` als **zweite lokale Domain nur für Altbestand**: WebFinger, Actor (Schlüssel übernommen), alte Beitrags-/Sammlungs-URLs, Inboxen. Dann sendet jeder Alt-Actor ein `Move` auf das GhostSocials-Konto derselben GhostID (`alsoKnownAs` vorher gesetzt). Follower auf Mastodon/Misskey/Pixelfed-Servern mit Move-Unterstützung ziehen automatisch um; alte Beiträge bleiben unter ihren URIs abrufbar und gehören weiter dem Alt-Actor | Server ohne Move-Unterstützung: Follower bleiben am Alt-Actor (der Alt-Actor zeigt `movedTo`, neue Beiträge kommen dort nicht mehr an) | erfüllt „eine Identität je Person“, kein Bruch für die meisten Gegenstellen |
| B Alt-Domain dauerhaft als eigene Identität | alles | zwei Identitäten je Person, zwei Profile, Fusion nur in der Oberfläche | widerspricht dem Ziel |
| C nur Weiterleitung (301) + `Move` ohne laufenden Alt-Actor | nichts Verlässliches | `Move` muss vom Alt-Actor signiert und dessen Actor-Dokument mit `movedTo` abrufbar sein; ohne laufenden Actor scheitert die Prüfung beim Empfänger | nicht machbar |

**Schritte (Weg A):**
1. **Vorbereitung:** Bestandsaufnahme nur lesend (Konten, Beiträge, Medien-GB, Sammlungen, Stories, Videos, Follower-Hosts, Konten **ohne** GhostSocials-Gegenstück, Namenskonflikte).
2. **Importer** `ghostnode ghostsozials import-pixelfed` (nur lesen, eigene MariaDB-nur-lesen-Rolle): `users`/`profiles` (GhostID über `user_oidc_mappings`), Schlüssel (sofort mit secretbox
   verschlüsselt), `statuses` + `media` (Bilder neu kodiert; Videos nur, wenn Frage 6 es erlaubt, sonst Vorschaubild + Hinweis), `followers` (Pixelfed-Tabellen­namen am Klon prüfen), `likes`, `bookmarks`,
   `collections` + `collection_items`, `user_filters` (Stumm/Block), `instances` (Sperren → `hosts`-Stufen). Importierte Pixelfed-Beiträge bekommen **neue interne IDs** (Mastodon-Aufbau), ihre
   alte ID steht in `legacy_id` + `uri`; die Router-Tabelle `legacy_paths` bedient `/p/<name>/<alte-id>` und `/c/<id>`. Trockenlauf, idempotent, Delta.
3. **Zuordnung je Person:** gleiche GhostID mit GhostSocials-Konto → Pixelfed-Konto wird **Alt-Actor dieses Kontos** (Profilreiter „Fotos“ zeigt die alten Bilder mit); ohne GhostSocials-Konto →
   GhostSocials-Konto wird angelegt (Benutzername: Pixelfed-Name, bei Kollision Ausweichregel, Frage 7); Pixelfed-Konten ohne GhostID (Altbestand) → nur Archiv, kein `Move`.
4. **Staging/Generalprobe** wie Abschnitt 11 (Schritte 3–4), zusätzlich: `Move` an eigene Testinstanz, Follower ziehen um.
5. **Cutover** (erst **nach** dem Mastodon-Cutover, weil die Ziel-Konten auf `social.<domain>` existieren müssen): Pixelfed auf Wartung, Warteschlangen abarbeiten, Delta-Import, nginx
   `pixel.<domain>` → GhostSocials (Alt-Domain-Modus), Prüfung, dann `Move` **gestaffelt** (≤ 50 Konten/h, damit fremde Server nicht drosseln).
6. **Danach:** Alt-Domain-Modus bleibt **mindestens 12 Monate** (wie die Webseiten-Actors), danach nur noch WebFinger + Actor mit `movedTo` + 410; Pixelfed-Daten 30 Tage unverändert, dann
   Rolle stilllegen (`ghostnode pixelfed remove` behält Daten). Rückfall: in den ersten 24 h nginx zurück auf Pixelfed – **vor** dem ersten `Move`; nach `Move` nur Vorwärtskorrektur.
7. **Nicht übernommen:** Passwörter, 2FA, Sitzungen, OAuth-Tokens/-Apps, IPs, E-Mails, Stories (laufen ohnehin ab), Direktnachrichten (**unsicher**, Frage 8), Pixelfed-Gruppen (Beta).

**Technische Folge für den Kern (E0/E2):** „lokal“ heißt **Domain-Liste** (`social.<domain>` = Hauptdomain, `pixel.<domain>` = Alt-Domain nur für Altbestand/`Move`; die Webseiten-Actors
der Hauptdomain behält die Webseite selbst, Abschnitt 10.2); Router, WebFinger, Signaturen und Tag-Manager arbeiten von Anfang an mit dem Host der Anfrage. Neue Konten nur auf der Hauptdomain.

---

## 12. Lizenzanalyse und Kennzeichnung

| | Mastodon | Pixelfed | GhostSocials |
|---|---|---|---|
| Lizenz (geprüft in den Klonen 20.12.2026) | AGPL-3.0 (`LICENSE`), `package.json`: AGPL-3.0-or-later | AGPL-3.0 (`LICENSE`), `composer.json`: AGPL-3.0-only | **AGPL-3.0-only** |
| Stand | v5.0.4 (Fork `ghostnode-labs/mastodon`, Basis 3a7570e946) | Zweig nach v0.15.0, Commit 665d9f9cc4 (Fork `ghostnode-labs/pixelfed`) | – |
| Kompatibilität | gleiche Lizenzfamilie (AGPL-3.0); „or later“ erlaubt die Wahl 3.0 → mit AGPL-3.0-only vereinbar | AGPL-3.0-only = identisch | Gesamtwerk AGPL-3.0-only |

Fremde Marken/Bilder: Namen „Mastodon“ und „Pixelfed“, Logos, Maskottchen, Emoji-Sets, Schriften werden **nicht** übernommen; Übersetzungs-Texte (Crowdin) nur mit Quellenvermerk und nur wenn sinnvoll (eigene i18n bleibt).

**Kennzeichnung (verbindlich):**
1. Dateikopf oder Blockkommentar: `Copyright (c) <Urheber laut Datei/AUTHORS>`, `SPDX-License-Identifier: AGPL-3.0-or-later` (bzw. `-only` wie Original), `Ported-from: <Projekt> <Pfad> @ <Version/Commit>`, `Changes: <kurz>`.
2. Zeile in `THIRD-PARTY.md` (Pflicht) **und** Eintrag `kind: code` in `inc/data/third-party.json` der Webseite für die Seite „📜 Quellen & Lizenzen“ (Webseite-Zweig `work/lizenzseite`/`work/sassets` – dort **unsicher**, ob die Datei schon existiert: im Hauptzweig steht bisher nur `docs/third-party.md`).
3. `tools/check-provenance.php` (E0): bricht ab bei `Ported-from:` ohne Eintrag, Eintrag ohne Datei, fehlendem SPDX/Copyright, nicht erlaubter Lizenz; läuft in der Suite und später in der CI.
4. Mehrere Quellen in einer Datei: ein Block je Herkunft. „Halb halb“ wird als Anteil **nicht** zugesichert, sondern über die Liste belegt; die Quellseite zeigt eine eigene Seite „GhostSocials“ (Besitzerin: gesonderte Seite).
5. Gesamt-Hinweis in der Oberfläche (Fußzeile/„Über“): Quelltext-Link (AGPL-Angebot, `ghostnode-labs/ghostsozials`), Hinweis auf Mastodon/Pixelfed als Grundlage.

---

## 13. Moderation, Datenschutz

Moderation wie Webseite-Plan Abschnitt 9 + 18.1 (Stufen inkl. `adult`, Recht `federation.moderate`, Audit zur Webseite, Meldungen rein/raus, Filter, AutoMod, Konto-Sperren; Sanktionen der Webseite wirken sofort über `user.changed`).
Datenschutz wie Abschnitt 10 des Webseite-Plans: Opt-in-Hinweis (Konto anlegen = föderiert; Hinweis auf nur „Bitte um Löschen“ bei fremden Servern), Löschen föderiert, Aufbewahrung 60/14/30 Tage, Export, keine IPs fremder Server dauerhaft, Datenschutzerklärung ergänzt durch die Besitzerin. GhostID-Löschung → `Delete(Actor)` an alle Hosts.
Privatsphäre-Standard: neue Konten `discoverable` an, `indexable` aus (Entscheidung offen – kleine Frage im Bau, Standard datensparsam).

---

## 14. Teststrategie (nur Mocks)

- PHP-Suite `tests/*_test.php` auf **SQLite und MariaDB**; Netz über Haken `__net_http`/`__net_resolve`, **eigene Fixtures** (10 Dateien aus Webseite-E0 + je Software „mastodon-ähnlich“, „pixelfed-ähnlich“, „misskey-ähnlich“, „lemmy-Gruppe“, „mobilizon-Event“), nie echte Konten/Server.
- Sicherheit: Signatur-Rundlauf und Fehlerfälle, SSRF/DNS-Rebinding, Medien-Proxy kein offener Proxy, Sichtbarkeits-Lecktests, Tor-Lecktests, Schlüssel nie in Logs, Importer-Schlüsseltest.
- Importer: Fixture-Abzug (selbst erzeugte kleine Mastodon-Tabellenauszüge), Idempotenz, Trockenlauf, Delta.
- Barrierefreiheit: automatisierte Prüfung (Kontrast, Name/Rolle, Tastatur) auf den Seiten; Raster-Layout-Test.
- Root-Skript: `tools/tests/server_root_test.sh` (Mock) für Rolle `ghostsozials`.
- Kompatibilität mit echten Servern **nur durch den Lead** gegen eigene Instanzen (Alt-GhostSocials, Test-Instanz) mit Freigabeliste.
- Der Lead prüft vor jedem Merge selbst (Regel); Opus prüft Sicherheits-/18+-Etappen vor Merge.

---

## 15. Leistungsziele

Inbox p95 < 50 ms (prüfen + einreihen), Timeline-Seite p95 < 150 ms bei 100 000 Beiträgen (Fan-out-on-read, Keyset-Paginierung, Materialisierung `home_feed` erst bei Bedarf), Zustellung an 5 000 Follower in < 5 min (Shared Inbox,
8 parallel), Worker-Speicher < 256 MB, Medien-Cache ≤ 5 GB. Lasttest in E12. SQLite nur für kleine Installationen/Tests (**unsicher**: Grenze bei ca. 50 Konten).

---

## 16. Betrieb

Neue Root-Script-Rolle `ghostnode ghostsozials install|update|backup|status|remove|import-mastodon|rollback|check` als Modul `server/module/NN-ghostsozials.sh` (gn-Block, eigene Mock-Testdatei wie `mastodon_root_test.sh`):
eigener Systembenutzer, **PHP-8.4-FPM-Pool**, eigene MariaDB-Datenbank/-Benutzer (Geheimnisse in `/etc/ghostnode/ghostsozials.env`, einmal erzeugt), systemd `ghostsozials-worker.service` (+ Timer für Bereinigung), nginx-vhost, TLS wie die anderen Dienste, feste Version (Tag + SHA-256 oben im Modul), Backup-Hook `/etc/ghostnode/backup.d/` (DB-Dump + `storage/` + `data/keys`), `ghostnode check` meldet Warteschlange/Fehlerquote. Vor Update immer `ghostnode backup`. Kein US-Cloud-Dienst. Ablauf der Domain-Umstellung gehört nur in die Rolle `import-mastodon`/`cutover` (Abschnitt 11).

---

## 17. Etappen

Aufwand in Arbeitstagen **einer Person inkl. Tests**, grob (**unsicher** ±40 %; Portierung Ruby → PHP ist schwer zu schätzen). Routing: Sonnet baut; **Opus (high) prüft** alles zu Signaturen, Schlüsseln, Inbox/SSRF, Medien-Proxy, Anmeldung/Rechte, Tor/18+, Sperren, Löschen, Importer, Backups; Haiku: Hilfe, Texte, Übersetzung, Quellenrecherche, THIRD-PARTY-Pflege. Parallel-Grenze 6 Sonnet / 4 Haiku / 2 Opus.

| Etappe | Inhalt / Lieferung | Abhängig von | Parallel zu | Aufwand | Abnahme | Routing |
|---|---|---|---|---|---|---|
| **E0 Fundament** | Repo-Gerüst, Router, DB-Schicht + Migrationen (SQLite+MariaDB), Konfig, i18n-Gerüst, `check-provenance.php`, Test-Runner + Netz-Haken; **Port der Webseite-E0** (`apfed.php`: Bereinigung, `ap_safe_url`, Host-Stufen mit Subdomain-Vererbung, Instanz-Actor + RSA-Schlüssel secretbox, `ap_accept_reason`-Gerüst, 10 Fixtures, 72 Tests) – die Webseiten-Helfer (`site_db`, `setting`, `audit`, `ap_base`, `ap_key_row`, `ap_seal`, `ap_sign`, `ap_clean`, `ap_url_ok`, `ap_url_host`, `ap_blocked`, `db_columns`) werden durch eigene Kern-Funktionen ersetzt | – | – | 6–8 | Suite grün SQLite + MariaDB; E0-Tests (72) portiert grün; Provenance-Prüfung grün; Instanz-Actor per Abruf gültig | Sonnet; Opus prüft Schlüssel/Bereinigung; Haiku THIRD-PARTY |
| **E1 GhostID + Webseiten-API** | OIDC-Client, Sitzungen, `sozapi.php` (Webseite, eigener Zweig dort) + `/siteapi`, `gate_check`, `perm_check`, Audit, Zustand/Panik, Rollen-Cache, Fail-closed | E0 | E2, E3-Vorarbeit | 6–8 | Anmeldung nur mit GhostID; Bann/Rolle wirkt ≤ 30 s; Panik/Wartung wirkt; Webseite nicht erreichbar = Tor zu (Test) | Sonnet; **Opus Pflicht** (Auth, Rechte, Tor); Webseiten-Teil im Webseiten-Repo, Lead merged |
| **E2 Konten/Protokoll-Kern** | Konten, Actor, WebFinger, NodeInfo, host-meta, Signaturen (cavage rein/raus, 9421 rein), Schlüsselwechsel, Wiederholungsschutz, Netzwächter, Abruf fremder Actors, Port Mastodon-Aktivitätsparser/-Serializer | E0 | E1, E3 | 9–12 | Rundlauf-Tests, SSRF-Tests grün; Actor kompatibel zu Mastodon-Fixture; fremder Actor holbar | Sonnet; **Opus Pflicht** (Signaturen, SSRF, Schlüssel) |
| **E3 Mikroblog lokal + UI** | Beitrags-Modell, Sichtbarkeiten (4), CW, Sprache, Antworten, Boosts, Favoriten, Lesezeichen, Bearbeitung/Löschen, Hashtags, Erwähnungen, Timelines Start/Lokal/Hashtag, Profil, Benachrichtigungen lokal, Oberfläche im Raster, Tastatur, Barrierefreiheit | E0 (E1 für Login-Anbindung) | E1, E2 | 12–15 | Person kann alles lokal; Lecktest „Folgende/Direkt nie öffentlich“; a11y-Prüfung | Sonnet (UI Sonnet); Haiku i18n/Hilfe |
| **E4 Föderation raus** | Zustellung (Worker, Shared Inbox, Host-Zustand, Priorität Delete), Note/Update/Delete/Tombstone/Announce/Like/Follow/Accept/Undo/Move/Flag, `featured`, Profilfelder | E2, E3 | E6-Foto-Backend | 8–10 | Gegenstelle (Mock + Alt-GhostSocials mit Freigabeliste) sieht alle 4 Sichtbarkeiten, Bearbeitung, Löschung | Sonnet; Opus prüft Zustellung/Sichtbarkeitsgrenzen |
| **E5 Föderation rein** | Inbox (`inbox_queue`), `ap_accept_reason` echt, Verarbeitung aller Aktivitäten, Folgen nach außen, fremde Beiträge/Profile/Threads, Föderiert-Timeline, Suche nach Handle/URL, Medien-Proxy, Aufbewahrung 60/14 Tage, Benachrichtigungen rein, Web-Push | E4 | E6, E7-Planung | 12–15 | Beidseitig folgen mit Testinstanz; Unterhaltung 3 Ebenen; Medien nur über Proxy (CSP unverändert); sensible Medien im allgemeinen Bereich verworfen | Sonnet; **Opus Pflicht** (Inbox, Proxy, SSRF) |
| **E6 Fotos (Pixelfed-Teil)** | Upload-Pipeline ≤ 10 Bilder, Alt-Text, Fokus, Blurhash, Raster im Profil, Sammlungen/Alben, Entdecken-Raster, Anzeige fremder Foto-Beiträge | E3 (lokal), E4/E5 für Föderation | E4, E5 | 10–12 | 10 Bilder/Beitrag, Alt-Text-Erinnerung, Raster, Alben föderiert (öffentlich), EXIF/GPS entfernt (Test) | Sonnet; Opus prüft Upload-/Proxy-Sicherheit |
| **E7 Moderation + 18+-Einhängepunkte** | Server-Stufen inkl. `adult`, Konto-Sperren, Meldungen rein/raus, Filter/AutoMod, Admin-Ansicht, Audit, Recht `federation.moderate`, Markierung „🔞 18+-Inhalt“ + Meldegrund, Tor-Anbindung (`gate_check`), Not-Aus-Verhalten | E1, E5 | E6 | 8–10 | gesperrter Host: 0 Zustellung/0 Objekte; Lecktests Tor; Meldung ohne Namen; alles im Audit | Sonnet; **Opus Pflicht** (high) |
| **E8 Komfort** | Listen, Folgen-Anfragen, Stumm/Blockieren feiner, Suche (lokal), Trends (lokal), Export/Import (eigenes Konto), Einstellungen, Sitzungs-/Geräteübersicht | E5 | E9, E11 | 6–8 | Funktionen laut Liste, Tests | Sonnet; Haiku Hilfe |
| **E9 Betrieb** | Root-Script-Rolle, Backup-Hook, Update/Remove, `check`, CI (Suite + Provenance), Metriken, Logrotation | E0 (läuft früh mit) | alle ab E1 | 5–7 | Mock-Test `server_root_test.sh` grün; Probe-Install auf Staging; Backup+Restore getestet | Sonnet; **Opus Pflicht** (Backups, Rechte, Geheimnisse) |
| **E10 Mastodon-Import + Cutover-Probe** | Importer (nur lesen), Trockenlauf, Delta, Medienkopie, Schlüssel/ID-Übernahme, Staging mit Abzug, Generalprobe, Rollback-Skript, Ankündigungstexte | E5, E7, E9 | E8, E11 | 8–12 | Trockenlauf-Bericht ohne Fehler auf Abzug; Schlüssel-/URL-Gleichheit 100 %; Rollback geprobt | Sonnet; **Opus Pflicht** (high); Haiku Ankündigung |
| **E11 Webseite-Integration** | `club.*` API, Group-Actors, Club-Events, Verlinkung GhostProfile, Rückbau der Webseite-AP 9.2 mit `Move` + Alt-Antwort 12 Monate, `community.php`-Anbindung | E4, E5, E1 | E8, E10 | 8–10 | Club-Beitrag erscheint bei fremdem Abonnenten (Mock + Testinstanz); Move zieht Follower; nichts Nicht-Gelistetes/Mitglieder im Ausgang (Test) | Sonnet; Opus prüft Rechte/Gruppen; Webseiten-Teil im Webseiten-Repo |
| **E12 Abschluss** | Lasttest (100 000 Beiträge, 5 000 Follower), Datenschutz-/Hilfe-Texte, i18n (de/en/fr/ja), Barrierefreiheits-Durchgang, README/Changelog, Quellenseite „GhostSocials“, Freigabe für den Umzug | E8, E10, E11 | – | 6–8 | Ziele Abschn. 15; alle Etappen abgenommen; THIRD-PARTY vollständig | Haiku Texte/Übersetzung, Sonnet Lasttest, Opus Gesamtprüfung Sicherheit |
| **Cutover** (Besitzerin entscheidet) | Abschnitt 11, Schritte 5–7 | E12 | – | 1 + 2 h Beobachtung | Zustellungsquote ≥ 95 % nach 2 h; keine Schlüsselfehler | Lead (Opus berät) |
| **E13 (optional)** | Teilmenge der Mastodon-Client-API (Tusky/Ivory), OAuth-App-Tokens über GhostID | Cutover | – | 12–18 (**unsicher**) | Test mit Mock-Client | Sonnet; Opus (OAuth) |

**Summe:** E0–E12 ca. **104–135 Personentage** (**unsicher**, ±40 %; in der Praxis mit 3–5 parallelen Helfern etwa 6–9 Wochen Kalenderzeit, abhängig von Prüf-Engpässen beim Lead).
**Kritischer Pfad:** E0 → E2 → E4 → E5 → E7 → E10 → E12 → Cutover. Parallel: E1 neben E2/E3; E3 neben E2; E6 neben E4/E5; E8/E9/E11 neben E10. Der Webseiten-Teil (`sozapi.php`, Recht `social.access`, OIDC-Dienst-App, Rückbau 9.2) wird im Webseiten-Repo als eigene Zweige gebaut und vom Lead gemerged.

---

## 18. Risiken

1. **Aufwand/Umfang:** größtes Einzelprojekt; Gegenmittel: Etappen einzeln nutzbar, Mastodon bleibt bis zum Cutover.
2. **Kompatibilität** der Föderation (jede Software deutet ActivityPub anders): Fixtures je Software, Tests mit Alt-GhostSocials, „unbekannt = verwerfen“.
3. **Identitätsübernahme:** Schlüssel-/ID-Fehler beim Cutover = fremde Server lehnen Zustellungen ab; Gegenmittel Generalprobe, Rollback in 24 h, Opus-Prüfung.
4. **Verlust von Apps** nach dem Umzug (bis E13).
5. **Nicht gekennzeichnete 18+-Inhalte von außen:** Sperrstufen, Meldungen, AutoMod, Medien erst nach Klick bei unbekannten Hosts; Restrisiko bleibt.
6. **Last/Missbrauch:** Inbox-Fluten, Spam: Einreihen, Budgets, Rate-Limits, Host-Zustand.
7. **Rechtliches** (DSA-Pflichten für Hosting, Impressum, Meldewege): **unsicher**, vor E5/Cutover klären.
8. **Lizenz-Fehler** bei Teilübernahme: `check-provenance.php`, Opus-Lizenzprüfung vor Merge jeder Portierung.
9. **Pixelfed-Teile mit Laravel-Bindung**: Aufwand der Anpassung ist **unsicher**; Rückfall: Funktion eigen schreiben und nur als „Idee“ nennen.

---

## 19. Offene Fragen an die Besitzerin (mit Empfehlung)

1. **Domain/URLs beim Umzug:** Neue Instanz übernimmt auf `social.<domain>` dieselbe URL-Struktur und die Schlüssel von Mastodon (Ersatz an Ort und Stelle, kein Move für die meisten)? **Empfehlung: ja**; bis dahin Test-Subdomain nur mit Freigabeliste eigener Instanzen.
2. **Apps (Tusky/Ivory) nach dem Umzug:** Umzug trotzdem sofort, Client-API-Teilmenge (E13) danach? **Empfehlung: ja**, Ankündigung ≥ 30 Tage vorher mit Hinweis; sonst Umzug erst nach E13 (+ 3–4 Wochen).
3. **Mikroblog der Webseite (`comm_posts`):** in GhostSocials aufgehen lassen, alte Beiträge nicht migrieren? **Empfehlung: ja** (Webseite behält Profile, Clubs, Events, Chat; zeigt/verlinkt den GhostSocials-Strom).
4. **Webseite-Föderation 9.2 abschalten** mit `Move` und 12 Monate Alt-Antwort? **Empfehlung: ja**.
5. **Framework:** eigener schlanker PHP-Kern statt Laravel/Pixelfed-Fork; Datenbank MariaDB + SQLite (Tests/Kleinstbetrieb)? **Empfehlung: ja** (Begründung Abschnitt 2); Laravel nur, wenn du lieber schnell starten und Pixelfed-Updates mitziehen willst (Merge-Last).
6. **Umfang V1 bei Medien und Längen:** nur Bilder (≤ 10), keine Videos/Audio, Beitragslänge wie jetzt auf dem Mastodon-Server eingestellt? **Empfehlung: ja**; Video später (Speicher/Last), Länge: aktuellen Wert übernehmen (Standard 500, einstellbar bis 10 000).

---

## 20. Unsicher (Zusammenfassung)

Aufwandsschätzung ±40 %; MariaDB-Version für `SKIP LOCKED`; ob alle Mastodon-IDs 64-bit numerisch sind; welche Pixelfed-Teile ohne Laravel nutzbar sind; ob schon `inc/data/third-party.json` auf der Webseite existiert; Verhalten fremder Server bei Schlüsseländerung (daher Schlüsselübernahme); RFC-9421-Verbreitung; Rechtliches (DSA); SQLite-Grenze; Event-Darstellung bei Mastodon; Aufwand für eingebetteten Strom in `community.php`.
