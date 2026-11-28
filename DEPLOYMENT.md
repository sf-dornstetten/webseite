# Einrichtung und Umzug von Wix zu GitHub Pages

Einmalige Schritte, in dieser Reihenfolge. Häkchen setzen, wenn erledigt.

**Ausgangslage (laut DNS-Export `docs/dns-export-wix.csv`):**
- Die Nameserver der Domain liegen bei Wix (`ns2/ns3.wixdns.net`), die Domain ist also sehr wahrscheinlich über Wix registriert.
- Es gibt **keine MX-Einträge**, also laufen keine E-Mail-Adressen über die Domain. Beim Umzug kann daher keine E-Mail verloren gehen.
- Die Vereins-E-Mail ist `sfdornstetten@gmail.com` (Gmail, unabhängig von Wix).

---

## 1. GitHub einrichten

- [ ] **GitHub-Organisation anlegen** (kostenlos), z. B. `sf-dornstetten`: github.com → Profilbild → *Your organizations* → *New organization* → *Free*.
      Vorteil: Die Seite hängt nicht am privaten Konto einer Person. Mindestens **zwei Vorstandsmitglieder als Owner** eintragen.
- [ ] Repository in der Organisation anlegen, z. B. `webseite`, **öffentlich** (Public).
      Hinweis: GitHub Pages ist im kostenlosen Tarif nur für öffentliche Repos verfügbar. Im Repo stehen keine Geheimnisse; alle Inhalte sind ohnehin auf der Webseite sichtbar.
- [ ] Lokales Repo verbinden und hochladen:
  ```bash
  git remote add origin git@github.com:sf-dornstetten/webseite.git
  git push -u origin main
  ```

## 2. Erste Veröffentlichung (Testphase)

- [ ] In `scripts/deploy.conf` die Test-Adresse eintragen:
  ```bash
  BASE_URL="https://sf-dornstetten.github.io/webseite/"
  CUSTOM_DOMAIN=""
  ```
- [ ] `./scripts/deploy.sh --ignore-todos` (in der Testphase dürfen die Platzhalter noch drin sein)
- [ ] Auf GitHub: Repo → *Settings* → *Pages* → *Build and deployment* → Source: **Deploy from a branch**, Branch: **gh-pages**, Ordner **/ (root)** → *Save*
- [ ] Nach 1–2 Minuten die Test-Adresse aufrufen und mit dem Vorstand abstimmen.

## 3. Kontaktformular (Web3Forms + Verteiler)

Web3Forms sendet jede Anfrage an **eine** E-Mail-Adresse. Den **Verteiler** bildet eine kostenlose Google-Gruppe:

