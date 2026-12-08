# Haushaltskasse – Einrichtung

Dauer: ca. 15 Minuten. Alles ist kostenlos (Supabase Free Tier + GitHub Pages).

## 1. Supabase-Projekt anlegen

1. Auf https://supabase.com registrieren und **New project** anlegen.
   - Name: z. B. `haushaltskasse`
   - Region: **Frankfurt (eu-central-1)**
   - Datenbank-Passwort: irgendein starkes Passwort (brauchst du für die App nicht)
2. Warten, bis das Projekt fertig ist (ca. 1–2 Minuten).

## 2. Datenbank einrichten

1. Links **SQL Editor** → **New query**.
2. Inhalt von `supabase-setup.sql` einfügen.
3. **Ganz unten** die zwei Beispiel-Adressen durch eure echten E-Mail-Adressen ersetzen.
4. **Run** klicken. Es sollte „Success“ erscheinen.

## 3. Eure zwei Logins anlegen

1. Links **Authentication** → **Users** → **Add user** → **Create new user**.
2. E-Mail + Passwort eintragen, Haken bei **Auto Confirm User** setzen → anlegen.
3. Dasselbe für deine Freundin (oder du legst es an und sie ändert später ihr Passwort – siehe unten).

**Fremde Registrierungen abschalten:**
**Authentication** → **Sign In / Providers** (bzw. **Settings**) → **Allow new users to sign up** ausschalten → speichern.

> Doppelter Schutz: Selbst wenn sich jemand registrieren könnte, kommt er nicht an die Daten,
> weil nur die E-Mails in `allowed_users` Lesen/Schreiben dürfen.

## 4. Zugangsdaten in die HTML eintragen

1. In Supabase: **Project Settings** → **API** (bzw. **Data API** / **API Keys**).
2. Kopieren:
   - **Project URL** (z. B. `https://abcdefgh.supabase.co`)
   - **anon public** Key (langer Text, beginnt mit `eyJ…`) – oder, falls angezeigt, der **Publishable key** (`sb_publishable_…`)
3. In `index.html` oben eintragen:

```js
const SUPABASE_URL = 'https://abcdefgh.supabase.co';
const SUPABASE_ANON_KEY = 'eyJ...';
```

> Dieser Key darf öffentlich sein – er ist dafür gedacht, im Browser zu stehen.
> Den **service_role**/**secret** Key dagegen NIEMALS in die HTML schreiben.

## 5. Auf GitHub Pages veröffentlichen

1. Auf GitHub ein neues Repository anlegen (z. B. `haushaltskasse`). Public ist okay – die Daten liegen nicht im Repo.
2. `index.html` hochladen (**Add file** → **Upload files**). `supabase-setup.sql` und diese Anleitung kannst du mit hochladen oder weglassen.
3. **Settings** → **Pages** → Source: **Deploy from a branch**, Branch: `main`, Ordner: `/ (root)` → **Save**.
4. Nach 1–2 Minuten ist die Seite unter `https://DEINNAME.github.io/haushaltskasse/` erreichbar.

## 6. Aufs Handy

- Seite im Browser öffnen, anmelden. Der Login bleibt gespeichert.
- **iPhone (Safari):** Teilen-Symbol → **Zum Home-Bildschirm**.
- **Android (Chrome):** Menü ⋮ → **Zum Startbildschirm hinzufügen**.

Dann sieht es aus wie eine App. Änderungen erscheinen beim anderen sofort (Live-Sync).

## Häufige Fragen

**Passwort vergessen / ändern?**
Supabase → Authentication → Users → beim Nutzer auf „…“ → Passwort neu setzen.

**Alte Testdaten übernehmen?**
In der lokalen Testversion auf **Export** klicken, in der Online-Version auf **Import**.

**„Kein Zugriff auf die Daten“ nach dem Login?**
Die E-Mail steht nicht (oder anders geschrieben) in der Tabelle `allowed_users`.
Prüfen unter **Table Editor** → `allowed_users`.

**Projekt pausiert?**
Kostenlose Supabase-Projekte pausieren nach ca. 1 Woche ohne jegliche Nutzung. Im Dashboard
auf „Restore“ klicken – die Daten bleiben erhalten. Bei regelmäßiger Nutzung passiert das nicht.
