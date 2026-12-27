# Spielkonzept und Arbeitsanleitung für Claude Code

Arbeitstitel: offen (im Code vorerst `sammelspiel`)

Lies dieses Dokument ganz, bevor du anfängst. Teil A beschreibt das Spiel, Teil B wie du arbeitest, Teil C was du in welcher Reihenfolge baust.

Mit **[Vorschlag]** markierte Punkte sind noch nicht entschieden. Bau sie so, dass sie leicht zu ändern sind.

---

# Teil A: Das Spiel

## 1. Idee in einem Satz

Ein Action-Adventure mit dem Aufbau eines klassischen Zelda und dem Look und Gefühl der Sammel-und-Verkauf-Spiele aus der Handywerbung, aber mit echter Tiefe.

## 2. Warum es das Spiel gibt

Die Werbung verspricht: herumlaufen, Ressourcen sammeln, riesige Stapel tragen, verkaufen, Neues freischalten. Nach dem Download bekommt man meist etwas anderes. Dieses Spiel hält das Versprechen und gibt dem Sammeln einen Sinn: Es öffnet die Welt.

## 3. Die drei Grundregeln

1. **Sammeln öffnet Wege.** Geld ist nie Selbstzweck, sondern führt zu Werkzeugen, Orten und Geschichten.
2. **Jedes Werkzeug kann zwei Dinge.** Es hilft beim Erkunden UND beim Sammeln.
3. **Alles fühlt sich gut an.** Jede Aktion hat sofort eine sichtbare und hörbare Reaktion.

Passt eine neue Idee zu keiner dieser Regeln, kommt sie nicht ins Spiel.

## 4. Spielablauf

1. Ressourcen in der Wildnis sammeln und am Rücken stapeln
2. Im Dorf verkaufen
3. Mit dem Geld das Dorf ausbauen (Schmiede, Brücke, Hafen ...)
4. Neue Gebäude liefern neue Werkzeuge
5. Werkzeuge öffnen neue Gebiete mit Rätseln, Gegnern und einem Tempel
6. Im Tempel: Boss und neue Fähigkeit
7. Die Fähigkeit verbessert auch das Sammeln, weiter bei 1

## 5. Was woher kommt

| Aus Zelda (nur das Prinzip) | Aus der Werbung |
|---|---|
| Zusammenhängende Welt | Knallige Farben, runde Figuren |
| Geheimnisse und Abkürzungen | Riesiger, wackelnder Stapel am Rücken |
| Tempel mit Rätseln und Boss | Münzen fliegen zur Figur |
| Werkzeuge als Schlüssel | Bauplätze, die sich beim Draufstehen füllen |
| Figuren mit kleinen Geschichten | Das Dorf wächst sichtbar mit |

**Wichtig:** Namen, Figuren, Welt, Musik, Symbole und Grafik sind komplett eigenständig. Nichts von Nintendo übernehmen oder nachbauen.

## 6. Look

- 3D, Low Poly, weiche und runde Formen, große Köpfe, kleine Körper
- Kräftige, helle Farben, jedes Gebiet hat eine eigene Hauptfarbe
- Kamera schräg von oben, folgt der Figur weich
- Klare Lesbarkeit: Sammelbares, Gefährliches und Bauplätze sind sofort erkennbar
- Wenig Text, große Symbole, große Knöpfe

## 7. Spielgefühl

Das ist genauso wichtig wie die Spiellogik.

- Der Stapel wackelt und zieht beim Laufen leicht nach
- Gesammeltes fliegt im Bogen auf den Stapel und ploppt kurz auf
- Beim Verkaufen fliegt der Stapel Stück für Stück zum Händler, die Tonhöhe steigt dabei
- Münzen springen heraus und fliegen zur Figur
- Bäume wackeln bei jedem Treffer und fallen mit Staubwolke
- Neue Gebäude ploppen mit einem kleinen Überschwinger auf
- Kurze Vibration bei Treffern und Freischaltungen, abschaltbar
- Bei Treffern im Kampf ein winziger Zeitstopp und leichtes Kamerawackeln

## 8. Steuerung (Handy)

- Hochformat **[Vorschlag]**, mit einer Hand spielbar
- Virtueller Joystick erscheint dort, wo der Daumen aufsetzt
- Sammeln passiert automatisch, wenn man nah genug steht
- Ein Aktionsknopf für das aktive Werkzeug
- Am Computer zum Testen: WASD plus Leertaste

