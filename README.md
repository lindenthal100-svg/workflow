# Bugfix-Pipeline

Du gibst eine Fehlermeldung in ein GitHub-Formular ein und bekommst einen getesteten Fix, der erst nach deiner Freigabe gemergt wird.

## Ablauf

1. **Eingabe:** Im Repository unter *Issues > New issue* das Formular „Fehlermeldung automatisch beheben“ ausfüllen.
2. **Reproduzieren und beheben:** Claude schreibt einen Test, der den Fehler nachstellt, und behebt die Ursache.
3. **Unabhängig testen:** Eine frische Umgebung ohne Claude prüft, dass der neue Test ohne Fix fehlschlägt und mit Fix alle Tests bestehen.
4. **Freigabe:** Du bekommst einen Pull Request mit Ursache, Lösung und Testergebnis. Mit *Approve* gibst du ihn frei. Du kannst ihn auch direkt mergen, dann entfällt der erneute Testlauf in Schritt 5.
5. **Auslieferung:** Die Tests laufen noch einmal gegen den aktuellen Stand. Danach wird der Fix gemergt und das Issue geschlossen.

Klappt ein Schritt nicht, steht der Grund als Kommentar im Issue. Für einen neuen Versuch die Beschreibung ergänzen, dann das Label `bugfix-pipeline` entfernen und wieder setzen.

## Einrichtung

Voraussetzung ist ein GitHub-Repository mit automatischen Tests, die aktuell alle bestehen.

1. `./install.sh /pfad/zum/repository` ausführen. Das Skript erkennt Node, Python, Go, Rust, Maven und Gradle.
2. Die Befehle in `.github/bugfix-pipeline/config.sh` prüfen, dann alles committen und in den Standardbranch bringen.
3. Unter *Settings > Secrets and variables > Actions* eines der beiden Secrets anlegen:
   - `ANTHROPIC_API_KEY` aus der [Claude Console](https://platform.claude.com), Abrechnung nach Verbrauch
   - `CLAUDE_CODE_OAUTH_TOKEN`, erzeugt mit `claude setup-token`, läuft über das Claude-Abo
4. Unter *Settings > Actions > General > Workflow permissions* die Option *Allow GitHub Actions to create and approve pull requests* einschalten.
5. Unter *Issues > Labels* das Label `bugfix-pipeline` anlegen. Ohne das Label startet nichts.

## Gut zu wissen

- **Wer darf was:** Nur Personen mit Schreibrecht können die Pipeline starten und Fixes freigeben.
- **Kosten:** Ein Claude-Lauf bricht bei 5 US-Dollar ab (`MAX_BUDGET_USD`). Dazu kommen GitHub-Actions-Minuten.
- **Vertrauliches:** Fehlermeldungen gehen an Claude und stehen im Issue. Vorher Zugangsdaten und Kundendaten entfernen.
- **Deployments:** GitHub startet nach dem automatischen Merge keine Workflows, die auf `push` reagieren. Ein Deployment, das so ausgelöst wird, musst du von Hand starten oder anbinden.
- **Branch-Schutz:** Verlangt der Standardbranch weitere Prüfungen oder Freigaben, müssen diese vor dem Approve erfüllt sein. Sonst scheitert der Merge mit einem Kommentar im Pull Request.
- **Grenzen:** Fehler, die sich nicht mit einem Test im Repository nachstellen lassen, etwa Server- oder Netzwerkprobleme, behebt die Pipeline nicht. Sie fragt dann nach fehlenden Angaben.

## Beispielprogramm

`beispiel/` und `tests/` enthalten ein kleines Programm mit einem absichtlichen Fehler: Ein leerer Warenkorb führt zu einer `ZeroDivisionError`. Es dient dem Probelauf.
