# R7 – Clubs und Events im Fediverse (Entscheidung und Umsetzung)

Stand 2026-12-21. Gehört zu `docs/PLAN.md` §2b (R7), §8 (`club.*`), §10 Punkt 3. Code: Mastodon-Fork Branch `work/r7`, Webseite Branch `work/r7`
(auf `origin/backup/sozapi`).

## Entscheidung: **A – Dienstkonto je öffentlichem Club** (nicht B, Group-Actor)

**A:** Pro Club, dessen Besitzer:in „🌐 im Fediverse“ eingeschaltet hat (und der aktiv, gelistet und **kein 18+-Club** ist), gibt es **ein lokales Konto**
`club_<adresse>` (`actor_type: Service`, also `bot: true`; Bindestriche der Adresse werden `_`, höchstens 30 Zeichen; bei Namenskollision `club_<id>`).
Es hat keinen Benutzer und keinen Login (wie der Instanz-Akteur). Es **postet automatisch** die öffentlichen Events des Clubs (Text: Titel, Zeit mit Zeitzone,
Ort, Beschreibung, Link auf die Club-/Event-Seite der Webseite); Änderung = Beitrag bearbeiten, Absage = Beitrag mit „❌ Abgesagt“ bearbeiten, Event
entfällt (gelöscht/„nur Mitglieder“) = Beitrag löschen; beendete Events bleiben stehen. Profil: Anzeigename = Clubname, Bio = Beschreibung + Link zur Club-Seite,
Avatar/Header aus dem Banner (nur über den SSRF-sicheren Abrufer). Folgen darf jede:r (offen, `hide_collections` an); Antworten/Boosts laufen wie bei jedem Konto.
Club-Leitung kann **nicht** als Club posten (bewusst später, falls gewünscht).

**Warum nicht B (FEP-1b12-Group-Actor)?** Mastodon hat keine lokalen Gruppen: Ein `Group`-Actor, der Beiträge an Mitglieder „boostet“ (`Announce`) und
Fremd-Beiträge annimmt, braucht neuen Eingangs-Code (Group-Inbox mit Weiterverteilung, Mitglieder = Follower, Moderation, Sperrlisten, Rückkopplungs-/Schleifenschutz),
neue Oberfläche (Gruppen-Seite, Beitritt) und Tests gegen Fremdserver (Lemmy, Friendica, Mobilizon, Pixelfed, Mastodon). Das ist deutlich mehr als 5 Tage und
verbessert den Kern („Clubs und Events sichtbar machen“) nicht: Der Club-Inhalt (Feed, Mitglieder, Rechte) bleibt ohnehin in der Webseite. Mit A erscheinen
Club und Events überall im Fediverse (Folgen, Suche, Boosts, Merken) ohne neues Protokollstück; B lässt sich später ergänzen (dasselbe Konto kann dann auf `Group`
umgestellt werden: die Zuordnung `ghost_club_accounts` bleibt).
**Grenze von A (ehrlich):** Fremde können dem Club nicht „beitreten“/in seinem Namen posten; Event-Objekte (`Event`/Mobilizon) werden nicht erzeugt – Mastodon
rendert fremde `Event`-Objekte nicht sicher, deshalb steht alles im Text (nur Text + Link, keine Anhänge).

## Ablauf (Zuständigkeiten)

- **Webseite** (`inc/modules/clubfedi.php`, Haken in `clubs.php`/`sozapi.php`): Spalte `clubs.fediverse` (additiv) + Tabelle `club_fedi` (hat GhostSocials den Club schon?).
  Schalter nur durch die Besitzerin/den Besitzer (bzw. Seiten-Moderation), nie für 18+-Clubs, nur für gelistete Clubs. Bei Änderung an Club/Events: `club.sync {club, op}`
  in die Warteschlange `sozapi_outbox` (entdoppelt): `upsert` wenn berechtigt, `remove` wenn nicht mehr berechtigt und GhostSocials ihn kannte.
  `club.list {club?, after?, limit? ≤ 100}` → `{clubs:[{club, slug, name, descr, lang, topic, url, avatar, banner, created}], next}`;
  `club.events {club}` → `{eligible, events:[{event, title, descr, starts, ends, place, status active|cancelled, url}]}` (nur nicht-„nur Mitglieder“, nicht älter als 1 Tag,
  höchstens 30). **Nie**: Mitglieder/Zahlen, Anmeldungen, Regeln, Einlass-Fragen, Beiträge, Galerie, Planungs-Board, 18+, nicht gelistete Clubs (feste Feldlisten, im Test geprüft).
