# Konzept: Neue Webseite Schachfreunde Dornstetten-Pfalzgrafenweiler e.V.

Stand: 28.11.2026 · Status: Entwurf v2, Technik entschieden (Hugo + GitHub Pages), Umsetzung im Repo

## Entscheidungen

| Thema | Entscheidung |
|---|---|
| Technik | Hugo (Static Site Generator), Pflege im Git-Repo |
| Hosting | GitHub Pages (kostenlos), US-Dienste sind in Ordnung |
| Kontaktformular | Web3Forms → eine Google-Gruppe als Verteiler (eine Liste reicht) |
| Deploy | Manuelles Skript `scripts/deploy.sh` + Anleitung |
| Bilder | Frei lizenzierte Fotos (Wikimedia Commons) zu Schach und Dornstetten, mit Bildnachweis |
| Kosten | Klärung mit dem Kassenwart |
| Domain | Liegt bei Wix (Nameserver wixdns.net), keine E-Mail über die Domain (keine MX-Einträge) |

---

## 1. Ausgangslage (Analyse der aktuellen Wix-Seite)

| Bereich | Befund |
|---|---|
| Aufbau | Eine einzige lange Seite mit Ankern, dazu eine leere Blog-Seite |
| Inhalte | Vereinsprofil (gegr. 1986, ca. 60 Mitglieder, 3 Mannschaften), Training Di ab 18 Uhr im Oberen Torhaus, Vorstand, Mannschaftslisten mit Namen, Online-Team (Lichess), Spielpläne als PDF |
| Veraltet / leer | Schachlager Sept. 2026, Blitzmeisterschaft „Termin folgt“, Lichess-Liga „Pause“, leere Abschnitte (Aufgaben, Video, Spiellokal, Kontakt), Footer „©2020“, leerer Blog |
| Fehler | Social-Icons verlinken auf **Wix'** eigene Facebook-, Twitter- und LinkedIn-Profile, nicht auf den Verein |
| Impressum | Vorhanden, aber **ohne Vereinsregister-Nummer**, beruft sich auf das TMG (seit Mai 2024 durch das DDG ersetzt) |
| Datenschutz | Nur als **Word-Datei**, Generator-Text von 09/2020, passt nicht mehr zur Technik |
| Kontaktformular | Keins vorhanden |
| Bilder | Ca. 6 Bilder, vermutlich teils **Wix-Stockfotos**. Deren Lizenz gilt in der Regel nur innerhalb von Wix, sie dürfen also nicht mitgenommen werden |

**Fazit:** Es gibt wenig Inhalt, er ist schnell übertragbar. Die Migration ist risikoarm.

---

## 2. Ziele

1. Informieren und für den Verein werben (neue Mitglieder, Jugend, Eltern)
2. Kontaktformular, das an eine definierte Empfängerliste geht
3. Rechtssicher: Impressum, Datenschutz, keine Cookies, kein Tracking
4. Pflege direkt im Git-Repo, Veröffentlichung mit einem Deploy-Skript
5. Veraltete Inhalte lassen sich leicht löschen oder **laufen automatisch ab**
6. Laufende Kosten deutlich unter Wix (Ziel: < 60 €/Jahr)

---

## 3. Seitenstruktur (Sitemap)

```
Start
├── Verein          (Über uns, Geschichte, Vorstand mit Funktions-E-Mails)
├── Training        (Zeiten, Spiellokal mit Anfahrt, „Einfach vorbeikommen“)
├── Mannschaften    (3 Teams, Liga, Link zu nuLiga für Ergebnisse/Tabellen, Spielpläne als PDF)
├── Jugend          (Jugendtraining, Schulschach-AG Gymnasium Dornstetten, Schachlager)
├── Aktuelles       (News und Termine, laufen automatisch ab)
├── Mitglied werden (Beiträge, Aufnahmeantrag als PDF, Probetraining)
├── Kontakt         (Formular + Anschrift)
├── Impressum
└── Datenschutz
```

Die **Startseite** zeigt: Hero mit Foto, Kernbotschaft („Schach in Dornstetten, jeden Dienstag ab 18 Uhr“), die nächsten Termine, die neuesten News und einen Call-to-Action zum Probetraining bzw. Kontakt.

