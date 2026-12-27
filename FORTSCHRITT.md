# Fortschritt

- [x] Meilenstein 0: Grundlage
- [x] Meilenstein 1: Laufen und Sammeln
- [ ] Meilenstein 2: Verkaufen und Ausbauen, dazu Kunden (gebaut, wartet auf Rückmeldung vom Spielen)
- [ ] Meilenstein 3: Werkzeug und Welt

## Was drin ist
- Die Figur ist am Anfang allein, mit einem Holztisch: sammeln, Ware auf den Tisch legen, Kunden selbst bedienen
- Kunden stehen Schlange, zeigen ihren Wunsch in einer Sprechblase und legen Münzen neben den Tisch, die man abholt
- Nach und nach freischalten: Stand (20) → Verkäufer (50) → Blumenbeet (80) → Schmiede (100)
- Der Stand bringt mehr Kunden, der Verkäufer bedient allein, Blumen bringen 4 statt 2 Münzen
- Schmiede: Tempo oder Tragekraft verbessern, je 3 Stufen
- Laufen mit Daumen-Joystick oder WASD, wackelnder Stapel, Pflanzen wachsen nach
- Sounds, Vibration, Einstellungen mit „Neu anfangen“
- Speichern alle 5 Sekunden und bei wichtigen Ereignissen. Alte Spielstände laden weiter, Stand und Verkäufer gelten dann als gebaut.

## Aussehen
- Zielrichtung: hell, bunt, voller Pflanzen, wie die Sammel-und-Verkauf-Werbung, aber alles eigenständig
- Blätter an Bäumen und Hecken, Marktplatz, Laternen, Blumenfässer, Zaun, Zypressen, wärmeres Licht
- Der Strohhut ist nur ein Platzhalter. Wie die Hauptfigur aussieht, ist noch offen.

## Bewusst anders oder offen
- Die Schmiede kostet 100 statt 60 Münzen und kommt als Letztes.
- Es gibt keinen Händler mehr, der alles sofort kauft. Verkauft wird nur an Kunden.
- Will der vorderste Kunde Blumen und es liegen keine da, warten alle dahinter.
- Noch kein Aktionsknopf: Es gibt noch kein Werkzeug, das ihn braucht.
- Kunden laufen durch die Figur hindurch, damit niemand im Weg steht.
- Vibration geht im iPhone-Browser voraussichtlich nicht.
- Bilder pro Sekunde und Ton auf einem echten iPhone sind noch nicht gemessen.

## Testliste
1. Verstehst du ohne Erklärung, was du tun sollst?
2. Wie lange brauchst du bis zum Stand und bis zur Schmiede?
3. Merkst du den Unterschied, wenn der Verkäufer da ist?
4. Macht das Geld-Abholen Spaß oder nervt es?
5. Ist klar, wann ein Kunde Holz und wann er Blumen will?
6. Läuft es mit den neuen Bäumen noch flüssig?
7. Ist der Fortschritt nach dem Schließen und Öffnen noch da?
8. Passt das Aussehen jetzt, und was fehlt noch am meisten?

## Werte zum Drehen
- `data/player_stats.tres`: Tempo, Tragekraft, Reichweite, Schlagtempo, Wackeln
- `data/tree.tres`: Schläge pro Baum, Holzmenge, Nachwachszeit
- `data/wood.tres`, `data/flower.tres`: Preis pro Stück
- `data/customers.tres`: Bestellgröße, Abstand zwischen Kunden
- `data/stall.tres`, `seller.tres`, `flower_bed.tres`, `smithy.tres`: Kosten, Reihenfolge und Wirkung
- `data/upgrade_*.tres`: Stufen und Preise
- Spieltempo messen: `godot --headless --fixed-fps 60 --script res://tests/measure_pace.gd`
