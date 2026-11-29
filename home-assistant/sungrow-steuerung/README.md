# Sungrow: Hausakkus steuern und absichern

Zwei Sungrow SH-RT mit Akku, per Modbus geschaltet: **Normalbetrieb**, **Akku halten** (weder laden noch entladen)
oder **Zwangsladen aus dem Netz**. Das Skript `sungrow_akku_modus` schaltet einen Wechselrichter, die Automationen
passen die Ladeleistung laufend an und fangen Fehler ab.

<img src="bilder/akku_steuerung.png" width="420" alt="Dashboard: Akku-Steuerung mit Grenzwerten, Zustand von WR1 und Tasten für die drei Modi">

*Grenzwerte für das Zwangsladen, Zustand je Wechselrichter und Tasten für die drei Modi. Die aktive Taste ist
hervorgehoben (card_mod).*

## Was die Automationen absichern

- **Netzbudget und Phasengrenze:** Die Ladeleistung wird alle 30 s so verteilt, dass Netzbezug und stärkste Phase
  unter den eingestellten Grenzen bleiben, inklusive Haus und Auto. Reicht das nicht, greifen zwei Notbremsen.
- **Ziel-SoC:** Jeder Wechselrichter hört am Ziel auf und geht ins Halten oder in den Normalbetrieb zurück.
- **Neustart:** Nach einem Neustart von Home Assistant läuft kein Zwangsladen unbeaufsichtigt weiter.
- **Backup-Reserve:** Regler in HA und Register im Wechselrichter bleiben in beide Richtungen synchron.
- **Reserve vor dem Wechselrichter auffüllen:** Ist eine Backup-Reserve gesetzt, lädt ein SH-RT sie selbst aus
  dem Netz nach, wenn der Akku einige Punkte darunter fällt: mit 8–10 kW und auch im „Akku halten". Zusammen mit
  einem ladenden Auto kann das die Phasengrenze deutlich überschreiten (beobachtet: 20 kW Netzbezug, 33 A auf der
  stärksten Phase). Die Automation kommt dem zuvor: Liegt der Akku 3 Punkte unter der Reserve, lädt sie ihn
  geregelt bis zur Reserve und schaltet danach in den vorherigen Modus zurück.
  Reicht der Platz unter der Phasengrenze nicht, darf sie als Ausnahme trotzdem mit bis zu „Reserve-Nachladen
  Leistung" laden (z. B. 2 kW), solange die stärkste Phase unter „Reserve-Nachladen Phasengrenze" bleibt
  (z. B. 30 A). Ein Wechselrichter mit 0 % Reserve lädt nicht selbst nach.
- **Preis-Automatik:** setzt den [Ladeplan](../ladeplan/) um und lässt echten PV-Überschuss trotz Halten in den Akku.
  Scheitert das Laden an Budget oder Phasengrenze (z. B. weil ein Auto lädt), versucht sie es alle 5 Minuten erneut.

## Dateien

| Datei | Inhalt |
|---|---|
| `automations_sungrow.yaml` | 9 Automationen: Nachregeln, Notbremsen, Ziel-SoC, Neustart, Halten beenden, Backup-Reserve setzen und vor dem Wechselrichter auffüllen |
| `automations_preis_automatik.yaml` | 3 Automationen der Preis-Automatik (braucht [../ladeplan/](../ladeplan/)) |
| `scripts_sungrow.yaml` | `sungrow_akku_modus`: Modus eines Wechselrichters schalten, mit Prüfung der Übernahme |
| `helfer_sungrow.yaml` | Helfer und die Template-Sensoren „WR1/WR2 Akku-Modus", „Netz max Phasenstrom" und „Reserve WR1 wird nachgeladen" |
| `karte_akku_steuerung.yaml` | die Dashboard-Karte aus dem Bild, dazu ein Abschnitt zur Backup-Reserve WR1 (nicht im Bild) |

Voraussetzung sind die Modbus-Sensoren aus [../sungrow-modbus/](../sungrow-modbus/). Was jede Datei sonst braucht,
steht in ihrem Kopf.