**Empfehlung zu Mannschaftslisten:** Keine Namenslisten mehr pflegen, sondern auf nuLiga verlinken. Dort sind Aufstellungen und Ergebnisse ohnehin aktuell. Das spart Pflegeaufwand und vermeidet Datenschutzfragen.

---

## 4. Technik

### 4.1 Empfehlung: Static Site Generator **Hugo**

- Inhalte als **Markdown-Dateien** (einfacher als HTML, aber HTML ist auch möglich)
- Das Ergebnis ist reines HTML/CSS: schnell und sicher, keine Datenbank, keine Updates, kein Login, den man hacken könnte
- Ein einzelnes Programm, kein Node.js oder npm nötig
- **Ablaufdatum eingebaut:** Hugo kennt `expiryDate`. Abgelaufene News oder Termine erscheinen beim nächsten Build nicht mehr
- Eigenes, schlankes Theme in Vereinsfarben, responsive (Handy zuerst)
- Keine externen Ressourcen: Schriften und Bilder liegen lokal, kein Google Fonts, keine Karte von Google eingebettet (stattdessen ein Link zu OpenStreetMap bzw. Google Maps)

Alternativen: Reines HTML (ohne Generator) geht auch, aber dann gibt es kein automatisches Ablaufen und Kopf/Fuß müssen auf jeder Seite doppelt gepflegt werden. Eleventy oder Astro sind gleichwertig, brauchen aber Node.js.

### 4.2 Inhaltspflege, Beispiel einer News

```markdown
---
title: "Vereinsblitzmeisterschaft 2027"
date: 2026-12-01
expiryDate: 2027-01-20      # danach automatisch ausgeblendet
---
Am Dienstag, 19. Januar 2027, spielen wir unsere Blitzmeisterschaft ...
```

Termine stehen in einer Datei `data/termine.yaml`. Vergangene Termine werden automatisch ausgeblendet.
**Löschen** = Datei löschen, committen, deployen. Über die Git-Historie bleibt alles wiederherstellbar.

### 4.3 Repo-Struktur

```
website/
├── content/          # Seiten und News (Markdown)
├── data/termine.yaml # Termine
├── static/           # Bilder, PDFs (Spielpläne, Aufnahmeantrag)
├── layouts/          # HTML-Templates (Theme)
├── assets/css/
├── scripts/deploy.sh # Build + Veröffentlichung
├── README.md         # Anleitung für Pflegende
└── DEPLOYMENT.md     # Einmalige Einrichtung / Umzug
```

### 4.4 Deploy

`./scripts/deploy.sh` baut die Seite mit `hugo --minify`, prüft auf offene Pflichtangaben (TODO) und schiebt das Ergebnis auf den Branch `gh-pages`, den GitHub Pages ausliefert.
Optional später: automatisches Deploy per GitHub Actions bei jedem Push, plus wöchentlicher Neu-Build, damit abgelaufene Inhalte auch ohne Änderung verschwinden.

### 4.5 Kontaktformular → Empfängerliste

Eine statische Seite kann selbst keine Mails versenden. Optionen, **von einfach nach aufwendig**:

| Option | Aufwand | Kosten | Vorteile | Nachteile |
|---|---|---|---|---|
| `mailto:`-Link (kein Formular) | keiner | 0 € | Funktioniert sofort | Adresse für Spam-Bots sichtbar, braucht ein Mailprogramm beim Besucher |
| **Web3Forms (gewählt)** | ca. 10 Min. | 0 € (250 Anfragen/Monat) | Kein Konto nötig, nur ein Key, kein JavaScript | Nur eine Empfängeradresse im Gratis-Tarif → Verteiler über eine Google-Gruppe |
| Formspree | ca. 10 Min. | 0 € (50 Anfragen/Monat) | Bekannt, Dashboard | Kleineres Gratis-Kontingent |
| Google Formular (verlinkt) | ca. 15 Min. | 0 € | Antworten zusätzlich als Tabelle | Wirkt nicht wie Teil der Seite, Google-Konto nötig |
| Netlify Forms | – | 0 € (Kontingent) | Im Hoster integriert | Nur bei Hosting auf Netlify |

