#!/usr/bin/env bash
# Schritt 1: Abhängigkeiten installieren und prüfen, dass die Tests vorher grün sind.
# Aufruf im Repository: prepare.sh <Ausgabeordner>
set -euo pipefail
OUT="$1"; mkdir -p "$OUT"
source "$(dirname "$0")/lib.sh"
prepare
# Was Installation und Tests erzeugt haben, gehört nicht in den Fix.
git ls-files --others --exclude-standard | sed 's/[][*?!#\\]/\\&/g; s/^/\//' >> "$(git rev-parse --git-path info/exclude)"
git reset -q --hard
