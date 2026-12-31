# Gemeinsame Funktionen. Wird von den anderen Skripten eingebunden.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$HERE/config.sh"
# Verhindert veraltete .pyc-Dateien zwischen den kurz aufeinander folgenden Testläufen.
export PYTHONDONTWRITEBYTECODE=1

stop() { # Abbruch mit einem Grund, der im Issue landet
  mkdir -p "$OUT"
  printf '%s\n' "$1" > "$OUT/grund.md"
  echo "ABBRUCH: $1" >&2
  exit 1
}

run_tests() { # $1 = Logdatei
  bash -c "$TEST_COMMAND" > "$1" 2>&1
}

prepare() {
  [ -n "$TEST_COMMAND" ] || stop "In \`.github/bugfix-pipeline/config.sh\` fehlt \`TEST_COMMAND\`."
  if [ -n "$SETUP_COMMAND" ]; then
    bash -c "$SETUP_COMMAND" > "$OUT/setup.log" 2>&1 ||
      { tail -40 "$OUT/setup.log" >&2; stop "Die Installation der Abhängigkeiten (\`$SETUP_COMMAND\`) ist fehlgeschlagen."; }
  fi
  run_tests "$OUT/ausgang.log" ||
    { tail -40 "$OUT/ausgang.log" >&2; stop "Die Tests schlagen schon ohne Änderung fehl. Ein Fix lässt sich erst prüfen, wenn \`$TEST_COMMAND\` auf dem aktuellen Stand grün ist."; }
}