**Verteiler:** Web3Forms schickt an die Adresse einer kostenlosen **Google-Gruppe** (angelegt mit dem Vereinskonto `sfdornstetten@gmail.com`). Wer die Anfragen bekommt, wird nur in der Gruppe gepflegt, nicht im Code.

Spamschutz: Honeypot-Feld (unsichtbar) + Spamfilter von Web3Forms, kein Google-CAPTCHA.
Felder: Name, E-Mail, Thema, Nachricht, Hinweis auf die Datenschutzerklärung.

---

## 5. Rechtliche Vorgaben für einen Verein (Deutschland)

> Hinweis: Das ist eine fachliche Einordnung und keine Rechtsberatung. Der Württembergische Schachbund bzw. der Landessportbund bieten oft Muster an.

| Thema | Pflicht? | Was zu tun ist |
|---|---|---|
| **Impressum** | **Ja**, § 5 DDG (früher TMG), gilt auch für gemeinnützige Vereine | Vollständiger Name mit „e.V.“, ladungsfähige Anschrift (kein Postfach), **alle vertretungsberechtigten Vorstandsmitglieder nach § 26 BGB** laut Satzung, E-Mail + zweiter schneller Kontaktweg (Telefon oder Kontaktformular), **Registergericht + VR-Nummer**, ggf. USt-ID |
| Verantwortlicher nach § 18 Abs. 2 MStV | Ja, sobald News oder Berichte veröffentlicht werden | Name + Anschrift einer verantwortlichen Person (z.B. Pressewart) |
| **Datenschutzerklärung** | **Ja**, Art. 13 DSGVO | Als HTML-Seite: Verantwortlicher, Hoster, Server-Logfiles, Kontaktformular (Zweck, Rechtsgrundlage, Speicherdauer), Betroffenenrechte, Beschwerderecht beim LfDI Baden-Württemberg, externe Links |
| Cookie-Banner | **Nein**, solange keine Cookies oder Tracking eingesetzt werden (§ 25 TDDDG) | Bewusst darauf verzichten: kein Analytics, keine Embeds |
| AV-Vertrag mit Hoster | Ja, Art. 28 DSGVO | Wird bei deutschen Hostern online abgeschlossen |
| HTTPS | Faktisch ja (Formular) | Kostenloses Let's-Encrypt-Zertifikat beim Hoster |
| **Fotos von Personen** | Einwilligung nötig, bei **Minderjährigen von den Eltern** | Einwilligungen einholen bzw. dokumentieren, im Zweifel Fotos ohne erkennbare Gesichter verwenden |
| Namen und Kontakt des Vorstands | Für Impressum nötig (Vertretungsberechtigte), sonst Einwilligung | Funktions-Adressen (vorstand@, jugend@) statt privater Adressen und Telefonnummern |
| Mannschaftslisten | Nicht verboten, aber Mitglieder sollten informiert sein (Satzung/Datenschutzordnung) | Empfehlung: nuLiga verlinken statt Listen pflegen |
| Bildrechte | Ja | Wix-Stockfotos ersetzen, eigene Fotos oder frei lizenzierte (z.B. Unsplash/Pixabay mit Nachweis) |
| Haftungsausschluss | Nein, rechtlich wirkungslos | Weglassen |
| Barrierefreiheit (BFSG) | Für eine Vereinsinfoseite in der Regel nicht verpflichtend | Trotzdem umsetzen: Kontraste, Alt-Texte, Tastaturbedienung |

---

## 6. Bereitstellungsoptionen und Kosten

*Richtwerte Ende 2026, vor der Entscheidung mit dem Kassenwart auf den Anbieterseiten prüfen.*

### 6.1 Funktionsvergleich

