# Kurzregeln

Action-Adventure mit Sammeln und Stapeln. Das ganze Konzept steht in `SPIELKONZEPT.md`, der Stand in `FORTSCHRITT.md`.
`CLAUDE.md` und `AGENTS.md` haben denselben Inhalt: immer beide ändern.

## Entscheidungen, die das Konzept ergänzen
- Zuerst Web-Version (iPhone-Browser, GitHub Pages), Android später.
- Web-Export ohne Threads, Renderer „Compatibility“.
- Hochformat, vorerst einfache runde Formen als Platzhalter.
- `main` wird automatisch veröffentlicht. Nur geprüfte Stände dorthin.

## Technik
- Godot 4.8, GDScript mit Typangaben, Code auf Englisch.
- Prüfen: `tests/check.sh` (Import, Start, Tests, Web-Export). Braucht `godot` im PATH.
- Laptop: Fedora Silverblue. Nichts ohne Rückfrage installieren, kein `dnf` auf dem Host, Godot als Flatpak.

## Code
- Werte (Preise, Tempo, Tragekraft, Kosten) als Godot-Resources in `data/`, nicht im Code.
- Systeme sprechen über Signale, nicht über feste Verweise.
- Neue Ressourcen, Werkzeuge und Gebäude ohne Umbau bestehender Systeme hinzufügen.
- Viele gleiche Objekte wiederverwenden.
- Spieltexte in `locale/`, zuerst Deutsch.
- Spielstände haben eine Versionsnummer.
- Nichts auf Vorrat bauen. Nichts von Nintendo übernehmen.
- Fremde Assets nur frei lizenziert, mit Eintrag in `ASSETS.md`.

## Arbeitsweise
- Vor jedem Meilenstein kurzer Plan, auf das Okay warten.
- Kleine Schritte, nach jedem prüfen und committen.
- Am Ende des Meilensteins `FORTSCHRITT.md` und Testliste, dann anhalten.
- Ehrlich sagen, was nicht geht oder nicht getestet ist. Ob es Spaß macht, entscheidet der Mensch.
- Name, Hauptfigur, Geschichte und Geschäftsmodell nicht selbst festlegen.
- Claude Code baut, Codex prüft und schreibt nach `REVIEW.md`. Nie beide gleichzeitig an denselben Dateien.
