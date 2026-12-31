# Einstellungen der Bugfix-Pipeline. install.sh trägt erkannte Werte ein.

# Installiert die Abhängigkeiten. Leer lassen, wenn nichts nötig ist.
SETUP_COMMAND="python3 -m pip install pytest -r requirements.txt"

# Führt ALLE Tests aus und endet nur bei Erfolg mit Exit-Code 0.
TEST_COMMAND="python3 -m pytest"

# Welche Dateien als Tests gelten (erweiterter regulärer Ausdruck auf den Pfad).
TEST_PATTERN='(^|/)(tests?|__tests__|spec)/|(^|/)test_[^/]*\.py$|_test\.(py|go)$|\.(test|spec)\.[cm]?[jt]sx?$|Tests?\.(java|kt|cs)$|_spec\.rb$'

# Diese Pfade darf ein automatischer Fix nie ändern.
PROTECTED_PATTERN='^\.github/|^\.claude/|(^|/)\.env'

# Änderungen hier sind erlaubt, werden im Pull Request aber hervorgehoben,
# weil sie das Testergebnis beeinflussen können.
SENSITIVE_PATTERN='(^|/)(conftest\.py|pytest\.ini|tox\.ini|setup\.cfg|pyproject\.toml|package\.json|Makefile|pom\.xml|build\.gradle(\.kts)?|(jest|vitest)\.config\.[^/]+)$'

# Modell (leer = Standard der Claude-Code-CLI) und Kostengrenze je Lauf in US-Dollar.
CLAUDE_MODEL=""
MAX_BUDGET_USD="5"