| | **GitHub Pages (gewählt)** | Cloudflare Pages | Netlify | Deutsches Webhosting (z. B. all-inkl, netcup, Hetzner) |
|---|---|---|---|---|
| Hosting-Kosten | 0 € | 0 € | 0 € (Free-Tarif) | ca. 25–70 €/Jahr |
| Domain | separat (bei Wix lassen oder ca. 5–15 €/Jahr bei günstigem Anbieter) | separat | separat | meist inklusive |
| Eigene Domain + HTTPS | ✅ kostenlos | ✅ | ✅ | ✅ |
| Repo privat möglich | ❌ im Gratis-Tarif muss das Repo öffentlich sein | ✅ | ✅ | ✅ (Repo unabhängig) |
| Kontaktformular | extern (Web3Forms) | extern oder per Worker | ✅ integriert (Netlify Forms, Kontingent) | ✅ eigenes PHP-Skript |
| E-Mail-Adressen @domain | ❌ (über Domain-Anbieter oder Weiterleitungsdienst) | ✅ kostenlose Weiterleitung (Email Routing) | ❌ | ✅ Postfächer inklusive |
| Deploy | Skript → Branch `gh-pages` | Git oder CLI | Git oder CLI | rsync/SFTP |
| Grenzen | 1 GB Seitengröße, ca. 100 GB Traffic/Monat (für einen Verein mehr als genug) | großzügig | Credit-basiertes Kontingent | je nach Tarif |
| Serverstandort | weltweites CDN (USA) | weltweites CDN (USA) | weltweites CDN (USA) | Deutschland |
| Wartung | keine | keine | keine | gering (PHP-Version) |
| Bekanntheit / Nachfolger | hoch, viele Anleitungen | mittel | mittel | hoch |

### 6.2 Laufende Kosten im Vergleich

| Posten | Wix (heute) | GitHub Pages + Domain bei Wix | GitHub Pages + Domain transferiert | Deutsches Webhosting |
|---|---|---|---|---|
| Hosting | im Premium-Paket | 0 € | 0 € | ca. 25–70 € |
| Domain | im Paket / separat | Wix-Domainpreis (im Konto prüfen) | ca. 5–15 € | inklusive |
| Kontaktformular | – | 0 € | 0 € | 0 € |
| **Summe/Jahr** | **meist ca. 150–300 €** (aktuelle Rechnung prüfen) | **nur Domain** | **ca. 5–15 €** | **ca. 25–70 €** |

**Empfehlung:** GitHub Pages. Zuerst die Domain bei Wix lassen und nur DNS umstellen (schnell, kein Risiko), später zu einem günstigen Anbieter transferieren, mit dem **Verein als Inhaber**.

---

## 7. ToDo-Liste für die Bereitstellung

Die vollständige Schritt-für-Schritt-Anleitung steht in **[DEPLOYMENT.md](../DEPLOYMENT.md)**. Kurzfassung:

1. GitHub-Organisation + öffentliches Repo anlegen, Code hochladen
2. Testveröffentlichung unter `…github.io/…`, Abnahme durch den Vorstand
3. Google-Gruppe als Verteiler + Web3Forms-Key
4. Pflichtangaben ergänzen (Vereinsregister, Vertretungsberechtigte, MStV-Verantwortlicher)
5. DNS bei Wix auf GitHub umstellen (oder Domain transferieren)
6. Custom Domain + HTTPS bei GitHub aktivieren
7. Wix-Premium-Paket kündigen (Domain bei Weg A behalten!)
8. Links bei nuLiga, Schachbund und Lichess aktualisieren, Zugänge an mindestens zwei Personen übergeben

---

## 8. Offene Fragen

- [ ] Vereinsregister: Registergericht + VR-Nummer (nicht öffentlich auffindbar, steht auch nicht auf der alten Seite)
- [ ] Wer ist laut Satzung vertretungsberechtigt (§ 26 BGB)?
- [ ] Wer ist verantwortlich nach § 18 Abs. 2 MStV (z. B. Pressewart)?
- [ ] Ist „Oberes Torhaus, Hauptstraße 10, 72280 Dornstetten“ die richtige Vereinsanschrift?
- [ ] Soll die private Handynummer des 1. Vorsitzenden im Impressum bleiben? (Ein Kontaktformular gilt auch als zweiter schneller Kontaktweg.)
- [ ] Mitgliedsbeiträge und Aufnahmeantrag (PDF) auf der Seite veröffentlichen?
- [ ] Eigene Vereinsfotos (mit Einwilligungen), um die Stockfotos nach und nach zu ersetzen?
- [ ] Domain: Weg A (bei Wix lassen) oder Weg B (Transfer)? Kosten mit dem Kassenwart klären.
