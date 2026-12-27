# Fortschritt

- [x] Meilenstein 0: Grundlage
- [ ] Meilenstein 1: Laufen und Sammeln (gebaut, wartet auf Rückmeldung vom Spielen)
- [ ] Meilenstein 2: Verkaufen und Ausbauen

## Meilenstein 1: was drin ist
- Figur mit Lauf- und Hackbewegung, Kamera folgt weich
- Joystick dort, wo der Daumen aufsetzt, am Computer WASD oder Pfeiltasten
- 24 Bäume: wackeln, fallen mit Staub, wachsen nach 12 Sekunden nach
- Holz fliegt im Bogen auf den Stapel, der Stapel wackelt, Obergrenze 10
- Überzähliges Holz bleibt liegen und lässt sich später holen

## Aussehen (läuft gerade)
- [x] Animierte Platzhalter-Figur mit Axt (KayKit, CC0)
- [x] Garten mit Bäumen, Hecken, Blumen, Pflasterweg, Wasser und Verkaufsstand
- [x] Licht und Farben
- [ ] Anzeige und Menüs im gleichen Stil (mit Meilenstein 2)
- Zielrichtung: hell, bunt, voller Pflanzen, wie die Sammel-und-Verkauf-Werbung, aber alles eigenständig

## Bewusst anders oder offen
- Die gelbe Ablage ist nur ein Testhilfsmittel, damit man den Stapel leeren kann. Der Händler ersetzt sie in Meilenstein 2.
- Noch kein Aktionsknopf: Es gibt noch kein Werkzeug, das ihn braucht.
- Sounds und Vibration kommen laut Plan erst in Meilenstein 2.
- Bilder pro Sekunde auf einem echten iPhone sind noch nicht gemessen.

## Testliste
1. Lädt das Spiel, und wie lange dauert es?
2. Folgt die Figur dem Daumen direkt genug? Zu schnell, zu langsam?
3. Fühlt sich das Hacken gut an? Drei Schläge pro Baum: zu viel, zu wenig?
4. Wackelt der Stapel schön oder nervt es?
5. Ist sofort klar, dass der Stapel voll ist?
6. Läuft es flüssig, auch mit vollem Stapel?
7. Will man noch einen Baum fällen, obwohl es kein Ziel gibt?

## Werte zum Drehen
- `data/player_stats.tres`: Tempo, Tragekraft, Reichweite, Schlagtempo, Wackeln
- `data/tree.tres`: Schläge pro Baum, Holzmenge, Nachwachszeit
