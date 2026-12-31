#!/usr/bin/env bash
# Installiert die Bugfix-Pipeline in ein Repository: ./install.sh /pfad/zum/repository
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
cd "${1:?Aufruf: ./install.sh /pfad/zum/repository}"
git rev-parse --git-dir > /dev/null
[ ! -e .github/bugfix-pipeline ] || { echo "Die Pipeline ist hier schon installiert."; exit 1; }

setup=""; test=""
if [ -f package.json ]; then
  if [ -f pnpm-lock.yaml ]; then setup="corepack enable && pnpm install --frozen-lockfile"; test="pnpm test"
  elif [ -f yarn.lock ]; then setup="corepack enable && yarn install"; test="yarn test"
  elif [ -f package-lock.json ]; then setup="npm ci"; test="npm test"
  else setup="npm install --no-package-lock"; test="npm test"; fi
elif [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  setup="python3 -m pip install pytest"
  if [ -f requirements.txt ]; then setup="$setup -r requirements.txt"; else setup="$setup -e ."; fi
  test="python3 -m pytest"
elif [ -f go.mod ]; then test="go test ./..."
elif [ -f Cargo.toml ]; then test="cargo test"
elif [ -f pom.xml ]; then test="mvn -B test"
elif [ -f gradlew ]; then test="./gradlew test"
fi

mkdir -p .github/ISSUE_TEMPLATE .github/workflows
cp -R "$SRC/.github/bugfix-pipeline" .github/
cp "$SRC/.github/ISSUE_TEMPLATE/fehlermeldung.yml" .github/ISSUE_TEMPLATE/
cp "$SRC/.github/workflows/bugfix-pipeline.yml" "$SRC/.github/workflows/bugfix-freigabe.yml" .github/workflows/
sed -i.bak -e "s|^SETUP_COMMAND=.*|SETUP_COMMAND=\"${setup//&/\\&}\"|" -e "s|^TEST_COMMAND=.*|TEST_COMMAND=\"$test\"|" .github/bugfix-pipeline/config.sh
rm .github/bugfix-pipeline/config.sh.bak

echo "Installiert. Erkannt:"
echo "  Installation: ${setup:-(keine)}"
echo "  Tests:        ${test:-NICHT ERKANNT, bitte TEST_COMMAND in .github/bugfix-pipeline/config.sh eintragen}"