## 9. Ressourcen und Wirtschaft

- Start: Holz. Danach Stein, Erz, Pflanzen **[Vorschlag]**
- Später Produktionsketten, z. B. Holz → Bretter → Möbel
- Verarbeitetes ist mehr wert, kostet aber Zeit und Platz
- Upgrades sind echte Entscheidungen, z. B. schneller laufen ODER mehr tragen
- Aufträge von Dorfbewohnern als Alternative zum einfachen Verkauf
- Später Helfer, die einfache Arbeiten übernehmen
- Keine Wartezeiten, die man mit Geld überspringen kann

## 10. Werkzeuge

| Werkzeug | Erkunden | Sammeln |
|---|---|---|
| Axt | morsche Barrikaden öffnen | Bäume fällen |
| Enterhaken | Schluchten überqueren | Stämme heranziehen |
| Hammer **[Vorschlag]** | Felsen zerschlagen, Schalter drücken | Stein und Erz abbauen |
| Laterne **[Vorschlag]** | dunkle Höhlen, Fackelrätsel | seltene Nachtpflanzen finden |

## 11. Kampf

- Einfach und gut lesbar, Gegner kündigen Angriffe deutlich an
- Wenige Gegnertypen, die sich klar unterscheiden
- Bei einer Niederlage zurück ins Dorf, höchstens ein Teil des Stapels geht verloren **[Vorschlag]**

## 12. Noch offen

- Hauptfigur: Wer ist sie, und warum zieht sie los?
- Name des Spiels
- Geschichte der Welt
- Wie das Spiel Geld verdient (Kaufpreis oder kostenlos)

Diese Punkte nicht selbst festlegen. Bis dahin Platzhalter verwenden.

---

# Teil B: So arbeitest du

## 13. Technik

- **Engine:** Godot 4, aktuelle stabile Version, Skripte in GDScript mit Typangaben
- **Ziel:** zuerst Android, später iOS
- **Leistung:** Ziel 60 Bilder pro Sekunde auf einem Mittelklasse-Handy
- **Assets:** nur freie Pakete, am besten CC0 (z. B. Kenney, Quaternius). Quelle und Lizenz jedes Pakets in `ASSETS.md` eintragen. Kannst du etwas nicht laden, nimm einfache Formen als Platzhalter und sag, was fehlt.

### Entwicklungsrechner

Der Laptop läuft mit **Fedora Silverblue**, das Grundsystem ist unveränderlich.

- Kein `sudo dnf install` auf dem Host
- Godot als Flatpak: `flatpak install flathub org.godotengine.Godot`
- Kommandozeilenwerkzeuge in einer Toolbox (`toolbox create`, `toolbox enter`)
- Läufst du selbst in der Toolbox, startest du Godot über `flatpak-spawn --host flatpak run org.godotengine.Godot`
- `rpm-ostree` nur nach ausdrücklicher Zustimmung verwenden
- Prüfe zuerst, was schon installiert ist, und frag vor jeder Installation

## 14. Projektstruktur

```
project.godot
CLAUDE.md            Kurzregeln für dich
AGENTS.md            gleicher Inhalt für Codex
SPIELKONZEPT.md      dieses Dokument
FORTSCHRITT.md       was fertig ist, was als Nächstes kommt
ASSETS.md            Quellen und Lizenzen
scenes/              player, village, forest, temple, ui
scripts/             player, resources, economy, tools, enemies, world
data/                Ressourcen, Preise, Werkzeuge, Gebäude
assets/              models, sounds, materials
tests/
```

## 15. Regeln für den Code

- **Werte gehören in Daten, nicht in den Code.** Preise, Tempo, Tragekraft und Kosten liegen als Godot-Resources in `data/`, damit man sie ohne Programmieren ändern kann.
- Systeme sprechen über Signale miteinander, nicht über feste Verweise.
- Neue Ressourcen, Werkzeuge und Gebäude lassen sich hinzufügen, ohne bestehende Systeme umzubauen.
- Spielstände haben eine Versionsnummer, damit alte nach Updates noch laden.
- Viele gleiche Objekte (Münzen, Stapelteile) wiederverwenden statt ständig neu erzeugen.
- Code auf Englisch. Texte im Spiel über Übersetzungsdateien, zuerst Deutsch.
- Keine Systeme auf Vorrat bauen, die der aktuelle Meilenstein nicht braucht.

## 16. Arbeitsweise

