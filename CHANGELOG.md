# Änderungen

Was sich an den Vorlagen geändert hat, das Neueste zuerst. Jeder Eintrag nennt den Ordner: Wer eine Vorlage
kopiert hat, sieht so, ob sich daran etwas getan hat.

Releases heißen nach Jahr, Monat und laufender Nummer (`2026.11.0`) und bündeln die Einträge seit dem letzten
Release. Die Nummer sagt nichts über Kompatibilität: Die Ordner sind unabhängig voneinander.

## 2026.12.1 (2026-12-22)

### 2026-12-22

#### Neu

- **3d-print/treasure-chest-4-colors:** Fertiges Bambu-Studio-Projekt `treasure-chest-4-colors.3mf` mit
  zugewiesenen Farben und Druckeinstellungen (Profil für Bambu Lab X2D, 0,4-mm-Düse). Die Standardwerte sind jetzt
  probegedruckt. Die README vergleicht Druckzeit und Filamentverbrauch (mit zwei Düsen gut 5,5 statt 9 Stunden)
  und erklärt, was am Druck zu sehen ist. Als Scharnierstift passt auch eine massive 2,5-mm²-Kupferader.

#### Geändert

- **3d-print:** Der Ordner steht jetzt unter CC BY-NC-SA 4.0 statt MIT (`3d-print/LICENSE`): Namensnennung, keine
  kommerzielle Nutzung, Weitergabe unter gleichen Bedingungen. Gewerbliche Nutzung, auch der Verkauf von Drucken,
  nur nach Absprache. Die Fassung aus Release 2026.12.0 bleibt unter MIT nutzbar. Am Modell ändert sich nichts.
- **3d-print/treasure-chest-4-colors:** Umbenannt, bisher `3d-print/schatzkiste`. Das Skript heißt jetzt
  `treasure-chest-4-colors.scad`, die Druckdateien `treasure-chest-1-body.stl`, `-2-straps`, `-3-motif` und
  `-4-accents`, passend zu den Werten des Parameters `part`.

## 2026.12.0 (2026-12-22)

### 2026-12-22

#### Neu

- **3d-print/schatzkiste:** Neuer Bereich 3D-Druck mit einer parametrischen Schatzkiste als OpenSCAD-Modell
  (`schatzkiste.scad`, Standardgröße 80 × 50 × 50 mm): gewölbter Deckel, Scharnier mit einem Stück
  1,75-mm-Filament als Stift, Schnappverschluss, Anschlag für den offenen Deckel. Druckt ohne Stützen und
  ohne Schrauben. Für Mehrfarbdruck in bis zu vier Farben (Grundfarbe, Bänder, Motiv, Akzente) liegt je Farbe
  eine STL in `stl/`.

#### Geändert

- **claude-orchestrator:** Neue Aufteilung für Opus 5.6 und Sonnet 5.6 (`claude-modell-setup.md`,
  `claude-agents-vorlage.md`). Opus 5.6 ersetzt Fable 5.2 im Hauptthread (`high`): bei Artificial Analysis schon
  auf `low` gleichauf mit Fable `high`, für rund ein Achtel der Kosten. `test-agent` und `implementer-agent`
  laufen auf Opus `medium` statt Sonnet `max`, Fach-Agents auf Sonnet `medium`, der Scout auf Haiku `medium`.
  Der Advisor entfällt, weil Claude Code ihn am 5. Januar 2027 abschaltet; Agents, die festhängen, geben die
  Arbeit an den Hauptthread zurück.
  Wer das Setup schon übernommen hat: Schritte unter „Umstieg von Fable als Hauptmodell". Nötig ist Claude Code
  ab 2.1.354.
- **claude-orchestrator:** nanobot-Preset `Sonnet` auf Sonnet 5.6 (`nanobot-config-vorlage.json`), braucht einen
  nanobot-Stand ab dem 27.11.2026. Ob ein Agent an nanobot geht, entscheidet jetzt sein `model`, nicht sein Name
  (`nanobot-delegation.md`, `skills/nanobot-delegate/SKILL.md`).
  Wer es schon übernommen hat: Skill neu kopieren, Zeile in `~/.claude/CLAUDE.md` und Modell im Preset anpassen.

#### Behoben

- **claude-orchestrator:** Ein `effortLevel` auf oberster Ebene in `~/.claude/settings.json` ignoriert Claude Code
  für die aktuellen Modelle. Die Vorlage zeigt für diese Datei jetzt `modelSettings`.

### 2026-12-08

#### Neu

- **claude-orchestrator:** Arbeit, die sonst ein Sonnet- oder Haiku-Subagent erledigt, an nanobot abgeben, mit
  eigenem API-Key oder lokalem Modell (`nanobot-delegation.md`). Dazu der Skill `skills/nanobot-delegate/` mit
  Aufräum-Skript für alte Delegations-Sessions und eine `config.json`-Vorlage, die den Key aus einer
  Umgebungsvariablen holt (`nanobot-config-vorlage.json`).

## 2026.11.4 (2026-11-29)

### 2026-11-29

#### Neu

