# Webseite Schachfreunde Dornstetten-Pfalzgrafenweiler e.V.

Statische Vereinswebseite, gebaut mit [Hugo](https://gohugo.io) und gehostet auf GitHub Pages.
Inhalte werden direkt in diesem Git-Repo gepflegt und per Skript veröffentlicht.

- **Einmalige Einrichtung** (GitHub, Domain, Kontaktformular, Wix-Kündigung): siehe [DEPLOYMENT.md](DEPLOYMENT.md)
- **Konzept und Hintergründe**: siehe [docs/KONZEPT.md](docs/KONZEPT.md)

---

## Schnellstart

```bash
brew install hugo          # einmalig (macOS)
hugo server                # lokale Vorschau auf http://localhost:1313 (aktualisiert sich live)
./scripts/deploy.sh        # bauen, prüfen und veröffentlichen
```

Typischer Ablauf bei einer Änderung:

```bash
# 1. Datei(en) bearbeiten, mit "hugo server" ansehen
# 2. Speichern in Git
git add -A
git commit -m "Termin Blitzmeisterschaft ergänzt"
git push
# 3. Veröffentlichen
./scripts/deploy.sh
```

---

## Wo steht was?

| Was ändern? | Datei |
|---|---|
| Vereinsdaten (Anschrift, Vorstand, Trainingszeit, Kontakt, Register, Mannschaften) | `data/verein.yaml` |
| Termine (Mannschaftskämpfe, Turniere, Feiern …) | `data/termine.yaml` |
| News / Aktuelles | `content/aktuelles/*.md` |
| Texte der Seiten | `content/*.md` (z. B. `content/jugend.md`) |
| Startseite (Einleitungstext) | `content/_index.md` |
| Startseite (Aufbau, Kacheln) | `layouts/home.html` |
| Menü | `hugo.toml` (Abschnitt `[menus]`) |
| Farben und Gestaltung | `assets/css/main.css` (oben die Farbvariablen) |
| Bilder | `static/images/` |
| PDFs (Spielpläne, Ausschreibungen) | `static/dokumente/` |
| Bildnachweise (Pflicht bei CC-Lizenzen!) | `data/bildnachweise.json` |
| Datenschutzerklärung | `content/datenschutz.md` |

Vereinsdaten aus `data/verein.yaml` erscheinen automatisch im Impressum, im Footer, auf der Kontakt- und Vereinsseite. Eine Änderung dort genügt.

---

## Häufige Aufgaben

### News schreiben

```bash
hugo new aktuelles/vereinsmeisterschaft-2027.md
```

Das erzeugt eine Datei mit Vorlage. Darin:

```markdown
---
title: "Vereinsmeisterschaft 2027"
date: 2027-01-10
expiryDate: 2027-04-10     # ab diesem Tag automatisch ausgeblendet
---
Text in Markdown. **fett**, *kursiv*, [Link](/kontakt/), Listen mit "- " …

![Bildbeschreibung](/images/mein-bild.jpg)
```

- Ohne `expiryDate` bleibt der Beitrag dauerhaft sichtbar.
- Ein `date` in der Zukunft wird erst ab diesem Tag veröffentlicht (beim nächsten Deploy).
- `draft: true` = Entwurf, wird nicht veröffentlicht.

### Termin eintragen

In `data/termine.yaml` eine Zeile anhängen:

```yaml
- { datum: "2027-01-19", titel: "Vereinsblitzmeisterschaft", text: "Oberes Torhaus, Beginn 18 Uhr" }
```

Optional `mannschaft: 1` (erscheint dann auch bei der Mannschaft) und `heim: true` (Heimspiel-Markierung).
**Vergangene Termine werden automatisch ausgeblendet**, sie müssen nicht gelöscht werden (dürfen aber).

### Veraltete Inhalte löschen

Datei löschen bzw. Zeile entfernen, committen, deployen. Über die Git-Historie ist alles wiederherstellbar:

```bash
git rm content/aktuelles/alter-beitrag.md
git commit -m "Alten Beitrag entfernt"
./scripts/deploy.sh
```

> **Wichtig:** Abgelaufene News und vergangene Termine verschwinden erst beim nächsten `./scripts/deploy.sh`,
> denn die Seite wird nur beim Deploy neu gebaut. Bei längeren Pausen also ab und zu einfach neu deployen.

### Neue Saison

1. Neue Spielpläne als PDF nach `static/dokumente/` legen, alte löschen
2. In `data/verein.yaml` Ligen, Spielplan-Dateinamen und `saison` anpassen
3. Neue Runden in `data/termine.yaml` eintragen
4. Text in `content/mannschaften.md` prüfen

### Vorstandswechsel

1. `data/verein.yaml`: `vorstand`, `vertretungsberechtigt`, `kontakt`, `redaktion_verantwortlich` anpassen
2. Empfänger des Kontaktformulars in der Google-Gruppe anpassen (siehe DEPLOYMENT.md)

### Bilder

- Nur Bilder verwenden, an denen der Verein die Rechte hat, oder mit freier Lizenz (Lizenz in `data/bildnachweise.json` eintragen).
- **Personenfotos nur mit Einwilligung**, bei Kindern und Jugendlichen mit Einwilligung der Eltern.
- Vor dem Hochladen verkleinern (max. ca. 1600 px Breite), z. B. `sips -Z 1600 bild.jpg`.

---

## Deploy-Skript

```bash
./scripts/deploy.sh               # normal
./scripts/deploy.sh --dry-run     # nur bauen und prüfen, Ergebnis in ./public
./scripts/deploy.sh --ignore-todos   # trotz gelber TODO-Markierungen veröffentlichen
```

Das Skript:
1. warnt bei nicht committeten Änderungen,
2. baut die Seite (abgelaufene Inhalte fallen raus),
3. **bricht ab, wenn noch gelbe TODO-Markierungen** (fehlende Pflichtangaben) vorhanden sind,
4. schiebt das Ergebnis auf den Branch `gh-pages`, den GitHub Pages ausliefert.

Einstellungen (Adresse, eigene Domain) stehen in `scripts/deploy.conf`.

---

## Technisches

- Hugo ≥ 0.150 (getestet mit 0.170)
- Kein JavaScript, keine Cookies, keine externen Ressourcen, kein Cookie-Banner nötig
- Templates: `layouts/` (Basis `baseof.html`, Startseite `home.html`, Bausteine in `_partials/` und `_shortcodes/`)
- Shortcodes für Inhalte: `{{</* verein "kontakt.email" */>}}`, `{{</* termine mannschaft="1" */>}}`, `{{</* vorstand */>}}`, `{{</* todo "Text" */>}}`