1. Vor jedem Meilenstein ein kurzer Plan. Auf das Okay warten, dann bauen.
2. In kleinen Schritten arbeiten. Nach jedem Schritt muss das Spiel starten.
3. Nach jedem Schritt das Projekt ohne Fenster starten (`--headless`) und Fehler beheben.
4. Nach jedem funktionierenden Schritt ein Git-Commit mit klarer Beschreibung.
5. Am Ende jedes Meilensteins `FORTSCHRITT.md` aktualisieren und eine kurze Testliste schreiben: was soll ausprobiert werden, worauf achten.
6. Danach anhalten und auf Rückmeldung warten.
7. Ehrlich sagen, wenn etwas nicht funktioniert, nicht getestet ist oder keine gute Idee ist.
8. Ob es Spaß macht, entscheidet der Mensch beim Spielen, nicht du.

### Zusammenarbeit mit Codex

- Claude Code baut, Codex prüft den Code
- Nie beide gleichzeitig an denselben Dateien
- Codex schreibt gefundene Probleme in `REVIEW.md`, Claude Code arbeitet sie ab

---

# Teil C: Bauplan

## Meilenstein 0: Grundlage

- Vorhandene Werkzeuge prüfen, Git einrichten, Projekt und Struktur anlegen
- `CLAUDE.md` und `AGENTS.md` mit den Kurzregeln aus Teil B anlegen

**Fertig, wenn:** ein leeres Godot-Projekt fehlerfrei startet.

## Meilenstein 1: Laufen und Sammeln

- Figur, Joystick, Tastatursteuerung, Kamera
- Kleine Testfläche mit Bäumen, Holz hacken, Bäume wachsen nach
- Stapel am Rücken mit Wackeln und Obergrenze

**Fertig, wenn:** sich Laufen und Holzhacken schon ohne Ziel gut anfühlt. Vorher nicht weitergehen.

## Meilenstein 2: Verkaufen und Ausbauen

- Händler, Münzen, Geldanzeige
- Bauplatz, der sich beim Draufstehen mit Münzen füllt
- Schmiede als erstes Gebäude, erste zwei Upgrades (Tempo oder Tragekraft)
- Sounds, Vibration, Speichern und Laden

Startwerte zum Ausprobieren: Tragekraft 10, ein Baum gibt 3 Holz, Holz bringt 1 Münze, Schmiede kostet 60 Münzen.

**Fertig, wenn:** man vom ersten Baum bis zur Schmiede ungefähr 3 bis 5 Minuten braucht und danach weiterspielen will.

## Meilenstein 3: Werkzeug und Welt

- Dorf und Wald als richtige kleine Gebiete
- Enterhaken aus der Schmiede: Schlucht überqueren und Stämme heranziehen
- Ein verstecktes Geheimnis im Wald
- Zwei Dorfbewohner mit kurzen Dialogen, einer mit Auftrag

**Fertig, wenn:** man die Schlucht früh sieht, nicht hinüberkommt und später mit dem Enterhaken den Aha-Moment hat.

## Meilenstein 4: Mini-Tempel

- Nahkampf mit der Axt, Lebenspunkte, ein Gegnertyp
- 3 bis 4 Räume, ein Rätsel mit dem Enterhaken
- Ein kleiner Boss mit zwei klar erkennbaren Angriffen
- Belohnung: Fähigkeit, die Erkunden und Sammeln verbessert

**Fertig, wenn:** das Ganze vom Start bis zum Boss 15 bis 20 Minuten Spaß macht.

## Meilenstein 5: Test auf dem Handy

- Android-Export einrichten, auf einem echten Gerät testen
- Steuerung, Lesbarkeit und Leistung verbessern
- 3 bis 5 Leute spielen lassen, ohne etwas zu erklären, und beobachten, wo sie hängen bleiben

**Fertig, wenn:** klar ist, ob sich das große Spiel lohnt.

## Erst danach

Weitere Gebiete und Tempel, Produktionsketten, Helfer, mehr Ressourcen, Geschichte, iOS, Store-Veröffentlichung. **Nichts davon vorziehen.**

---

# Dein erster Auftrag

1. Lies dieses Dokument vollständig.
2. Prüfe, was auf dem Rechner schon vorhanden ist (Git, Godot, Toolbox), ohne etwas zu installieren.
3. Stell höchstens fünf Fragen, die du für Meilenstein 0 und 1 wirklich brauchst.
4. Zeig einen kurzen Plan für Meilenstein 0 und 1.
5. Warte auf das Okay und fang dann an.
