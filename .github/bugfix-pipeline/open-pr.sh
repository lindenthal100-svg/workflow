#!/usr/bin/env bash
# Schritt 4: Geprüften Fix als Pull Request zur Freigabe vorlegen.
# Aufruf im Repository: open-pr.sh <Ordner mit fix.patch>
# Umgebung: ISSUE, BASE (Zielbranch), GH_TOKEN
set -euo pipefail
OUT="$1"
BRANCH="bugfix/issue-$ISSUE"
title="Fix: $(jq -r '.titel' "$OUT/bericht.json" | tr '\n' ' ' | cut -c1-100)"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git switch -q -C "$BRANCH"
git apply --index "$OUT/fix.patch"
git commit -q -m "$title" -m "Refs #$ISSUE"
git push -q --force origin "$BRANCH"

{
  echo "Automatischer Fix. Closes #$ISSUE"
  printf '\n## Ursache\n\n'; jq -r .ursache "$OUT/bericht.json"
  printf '\n## Lösung\n\n'; jq -r .loesung "$OUT/bericht.json"
  printf '\n## Worauf achten\n\n'; jq -r .risiken "$OUT/bericht.json"
  printf '\n## Tests\n\n'; cat "$OUT/pruefung.md"
  printf '\n## Freigabe\n\n'
  echo "Unter **Files changed** auf **Review changes** gehen und **Approve** wählen. Danach laufen die Tests noch einmal, und der Fix wird automatisch gemergt. Alternativ direkt auf **Merge pull request** klicken, dann ohne den erneuten Testlauf. Zum Ablehnen diesen Pull Request schließen."
} > "$OUT/pr.md"

url="$(gh pr list --head "$BRANCH" --state open --json url --jq '.[0].url // empty')"
if [ -n "$url" ]; then
  gh pr edit "$url" --title "$title" --body-file "$OUT/pr.md" > /dev/null
else
  url="$(gh pr create --base "$BASE" --head "$BRANCH" --title "$title" --body-file "$OUT/pr.md")"
fi
gh issue comment "$ISSUE" --body "Der Fix ist getestet und wartet auf die Freigabe: $url"