- **GhostSocials** (`Ghostnode::Clubs`): `club.sync` startet nur `ClubSyncWorker(club)`; **der Stand wird immer abgeholt** (signierte `club.list`/`club.events`-Antwort), der
  Inhalt der Sync-Nachricht wird nie übernommen. Fehlt der Club in der Antwort → Konto sperren (`suspend!`, Delete/Update an Fremdserver), kommt er zurück → entsperren – **nie**,
  wenn eine Moderator:in es selbst gesperrt hat. Übertragungsfehler = nichts ändern, Sidekiq wiederholt. Alle 30 Minuten gleicht `ClubReconcileWorker` alles ab (Netz gegen verpasste Sync-Nachrichten);
  vollständige Seitenfolge nötig, und würde mehr als die Hälfte (ab 4) der Konten wegfallen → Abbruch + Audit-Eintrag (Bremse). Schalter `GHOSTNODE_CLUBS=false`.
- Texte aus der Webseite (Club-Mitglieder schreiben sie): Steuerzeichen raus, fremde Links raus, `@` → `＠`, `#` → `♯` (Mastodon liest auch `＃` als Hashtag), dazu `allowed_mentions: []` –
  ein Club-Text kann nie jemanden erwähnen/benachrichtigen. Höchstens 10 neue Beiträge je Club und Lauf.
- Audit (`audit.write`): `club.account_created/removed/restored/skipped`, `club.reconcile_brake`.

## Upstream-Eingriffe (alle in `docs/upstream-patches.md`, Abschnitt R7)
Nur `config/sidekiq.yml` (ein Zeitplan-Eintrag) und `db/schema.rb`. Dazu `Ghostnode::ClubMark` (per Initializer vor `Account` gesetzt, `account.rb` bleibt unberührt):
Upstream behandelt jedes lokale Konto ohne Benutzer als „nicht bestätigt“ und antwortet 404 für Profil, Actor und API. Das Modul sagt „bestätigt/freigegeben“ **nur** für lokale
Service-Konten ohne Benutzer mit Zeile in `ghost_club_accounts`; andere Konten ohne Benutzer bleiben 404 (Test).

## Tests
Mastodon (RSpec + WebMock, `spec/ghostnode/clubs_spec.rb`, `site_events_spec.rb`): Anlegen/Aktualisieren/Sperren/Wiederherstellen, Beiträge anlegen/bearbeiten/absagen/löschen,
Idempotenz, Texte (kein Mention/Tag/Link), SSRF-Abruf der Bilder, Namenskollision, Moderator-Sperre bleibt, Übertragungsfehler/unsignierte Antwort ändern nichts, Seiten, Bremse,
Actor/WebFinger/Outbox/API/Profilseite/Admin-Seite, Follow durch Fremdkonto. Webseite (`tools/tests/clubfedi_test.php`, `sozapi_test.php`): SQLite **und** MySQL; gemeinsame Testvektoren
(`sozapi_vectors.json`, beide Seiten) um `club.list`, `club.events`, `club.sync` erweitert.

## Offen / unsicher
- Bild: die Webseite hat nur ein Banner; Avatar und Header nutzen dasselbe Bild (Mastodon schneidet zu). Ein eigenes Club-Logo wäre ein späteres Feld.
- Ein Webseiten-Konto namens `club_…` könnte den Namen vor dem Club belegen (dann bekommt der Club `club_<id>`): Sperre des Präfixes `club_` bei Benutzernamen auf der Webseite empfohlen (nicht Teil von R7).
- Benutzerlose lokale Konten sind in Mastodon selten (Instanz-Akteur); geprüft sind Actor, WebFinger, Outbox, Profilseite, REST (Lookup, Konto, Beiträge), Admin-Kontoseite/-Liste, Follow, Benachrichtigungen (`NotifyService` kennt `user.nil?`). Nicht einzeln geprüft: Suche (Elasticsearch), Verzeichnis, E-Mail-Pfade.
- Im Verzeichnis (`/directory`) und in der Suche taucht das Konto auf, weil `discoverable` an ist; abschaltbar je Instanz, wenn gewünscht.
- Avatar-Abruf: schlägt er fehl, wird er erst bei der nächsten Profiländerung wieder versucht.
- Zeitzone der Beitragstexte fest `Europe/Berlin`, Sprache der Beschriftungen Deutsch.
