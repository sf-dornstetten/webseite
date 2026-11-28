#!/usr/bin/env bash
# Baut die Webseite mit Hugo und veröffentlicht sie auf GitHub Pages.
#
#   ./scripts/deploy.sh             bauen, prüfen, veröffentlichen
#   ./scripts/deploy.sh --dry-run   nur bauen und prüfen, nichts veröffentlichen
#   ./scripts/deploy.sh --ignore-todos   trotz offener TODO-Markierungen veröffentlichen
set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/deploy.conf

DRY_RUN=0; IGNORE_TODOS=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --ignore-todos) IGNORE_TODOS=1 ;;
    *) echo "Unbekannte Option: $arg"; exit 2 ;;
  esac
done

command -v hugo >/dev/null || { echo "❌ Hugo ist nicht installiert (brew install hugo)."; exit 1; }

# 1. Warnung bei nicht gespeicherten (committeten) Änderungen
if [[ -n "$(git status --porcelain)" ]]; then
  echo "⚠️  Es gibt Änderungen, die noch nicht committet sind:"
  git status --short
  if [[ $DRY_RUN -eq 0 ]]; then
    read -r -p "Trotzdem veröffentlichen? [j/N] " answer
    [[ "$answer" == "j" || "$answer" == "J" ]] || { echo "Abgebrochen. Tipp: git add -A && git commit -m \"…\""; exit 1; }
  fi
fi

# 2. Bauen (abgelaufene News und vergangene Termine fallen dabei automatisch raus)
# Testphase (ohne eigene Domain): Suchmaschinen aussperren
if [[ -z "${CUSTOM_DOMAIN}" ]]; then
  export HUGO_PARAMS_NOINDEX=true
  echo "ℹ️  Testphase: Seite wird für Suchmaschinen gesperrt (noindex), bis CUSTOM_DOMAIN gesetzt ist."
fi
echo "🔨 Baue Seite für $BASE_URL …"
hugo --gc --minify --cleanDestinationDir --baseURL "$BASE_URL"

# 3. Prüfen: offene Pflichtangaben (gelbe TODO-Markierungen)?
todos=$(grep -rlE 'class="?todo' public || true)
if [[ -n "$todos" ]]; then
  echo "⚠️  Offene TODO-Markierungen auf folgenden Seiten:"
  echo "$todos" | sed 's#^public/#   /#; s#index.html$##'
  if [[ $IGNORE_TODOS -eq 0 && $DRY_RUN -eq 0 ]]; then
    echo "❌ Abbruch. Bitte zuerst ausfüllen (data/verein.yaml, content/datenschutz.md)"
    echo "   oder bewusst mit --ignore-todos veröffentlichen."
    exit 1
  fi
fi

touch public/.nojekyll
if [[ -n "${CUSTOM_DOMAIN}" ]]; then echo "$CUSTOM_DOMAIN" > public/CNAME; fi

if [[ $DRY_RUN -eq 1 ]]; then
  echo "✅ Testlauf fertig. Ergebnis liegt in ./public (nichts veröffentlicht)."
  exit 0
fi

# 4. Veröffentlichen: Inhalt von public/ als einzelnen Commit auf den gh-pages-Branch
REMOTE_URL=$(git remote get-url "$REMOTE") || { echo "❌ Git-Remote '$REMOTE' fehlt (siehe DEPLOYMENT.md)."; exit 1; }
SRC_COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "unbekannt")
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cp -R public/. "$TMP/"
(
  cd "$TMP"
  git init -q -b "$PAGES_BRANCH"
  git add -A
  git -c user.name="Deploy-Skript" -c user.email="deploy@localhost" \
      commit -q -m "Deploy $(date '+%Y-%m-%d %H:%M') (Quelle: $SRC_COMMIT)"
  echo "🚀 Lade hoch nach $REMOTE_URL ($PAGES_BRANCH) …"
  git push -q --force "$REMOTE_URL" "$PAGES_BRANCH:$PAGES_BRANCH"
)
echo "✅ Veröffentlicht. GitHub braucht meist 1–2 Minuten, bis die Änderung sichtbar ist: $BASE_URL"
