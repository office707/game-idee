# Fortschritt

- [x] Meilenstein 0: Grundlage
- [x] Meilenstein 1: Laufen und Sammeln
- [ ] Meilenstein 2: Verkaufen und Ausbauen, dazu Kunden (gebaut, wartet auf Rückmeldung vom Spielen)
- [ ] Meilenstein 3: Werkzeug und Welt

## Was drin ist
- Laufen mit Daumen-Joystick oder WASD, Bäume fällen, wackelnder Stapel, Bäume wachsen nach
- Verkaufsstand mit Händler: 1 Münze pro Holz
- Kunden stehen Schlange, zeigen ihren Wunsch in einer Sprechblase und zahlen 2 Münzen pro Holz
- Bauplatz füllt sich beim Draufstehen, Teilbeträge bleiben erhalten, danach steht die Schmiede
- Schmiede: Tempo oder Tragekraft verbessern, je 3 Stufen
- Sounds, Vibration, Einstellungen mit „Neu anfangen“
- Speichern alle 5 Sekunden und bei wichtigen Ereignissen, mit Versionsnummer

## Aussehen
- Zielrichtung: hell, bunt, voller Pflanzen, wie die Sammel-und-Verkauf-Werbung, aber alles eigenständig

## Bewusst anders oder offen
- Die Schmiede kostet 100 statt 60 Münzen, weil die Kunden mehr zahlen.
- Noch kein Aktionsknopf: Es gibt noch kein Werkzeug, das ihn braucht.
- Kunden laufen durch die Figur hindurch, damit niemand im Weg steht.
- Vibration geht im iPhone-Browser voraussichtlich nicht.
- Bilder pro Sekunde und Ton auf einem echten iPhone sind noch nicht gemessen.

## Testliste
1. Verstehst du ohne Erklärung, was du tun sollst?
2. Wie lange brauchst du bis zur Schmiede? Ziel: 3 bis 5 Minuten.
3. Fühlt sich das Verkaufen gut an (Tempo, Töne, Münzen)?
4. Merkst du, dass Kunden mehr zahlen als der Händler?
5. Ist die Wahl zwischen Tempo und Tragekraft interessant?
6. Läuft es flüssig, auch mit großem Stapel und mehreren Kunden?
7. Ist der Fortschritt nach dem Schließen und Öffnen noch da?
8. Willst du nach der Schmiede weiterspielen?

## Werte zum Drehen
- `data/player_stats.tres`: Tempo, Tragekraft, Reichweite, Schlagtempo, Wackeln
- `data/tree.tres`: Schläge pro Baum, Holzmenge, Nachwachszeit
- `data/wood.tres`: Preis beim Händler
- `data/customers.tres`: Bestellgröße, Preis, Abstand zwischen Kunden
- `data/smithy.tres`: Baukosten
- `data/upgrade_*.tres`: Stufen und Preise
- Spieltempo messen: `godot --headless --fixed-fps 60 --script res://tests/measure_pace.gd`