- [ ] Mit dem Vereins-Google-Konto (`sfdornstetten@gmail.com`) auf [groups.google.com](https://groups.google.com) eine Gruppe anlegen, z. B. `sf-dornstetten-kontakt`.
  - *Wer kann Beiträge posten:* **Jeder im Web** (sonst werden die Formular-Mails abgewiesen)
  - *Wer kann der Gruppe beitreten:* nur eingeladene Nutzer
  - Mitglieder hinzufügen (1. und 2. Vorsitzender, Jugendleiter …). Mitglieder ändern = Verteiler geändert, ohne Code.
- [ ] Auf [web3forms.com](https://web3forms.com) mit der Gruppen-Adresse (`sf-dornstetten-kontakt@googlegroups.com`) einen **Access Key** erzeugen. Er kommt per Mail an die Gruppe.
- [ ] Key in `data/verein.yaml` bei `kontakt.web3forms_key` eintragen.
- [ ] In `content/datenschutz.md` den gelben TODO-Absatz zu Web3Forms anhand von [web3forms.com/privacy](https://web3forms.com/privacy) ausfüllen.
- [ ] Testnachricht absenden: Kommt sie bei allen Mitgliedern an? Landet sie im Spam?

*Einfachere Alternative ohne Formular:* nur einen `mailto:`-Link anbieten. Das braucht keine Einrichtung, macht die Adresse aber für Spam-Bots sichtbar.

## 4. Pflichtangaben vervollständigen

In `data/verein.yaml` (gelb markiert auf der Seite):
- [ ] `register.gericht` und `register.nummer`: aus dem Vereinsregisterauszug (Kassenwart/Schriftführer fragen oder Auszug kostenlos auf [handelsregister.de](https://www.handelsregister.de) → *Erweiterte Suche* → Registerart VR)
- [ ] `vertretungsberechtigt` + `vertretung_hinweis`: laut Satzung (§ 26 BGB)
- [ ] `redaktion_verantwortlich`: verantwortliche Person nach § 18 Abs. 2 MStV
- [ ] Prüfen, ob „Oberes Torhaus, Hauptstraße 10“ die korrekte **ladungsfähige Vereinsanschrift** ist
- [ ] Danach: `./scripts/deploy.sh --dry-run`. Es dürfen keine TODOs mehr gemeldet werden.

## 5. Domain umziehen

Zwei Wege. **Empfehlung: Weg A zuerst** (schnell, risikolos), Weg B später in Ruhe.

### Weg A: Domain bei Wix lassen, nur DNS umstellen

Die Domain ist bei Wix ein eigenes Abo neben dem Premium-Paket und kann weiterlaufen. Kosten: Wix-Domainpreis (im Wix-Konto unter *Abos* einsehen).

- [ ] Wix → *Domains* → Domain → *DNS-Einträge verwalten*:
  - **A-Einträge** für `schachfreunde-dornstetten-pfalzgrafenweiler.de` (Host leer/@): die drei Wix-IPs (`185.230.63.x`) **löschen** und ersetzen durch:
    ```
    185.199.108.153
    185.199.109.153
    185.199.110.153
    185.199.111.153
    ```
  - optional **AAAA** (IPv6): `2606:50c0:8000::153`, `2606:50c0:8001::153`, `2606:50c0:8002::153`, `2606:50c0:8003::153`
  - **CNAME** `www` → `sf-dornstetten.github.io` (statt `cdn3.wixdns.net`)

  Falls Wix das Ändern von A/CNAME nicht zulässt, solange die Domain mit der Wix-Seite verbunden ist: Domain zuerst unter *Domains* von der Website trennen bzw. „extern verbinden“ wählen.

### Weg B: Domain zu einem günstigeren Anbieter transferieren

- [ ] Anbieter wählen (z. B. INWX, netcup, Hetzner, Strato, IONOS; .de-Domain ca. 5–15 €/Jahr). **Als Inhaber den Verein eintragen.**
- [ ] Bei Wix: *Domains* → Domain → *Weitere Aktionen* → **Von Wix wegtransferieren** → Autorisierungscode (AuthInfo) anfordern, er kommt per E-Mail.
- [ ] Beim neuen Anbieter den Transfer mit dem Code starten.
- [ ] Nach dem Transfer dort dieselben DNS-Einträge wie in Weg A setzen.

### Danach (beide Wege)

- [ ] `scripts/deploy.conf`:
  ```bash
  BASE_URL="https://www.schachfreunde-dornstetten-pfalzgrafenweiler.de/"
  CUSTOM_DOMAIN="www.schachfreunde-dornstetten-pfalzgrafenweiler.de"
  ```
- [ ] `./scripts/deploy.sh`
- [ ] GitHub → Repo → *Settings* → *Pages* → *Custom domain*: `www.schachfreunde-dornstetten-pfalzgrafenweiler.de` → *Save*. Sobald das Zertifikat bereit ist (bis zu 24 h), **Enforce HTTPS** aktivieren.
- [ ] Empfohlen: Domain in der GitHub-Organisation verifizieren (*Organization Settings* → *Pages* → *Add a domain*, TXT-Eintrag setzen). Das schützt davor, dass Fremde die Domain auf GitHub übernehmen.
- [ ] Testen: `https://schachfreunde-dornstetten-pfalzgrafenweiler.de` (ohne www) muss auf die www-Adresse weiterleiten.

## 6. Wix-Abo kündigen

**Erst wenn die neue Seite unter der Domain läuft.**

- [ ] Wix-Konto → Profilbild → *Abos* (bzw. *Premium-Abonnements*) → Premium-Paket der Seite → *Weitere Aktionen* (⋯) → **Paket kündigen** bzw. **Automatische Verlängerung kündigen**.
- [ ] Domain: Bei Weg A **nicht** kündigen (sonst ist die Domain weg). Bei Weg B erledigt sich das mit dem Transfer.
- [ ] Wix prüfen, ob eine anteilige Rückerstattung möglich ist (Wix-Rückerstattungsrichtlinie).
- [ ] Alte Wix-Seite danach unveröffentlichen oder löschen, damit keine doppelten Inhalte im Netz stehen.

Wix-Hilfe: [Premiumpaket und Domain kündigen](https://support.wix.com/de/article/dein-premiumpaket-und-deine-domain-kündigen) · [Domain von Wix wegtransferieren](https://support.wix.com/de/article/deine-domain-von-wix-wegtransferieren)

## 7. Abschluss

- [ ] Links aktualisieren: nuLiga-Vereinsseite, Württembergischer Schachbund, Lichess-Team, ggf. Google-Unternehmensprofil
- [ ] Zugänge (GitHub-Organisation, Domain-Anbieter, Google-Konto, Web3Forms) im Vorstand dokumentieren, **mindestens zwei Personen** mit Zugriff
- [ ] Jährlich prüfen: Vorstand/Impressum aktuell? Spielpläne der neuen Saison? Bildnachweise vollständig?