- **home-assistant/sungrow-steuerung:** Neue Automation „Sungrow: Backup-Reserve WR1 vor dem Wechselrichter
  auffüllen". Ist eine Backup-Reserve gesetzt, lädt ein SH-RT sie selbst mit 8–10 kW aus dem Netz nach, auch
  im „Akku halten", und kann mit einem ladenden Auto die Phasengrenze deutlich überschreiten. Die Automation
  lädt 3 Punkte unter der Reserve vorher geregelt bis zur Reserve und stellt danach den vorherigen Modus wieder
  her (`automations_sungrow.yaml`). Als Ausnahme darf sie mit bis zu „Reserve-Nachladen Leistung" laden,
  solange die stärkste Phase unter „Reserve-Nachladen Phasengrenze" bleibt: neue Helfer und der
  Template-Sensor `binary_sensor.reserve_wr1_wird_nachgeladen` (`helfer_sungrow.yaml`), neues Feld `ausnahme`
  im Skript (`scripts_sungrow.yaml`), „Zwangsladen nachregeln" und „Schutz: Phasenlast" kennen die
  Ausnahme. Die Dashboard-Karte hat einen Abschnitt „Backup-Reserve WR1" (`karte_akku_steuerung.yaml`).
  Wer die Dateien schon übernommen hat: Helfer, Skript und beide geänderten Automationen nachziehen.

## 2026.11.3 (2026-11-21)

### 2026-11-19

#### Neu

- **home-assistant/heizung:** Die Regelung unterstützt Thermostate ohne Modus „Aus" (Shelly BLU TRV, kennt nur
  „Heizen"): `heizung_raum_regeln` stellt sie zum Schließen auf ihre Mindesttemperatur, in den Zweigen „Aus"
  und „Aus wiederholen" (`scripts_heizung.yaml`). Ein Raum kann mehrere Heizkörper haben: „Heizung: Büro 1"
  ruft das Skript für einen zweiten Heizkörper ein zweites Mal auf, ohne den 2-Stunden-Timer
  (`automations_heizung.yaml`).
  Wer das Skript schon übernommen hat: beide Zweige nachziehen. Für Thermostate mit „Aus" ändert sich nichts.
- **home-assistant/heizung:** Neue Automation „Heizung: Bad OG" für einen Raum ohne Raumthermostat: Der
  Heizkörper regelt selbst, bei offenem Fenster wird er auf die Mindesttemperatur gestellt und bleibt zu, bis
  jemand wieder aufdreht (`automations_heizung.yaml`, braucht weder Skript noch Helfer).
- **home-assistant/heizung:** Neuer Raum „Heizung: Kinderzimmer" als Beispiel für einen Raum ohne
  Fensterkontakt (`fenster: []`), mit Timer und Trend-Helfer (`helfer_heizung.yaml`) und Einträgen in „Soll
  nach 2 h zurück aufs Programm" und „Raum wird trotz Aus wärmer". Die README hat dazu einen Abschnitt „Raum
  ohne Raumthermostat" und einen Hinweis zum Bluetooth-Empfang der Shelly BLU TRV.
- **home-assistant/heizung:** Neues optionales Skriptfeld `ist_sensor`: ein eigener Sensor für die
  Raumtemperatur statt der des Raumthermostats, für Räume, in denen das Raumthermostat falsch misst (Zugluft,
  Klimaanlage). „Heizung: Büro 1" nutzt dafür den Mittelwert aus zwei Fühlern (`sensor.raumtemperatur_buro_1`,
  neu in `helfer_heizung.yaml`); der Trend-Helfer von Büro 1 hat diesen Sensor jetzt als Quelle.

#### Behoben

- **home-assistant/heizung:** „Raum wird trotz Aus wärmer" meldete auch Räume, die durch Geräte, eine
  Klimaanlage oder eine offene Tür zum Nachbarraum wärmer wurden, obwohl der Heizkörper kalt war. Die Meldung
  (`automations_heizung.yaml`) und „Aus wiederholen" über den Trend-Helfer (`scripts_heizung.yaml`) verlangen
  jetzt zusätzlich, dass der Fühler am Heizkörper mindestens 0,3 °C über der Raumtemperatur liegt.
  Einschränkung: Ein Ventil, das nur leicht durchlässt und den Fühler kaum erwärmt, wird so nicht gemeldet.
  Wer die Dateien schon übernommen hat: Skript und Meldungs-Automation nachziehen.

## 2026.11.2 (2026-11-19)

### 2026-11-19

#### Neu

- **home-assistant/meldungen:** Neue Vorlage mit drei Push-Meldungen aufs Handy: Phasengrenze überschritten
  (stärkste Phase 1 Minute über 30 A), Wassermelder und Fenster bei Kälte lange offen (30 Minuten, draußen
  unter 10 °C). Die README erklärt, warum Push auch unterwegs ankommt, ohne dass Home Assistant von außen
  erreichbar ist.
