# Arbeit an nanobot delegieren — Vorlage

Stand Dezember 2026, unter Windows erprobt. Claude Code gibt Aufgaben,
die sonst ein Sonnet- oder Haiku-Subagent erledigen würde, an
[nanobot](https://github.com/HKUDS/nanobot) ab. nanobot arbeitet mit dem
eigenen API-Key (oder einem lokalen Modell) statt mit dem
Claude-Abo-Kontingent. Planung, offene Entscheidungen und Review bleiben
in Claude Code; Claude Code prüft das Ergebnis und committet selbst.

Zum Setup gehören:

| Datei | Kommt nach |
|---|---|
| [skills/nanobot-delegate/](skills/nanobot-delegate/) | `~/.claude/skills/nanobot-delegate/` |
| [nanobot-config-vorlage.json](nanobot-config-vorlage.json) | `~/.nanobot/config.json` |
| Deny-Regeln (Schritt 4) | `~/.claude/settings.json` |
| Abschnitt für `CLAUDE.md` (Schritt 5) | `~/.claude/CLAUDE.md` |

Die Pfade zur nanobot-Installation und die Aufteilung auf die Modelle
stehen nur in `CLAUDE.md`. Der Skill ist auf allen Rechnern gleich.

## Welche Arbeit an nanobot geht

Es entscheidet das Modell des Agents: Was auf Sonnet oder Haiku laufen
würde, geht an nanobot, Opus-Agents bleiben in Claude Code. Im
[Modell-Setup](claude-modell-setup.md) laufen `test-agent` und
`implementer-agent` seit Opus 5.6 auf Opus. Für sie gibt es zwei Wege:

- **Auf Opus lassen** (Standard): bessere Ergebnisse, belastet das
  Abo-Kontingent.
- **Auf `model: sonnet` stellen:** Coding läuft über nanobot und schont
  das Kontingent. Dafür kostet es API-Guthaben, und Sonnet `medium` liegt
  bei Coding-Aufgaben hinter Opus. Sinnvoll, wenn das Kontingent
  regelmäßig vor dem Zurücksetzen aufgebraucht ist.

## Schritt 1: nanobot installieren

nanobot nach seiner README in einen eigenen Ordner installieren, mit
einer venv `.venv` im Repo-Ordner (z. B. `C:\Projects\nanobot`). Es muss
nicht im `PATH` liegen: Der Skill ruft
`<nanobot>\.venv\Scripts\nanobot.exe` direkt auf.

## Schritt 2: API-Key als Umgebungsvariable

nanobot löst `${NAME}` in jedem Text der `config.json` beim Start aus
Umgebungsvariablen auf und schreibt den Wert nie zurück — auch nicht,
wenn man die Einstellungen in der WebUI ändert. Der Key steht damit in
keiner Datei, die versehentlich in ein Repo oder einen Chat gerät.

```powershell
[Environment]::SetEnvironmentVariable('NANOBOT_ANTHROPIC_API_KEY', '<dein Key>', 'User')
```

Danach Terminal und Claude-App neu starten, damit sie die Variable
sehen. Den Befehl selbst eintippen, nicht von Claude ausführen lassen.

**Nicht `ANTHROPIC_API_KEY` nehmen:** Diese Variable liest Claude Code
selbst und rechnet dann über die API ab statt übers Abo.

Eine Umgebungsvariable kann jeder Prozess des Benutzers lesen, auch eine
Shell von Claude Code. Die Deny-Regeln in Schritt 4 senken das Risiko,
schließen es aber nicht aus. nanobot selbst gibt den Variablen-Inhalt
nicht an die Shell-Befehle seines Agents weiter (feste Liste erlaubter
Variablen).

## Schritt 3: `~/.nanobot/config.json`

Die Vorlage enthält nur, was die Delegation braucht:

- Presets `Sonnet` (Sonnet 5.6) und `Haiku` (Haiku 5.5) mit
  `reasoningEffort` `medium` und 16.384 Ausgabe-Tokens;
- `tools.restrictToWorkspace: false`, damit nanobot die Projekte unter
  ihrem absoluten Pfad erreicht. Der nanobot-Workspace bleibt
  `~/.nanobot/workspace`;
- `idleCompactAfterMinutes: 15` (der Standard), siehe Stolperfallen.

Sonnet 5.6 braucht einen nanobot-Stand ab dem 27. November 2026 (Commit
`b50f23b13`). Das Modell lehnt Anfragen ab, deren früherer Verlauf
nachträglich gekürzt wurde, und erst seit diesem Stand schickt nanobot
die nötige Option mit. Geprüft am Quellcode, nicht mit einem Lauf.

Gibt es schon eine `config.json`, die Abschnitte von Hand übernehmen und
dort jeden Key durch `${…}` ersetzen. Eine echte `config.json` nie in
ein Repo kopieren, auch nicht „bereinigt“: Eine übersehene Stelle reicht.

**Optional: lokales Modell** (z. B. Ollama) als drittes Preset:

```json
{
  "providers": {
    "ollama": { "apiBase": "http://localhost:11434" }
  },
  "modelPresets": {
    "Lokal": {
      "model": "<modellname>",
      "provider": "ollama",
      "maxTokens": 4096,
      "contextWindowTokens": 32768
    }
  }
}
```

`contextWindowTokens` auf das setzen, was das Modell wirklich kann — der
Skill schätzt danach ab, ob eine Aufgabe hineinpasst.

## Schritt 4: Deny-Regeln in `~/.claude/settings.json`

Claude Code soll die nanobot-Konfiguration nie lesen oder ändern:

```json
{
  "permissions": {
    "deny": [
      "Read(~/.nanobot/config.json*)",
      "Edit(~/.nanobot/config.json*)",
      "Bash(*.nanobot/config.json*)",
      "Bash(*.nanobot\\config.json*)",
      "PowerShell(*.nanobot/config.json*)",
      "PowerShell(*.nanobot\\config.json*)",
      "Bash(*NANOBOT_ANTHROPIC_API_KEY*)",
      "PowerShell(*NANOBOT_ANTHROPIC_API_KEY*)"
    ]
  }
}
```

Bestehende `deny`-Einträge behalten und diese ergänzen.

## Schritt 5: Abschnitt für `~/.claude/CLAUDE.md`

Pro Rechner anpassen: Pfad zu nanobot und welche Arbeit an welches
Preset geht.

**Rechner ohne lokales Modell:**

```markdown
- Arbeit, die sonst an einen Sonnet- oder Haiku-Subagenten ginge (auch Projekt-Agenten mit `model: sonnet` oder `model: haiku`, z. B. scout-agent), delegierst du über den Skill `nanobot-delegate` an nanobot (Presets `Sonnet`/`Haiku`, API-Key statt Abo). nanobot liegt in `C:\Projects\nanobot`. Ausnahmen und Kontext-Check stehen im Skill; Planung, offene Entscheidungen und Review bleiben bei dir. Diese Regel geht projektspezifischen Model-Routing-Regeln für Sonnet/Haiku vor. Agenten mit `model: opus` bleiben in Claude Code.
```

**Rechner mit lokalem Modell** — zusätzlich:

```markdown
- Nachschlagen, Zusammenfassungen und Check-Läufe ohne Reparatur (sonst Haiku) gehen an das nanobot-Preset `Lokal`, solange sie in dessen Kontextfenster passen; sonst an `Haiku`. Coding bleibt bei `Sonnet`.
```

## Schritt 6: Skill kopieren

Den Ordner `skills/nanobot-delegate/` nach
`~/.claude/skills/nanobot-delegate/` kopieren. Er gilt ab der nächsten
Session.

## So läuft eine Delegation

1. Claude Code schätzt, ob die Aufgabe ins Kontextfenster passt, und
   schreibt einen Auftrag mit Projektpfad, erlaubten Dateien und
   Fertig-Kriterium.
2. Es räumt alte Delegations-Sessions auf und startet nanobot mit
   `-m <Auftrag> --session claude:<projekt>-<aufgabe>` und dem passenden
   Preset.
3. Es prüft den Diff, lässt Build und Tests selbst laufen, korrigiert
   und committet nach den Regeln des Projekts.
4. Es löscht die erledigte Session.

## Erkenntnisse und Stolperfallen

- **Nachträgliche Kosten durch Zusammenfassen:** Läuft ein Gateway
  (`nanobot webui` oder `nanobot gateway`), fasst nanobot jede Session
  mit neuen Nachrichten nach 15 Minuten Leerlauf einmal per Modell
  zusammen, ohne Größengrenze. Delegationen per `-m` laufen ohne
  Gateway; beim nächsten Start der WebUI werden dann alle auf einmal
  zusammengefasst. Bei vielen großen Sessions gab das Rate-Limits und
  einige Dollar Kosten. Deshalb löscht der Skill Delegations-Sessions
  (Präfix `claude:`) vor und nach jeder Delegation, und nur, wenn kein
  nanobot-Prozess läuft. Sessions aus der WebUI bleiben unberührt.
  `idleCompactAfterMinutes: 0` schaltet das Zusammenfassen ganz ab, auch
  für WebUI-Chats.
- **Kein `--workspace` mit `-m`:** nanobot schreibt sonst seine
  Vorlagen (`SOUL.md`, `AGENTS.md`, `memory/` …) in das Projekt.
- **Projektregeln:** Im `-m`-Modus liest nanobot `CLAUDE.md`/`AGENTS.md`
  des Projekts nicht von selbst; der Auftrag fordert es dazu auf.
- **Windows:** nanobot hat dort keine Shell-Sandbox und läuft mit den
  Rechten des Benutzers. Der Auftrag nennt deshalb genau, was geändert
  werden darf.
- **Modell pro Session:** `-m '/model Haiku' --session <key>` stellt das
  Preset nur für diese Session um, ohne Modellaufruf.
- **Fehler:** Ein Modellfehler endet mit Exit-Code 1 und einer Meldung.
  Ein Lauf ohne Abschlussbericht ist gescheitert, auch mit Exit-Code 0.
