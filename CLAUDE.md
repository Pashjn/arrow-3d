# Arrowclub 3D (Repo: arrow-3d) – Hinweise für Claude

- Interne App nur für den Vorstand des Arrowclub Dudelange: Inventar der 3D-Tiere
  (später: Parcours-Planung). Statische Web-App auf GitHub Pages
  (https://pashjn.github.io/arrow-3d/), Daten + Fotos in Supabase (Projekt vwjjhnsqclapmevlmgta, EU).
- Kommunikation mit dem Nutzer auf Deutsch, Nutzer ist kein Entwickler – einfach erklären.
- App-Texte in EN / DE / FR über das `I18N`-Objekt in index.html (immer alle drei Sprachen).
- Design wie die Website arrowclub.lu bzw. der Timer (Repo bogen-app): dunkel, Orange #ff8600,
  Roboto, Geier-Maskottchen.
- Login: E-Mail + Passwort. Nutzer werden NUR im Supabase-Dashboard angelegt
  (Sign-ups sind deaktiviert). Der Publishable Key in index.html ist öffentlich und darf dort stehen;
  service_role/secret Keys oder Datenbank-Passwörter niemals ins Repo oder in den Chat.
- Offline-first: Daten in IndexedDB, Änderungen in einer Warteschlange (`outbox`), die bei
  Internet automatisch hochgeladen wird. Fotos werden im Browser verkleinert (1600 px + 480 px Vorschau).
- Datenbank-Schema: supabase/setup.sql (Änderungen dort ergänzen und dem Nutzer als SQL zum
  Einfügen im SQL Editor geben – Claude hat keinen Admin-Zugriff).

## Versionen
Angezeigt: `alpha v1.0`, dann v1.1, v1.2 … Bei JEDER Änderung:
1. index.html: `APP_VERSION` (Build) +1 und `APP_LABEL`
2. version.json: `version` + `label`
3. sw.js: `VERSION` = 'b<Build>'
