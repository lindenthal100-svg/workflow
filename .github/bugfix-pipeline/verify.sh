#!/usr/bin/env bash
# Schritt 3: Unabhängige Prüfung in einem frischen Checkout, ohne Claude und ohne Secrets.
# Beweist: neuer Test schlägt ohne Fix fehl (rot), mit Fix bestehen alle Tests (grün).
# Aufruf im Repository: verify.sh <Ordner mit fix.patch>
set -euo pipefail
OUT="$1"
source "$(dirname "$0")/lib.sh"
PATCH="$OUT/fix.patch"
[ -s "$PATCH" ] || stop "Es liegt kein Fix zum Prüfen vor."

mapfile -d '' -t files < <(git apply --numstat -z "$PATCH" | cut -z -f3-)
tests=(); code=(); sensitive=()
for f in "${files[@]}"; do
  if [[ $f =~ $PROTECTED_PATTERN ]]; then stop "Der Fix ändert den geschützten Pfad \`$f\`."; fi
  if [[ $f =~ $SENSITIVE_PATTERN ]]; then sensitive+=("$f"); fi
  if [[ $f =~ $TEST_PATTERN ]]; then tests+=("$f"); else code+=("$f"); fi
done
[ ${#tests[@]} -gt 0 ] || stop "Der Fix enthält keinen Test, der den Fehler reproduziert."
[ ${#code[@]} -gt 0 ] || stop "Der Fix ändert nur Tests und keinen Programmcode."

prepare
git reset -q --hard

git apply --index "$PATCH"
deleted="$(git diff --cached --no-renames --diff-filter=D --name-only -- "${tests[@]}")"
[ -z "$deleted" ] || stop "Der Fix löscht bestehende Testdateien: $deleted"
removed="$(git diff --cached --no-renames --numstat -- "${tests[@]}" | awk '{s+=$2} END {print s+0}')"
git diff --cached --binary --no-renames -- "${tests[@]}" > "$OUT/nur-tests.patch"
git reset -q --hard

git apply --index "$OUT/nur-tests.patch"
if run_tests "$OUT/rot.log"; then
  stop "Der neue Test schlägt ohne den Fix nicht fehl. Er reproduziert den Fehler also nicht."
fi
git reset -q --hard

git apply --index "$PATCH"
run_tests "$OUT/gruen.log" ||
  { tail -60 "$OUT/gruen.log" >&2; stop "Mit dem Fix schlagen Tests fehl."; }

{
  echo "| Prüfung in frischer Umgebung | Ergebnis |"
  echo "| --- | --- |"
  echo "| Alle Tests vor der Änderung | bestanden |"
  echo "| Neuer Test ohne Fix | schlägt fehl, Fehler reproduziert |"
  echo "| Alle Tests mit Fix | bestanden |"
  if [ "$removed" -gt 0 ]; then
    printf '\n**Bitte genau ansehen:** In bestehenden Tests wurden %s Zeilen entfernt oder geändert.\n' "$removed"
  fi
  if [ ${#sensitive[@]} -gt 0 ]; then
    printf '\n**Bitte genau ansehen:** Diese Dateien können das Testergebnis beeinflussen:\n'
    printf -- '- `%s`\n' "${sensitive[@]}"
  fi
} > "$OUT/pruefung.md"
cat "$OUT/pruefung.md"