- **home-assistant/heizung:** Erkennung „Raum wird trotz Aus wärmer". Ein Trend-Helfer je Raum
  (`helfer_heizung.yaml`, mehr als 0,3 °C je Stunde) zeigt, dass die Raumtemperatur steigt. Steht der
  Heizkörper dabei auf „Aus", wiederholt `heizung_raum_regeln` den Aus-Befehl auch dann, wenn der Fühler am
  Heizkörper kaum wärmer ist als der Raum (neues optionales Feld `steigt`). Hält der Zustand 30 Minuten an,
  meldet die neue Automation „Heizung: Raum wird trotz Aus wärmer" den Fall aufs Handy
  (`automations_heizung.yaml`), denn bei einem Ventil, das mechanisch nicht schließt, hilft Wiederholen nicht.
  Anzupassen: `notify.mobile_app_DEIN_HANDY` und `weather.forecast_home_assistant`.
  Wer die Dateien schon übernommen hat: Helfer, Skript und Automationen nachziehen; die vier
  Raum-Automationen übergeben zusätzlich `steigt`.

#### Behoben

- **home-assistant/heizung:** Ging ein Befehl an ein Heizkörperthermostat per Funk verloren, zeigte Home
  Assistant den neuen Zustand, der Heizkörper blieb aber im alten. Die Regelung sendet nur bei Änderungsbedarf
  und fasste deshalb nie nach. `heizung_raum_regeln` hat jetzt zwei Absicherungen, je höchstens alle 15 Minuten
  (`scripts_heizung.yaml`):
  - „Aus wiederholen": Der Heizkörper zeigt „Aus", der Raum liegt aber mindestens 1 °C über Soll und der Fühler
    am Heizkörper mindestens 0,8 °C über dem Raum.
  - „Ein wiederholen": Der Heizkörper zeigt „Heizen", der Raum liegt aber mindestens 1 °C unter Soll und der
    Fühler am Heizkörper höchstens 0,3 °C über dem Raum. Nur bei unter 15 °C Außentemperatur; dafür
    `weather.forecast_home_assistant` durch die eigene Wetter-Entität ersetzen.

  Die Raum-Automationen laufen dafür alle 5 statt alle 10 Minuten (`automations_heizung.yaml`).
  Wer die Dateien schon übernommen hat: beide Zweige, die Beschreibung und den Takt nachziehen. Ein zuerst
  veröffentlichter Zwischenstand wiederholte nur „Aus" und nur zur vollen und halben Stunde.

## 2026.11.1 (2026-11-18)

### 2026-11-18

#### Behoben

- **home-assistant/sungrow-steuerung:** „Preis-Automatik: Laden nach Plan" reagierte nur auf Zustandswechsel des
  Plans. Lehnte das Skript das Zwangsladen ab (Phasengrenze oder Netzbudget ausgeschöpft, z. B. weil ein Auto
  lädt), blieb es bis zum nächsten Wechsel ohne Ladung. Die Automation fasst jetzt alle 5 Minuten nach, solange
  der Plan laden will (`automations_preis_automatik.yaml`: neuer Trigger `nachfassen` und eine Bedingung dazu).
  Wer die Datei schon übernommen hat: Trigger, Bedingung und Beschreibung nachziehen.

## 2026.11.0 (2026-11-14)

Erstes Release mit dem gesamten Stand bis hierher.

### 2026-11-14

#### Behoben

- **home-assistant/sungrow-steuerung:** Die Preis-Automatik brach ab und lud nicht, wenn der Ladeplan einen
  Ziel-SoC unter 20 % lieferte (Fehler „Invalid value for input_number.zwangsladen_ziel_soc"). Der Helfer
  `zwangsladen_ziel_soc` erlaubt jetzt ab 5 % (`helfer_sungrow.yaml`), und „Laden nach Plan" begrenzt den Wert
  auf den Bereich des Helfers (`automations_preis_automatik.yaml`).
  Wer die Dateien schon übernommen hat: beide Änderungen nachziehen. Bei UI-Helfern das Minimum dort senken.

### 2026-11-13

#### Neu

- **home-assistant:** Erste Home-Assistant-Vorlagen: `sungrow-modbus`, `zwei-wechselrichter`,
  `sungrow-steuerung`, `ladeplan`, `pv-ueberschuss`, `heizung`, `jalousien`, `recorder` und `ha-config-git`.
- **home-assistant/senec-auswertung:** Dashboard-Ansicht für einen SENEC.Home-Speicher mit Live-Werten,
  Ladestand je Akku-Modul und Energie pro Tag. Die Tagesenergie kommt aus sechs Integral-Helfern, die die
  Leistungswerte selbst aufsummieren.

#### Geändert

- **home-assistant/zwei-wechselrichter:** Neues Bild der Energiefluss-Karte unter Last.
  `bilder/energiefluss.png` ersetzt `bilder/energiefluss_nacht.png`.
- **home-assistant (mehrere Ordner):** READMEs und Kommentare allgemeiner formuliert, Werte in den Kommentaren
  als Beispiele gekennzeichnet. Keine Änderung an der Konfiguration.

### 2026-11-12

#### Neu

- **claude-orchestrator:** Modell-Setup und Agents-Vorlage für Claude Code.
- **Lizenz:** MIT.
