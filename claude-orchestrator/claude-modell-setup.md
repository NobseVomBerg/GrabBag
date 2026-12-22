# Modell-Setup für Claude Code — Vorlage

Stand 22. Dezember 2026 (Opus 5.6 und Sonnet 5.6). Diese Datei
beschreibt die Aufteilung auf die Modelle, die Einstellungen und den
`CLAUDE.md`-Abschnitt. Die Agent-Dateien stehen in
`claude-agents-vorlage.md`.

Das Prinzip (starkes Modell plant und prüft, Agents führen aus) ist in
mehreren Projekten erprobt. Die Verteilung auf die 5.6-Modelle beruht auf
Messwerten vom Tag der Veröffentlichung, nicht auf eigener Erfahrung.

## So überträgst du das Setup

- **Am einfachsten:** Gib beide Vorlagen einer Claude-Session im
  Zielprojekt mit dem Auftrag: „Richte das Modell-Setup nach diesen
  Vorlagen ein. Passe Repo-Karte, Test- und Lint-Befehle und die Agents
  an dieses Projekt an.“
- **Umstieg von einer älteren Fassung:** siehe unten, „Umstieg von Fable
  als Hauptmodell“.
- **Cloud-Sessions** (claude.ai/code, Desktop-App mit Cloud-Umgebung):
  Es zählt nur, was im Repo liegt — `.claude/settings.json`,
  `.claude/agents/*.md` und der Abschnitt in `CLAUDE.md`. Ein
  `~/.claude` wird in die Container nicht übernommen.
- **Lokale CLI für alle Projekte:** Einstellungen nach
  `~/.claude/settings.json` (andere Schreibweise, siehe Schritt 1) und
  allgemein gehaltene Agents nach `~/.claude/agents/`.
  Projekt-Einstellungen gehen vor.
- **Claude Code ab 2.1.354:** Ältere Versionen kennen die 5.6-Modelle
  nicht. Prüfen mit `claude --version`, aktualisieren mit
  `claude update`.

## Die Aufteilung

| Modell | Rolle | Effort |
|---|---|---|
| Opus 5.6 | Hauptthread: Anfrage verstehen, Architektur, unklare Entscheidungen, Planung, Review | `high`; `xhigh`/`max` per `/effort` |
| Opus 5.6 | Delegiertes Nachdenken: Plan-Agent, anspruchsvolle general-purpose-Aufgaben | wie die Session |
| Opus 5.6 | Coding-Agents: Tests, fertig geplante Umsetzung | `medium` |
| Sonnet 5.6 | Routine mit klarer Prüfung: Format-Dateien, gleichförmige Änderungen in vielen Dateien | `medium` |
| Haiku 5.5 | Scout: Nachschlagen, Check-Läufe ohne Reparatur | `medium` |

Fable 5.2 hat keine feste Rolle mehr, der Advisor entfällt.

## Warum so

Artificial Analysis, Intelligence Index v5.1, API-Preise pro Aufgabe:

| | Index | Terminal-Bench 4.1 | FrontierCode-AA 2.0 | Kosten |
|---|---|---|---|---|
| Opus 5.6 max | 65 | 73,2 % | 50,9 % | $11,56 |
| Opus 5.6 xhigh | 62 | 68,7 % | 53,2 % | $3,48 |
| **Opus 5.6 high** | 61 | 67,7 % | 53,2 % | $2,20 |
| **Opus 5.6 medium** | 59 | 66,2 % | 52,9 % | $1,62 |
| Opus 5.6 low | 59 | 64,6 % | 54,3 % | $1,44 |
| Fable 5.2 max | 62 | 61,6 % | 48,8 % | $32,63 |
| Fable 5.2 high | 58 | 60,1 % | 49,1 % | $11,00 |
| Sonnet 5.6 max | 59 | 62,6 % | 48,9 % | $7,89 |
| Sonnet 5.6 high | 54 | 57,1 % | 52,4 % | $1,42 |
| **Sonnet 5.6 medium** | 49 | 52,0 % | 48,2 % | $0,74 |
| Sonnet 5.6 low | 46 | 46,0 % | 44,6 % | $0,56 |
| Haiku 5.5 high | 26 | 22,7 % | 23,2 % | $0,84 |
| **Haiku 5.5 medium** | 22 | 15,2 % | 16,1 % | $0,46 |

Fett: die Stufen in diesem Setup. Mit den Indexwerten der Fassung vom
November sind die Zahlen nicht vergleichbar, dort stand Fable 5.2 high
noch bei 62. Zeiten pro Aufgabe gibt es für die 5.6-Modelle noch nicht.

- **Opus statt Fable im Hauptthread:** Opus 5.6 liegt schon auf `low`
  gleichauf mit Fable 5.2 high und kostet rund ein Achtel. Opus `max`
  schlägt Fable `max` für gut ein Drittel des Preises. Vorn liegt Fable
  `max` nur noch in Einzelwertungen, am deutlichsten bei HLE-Diamond
  (80,2 % gegenüber 75,9 %).
- **`high` als Standard:** 2 Punkte mehr als `medium` für 58 Cent.
  `xhigh` bringt noch einen Punkt für 58 % Aufpreis, `max` weitere drei
  für mehr als das Dreifache. Für den schwersten Fall lohnt `max`
  trotzdem: Es kostet etwa so viel wie bisher Fable `high`. Beim reinen
  Coden (FrontierCode-AA) bringt mehr Effort nichts Messbares, bei langen
  Terminal-Aufgaben schon.
- **Opus `medium` für die Coding-Agents:** Im Index gleichauf mit Sonnet
  `max`, bei beiden Coding-Tests besser, für rund ein Fünftel der Kosten.
  `low` wäre fast gleich gut und etwas billiger; `medium` ist die Stufe,
  mit der Anthropic anzufangen empfiehlt.
- **Sonnet nur auf `medium` oder `low`:** Dort kostet es etwa die Hälfte
  von Opus. Ab `high` ist Opus `low` zum gleichen Preis besser. Reicht
  Sonnet `medium` nicht, auf Opus wechseln statt den Effort zu erhöhen.
- **Haiku nur für den Scout, auf `medium`:** Pro Token kostet es ein
  Zwanzigstel von Sonnet (bis 100.000 Tokens Eingabe) und schreibt
  schnell (rund 230 Tokens/s). Das zählt beim Nachschlagen, wo viel
  gelesen und wenig gedacht wird. Bei mehrstufigen Aufgaben kehrt sich
  der Vorteil um: Haiku `high` ist dort teurer als Sonnet `medium` und
  halb so gut.
- **Preise pro Million Tokens (Eingabe/Ausgabe):** Fable $8/$40,
  Opus $4/$20, Sonnet $2/$10, Haiku $0,10/$0,50.

## Schritt 1: Einstellungen

Im Projekt, `.claude/settings.json`:

```json
{
  "model": "opus",
  "effortLevel": "high"
}
```

Für alle Projekte, `~/.claude/settings.json`. Dort ignoriert Claude Code
ein `effortLevel` auf oberster Ebene für alle aktuellen Modelle, es muss
je Modell gesetzt sein:

```json
{
  "model": "opus",
  "modelSettings": {
    "claude-opus-5-6": { "effortLevel": "high" }
  }
}
```

Dasselbe schreibt `/effort high`, mit Enter bestätigt.

## Schritt 2: Abschnitt für `CLAUDE.md`

Agent-Liste und Scout-Zeile an das Projekt anpassen. Ohne eigene Agents:
Explore mit `model: "haiku"` statt scout-agent, die Coding-Delegation an
general-purpose.

```markdown
## Model routing

Split by what each model is best at:

- **Opus** is the main thread (`.claude/settings.json`, effort `high`):
  understanding the request, architecture, ambiguous calls, planning,
  review. `/effort xhigh` for hard architecture or debugging work, `max`
  only by exception.
- **Opus at `medium`** runs the coding agents in `.claude/agents/`. They
  work in their own context, so the main thread stays free for planning
  and review.
- **Sonnet at `medium`** takes routine work with a clear check: files with
  a fixed format, the same edit across many files. Half of Opus's price.
- **Haiku** runs scout-agent: cheap and fast for bounded lookups, far
  behind on multi-step agentic work.

Hand coding work to the agents instead of doing it on the main thread:

- **test-agent** — writing/running/fixing the test suite.
- **implementer-agent** — executing a plan the main thread already fully
  specified (files, changes, decisions all made). Only once nothing
  ambiguous is left to decide.
- <further domain agents of this project>

Send lookups to **scout-agent** instead of the built-in Explore: where
something is defined or used, what a spec or log says, what git history
shows — and plain check runs (lint, tests, a branch's CI status) that
report rather than fix.

Use them proactively when a request matches. Small edits stay on the main
thread: a brief costs more than the change. Once a larger change is fully
planned, hand it to implementer-agent.

### Which model for a call without its own agent

- Built-in agents inherit the main model and the session's effort. That is
  right for Plan and judgment-heavy general-purpose work.
- Set `model: "sonnet"` for routine general-purpose work, and use
  scout-agent instead of Explore. Workflow `agent()` calls: set
  `opts.model` the same way.
- If Sonnet at `medium` is not enough, use Opus instead of raising
  Sonnet's effort: from `high` on it costs as much as Opus and does worse.
- Haiku only through scout-agent, and nothing that writes code.
- No `model: "fable"` on any Agent or Workflow call unless the user asks
  for it.
- When an agent hands work back because the same failure came back twice,
  take it over on the main thread instead of sending it out again
  unchanged.
- After a run with several agents, report their token counts per model
  (each Agent result carries its count).
```

## Schritt 3: Agents

Siehe `claude-agents-vorlage.md`.

## Umstieg von Fable als Hauptmodell

Für Projekte, die nach der Fassung vom November 2026 eingerichtet sind:

1. `.claude/settings.json`: `model` auf `opus`, `advisorModel` und den
   Eintrag für `claude-opus-5-5` löschen.
2. `CLAUDE.md`: den Abschnitt „Model routing“ samt „Keep Fable on the
   main thread“ durch den aus Schritt 2 ersetzen.
3. `.claude/agents/*.md`: `test-agent` und `implementer-agent` auf
   `model: opus`, `effort: medium`; Fach-Agents auf `effort: medium`;
   `scout-agent` auf `effort: medium`. In allen den Advisor-Abschnitt
   durch „When you are stuck“ aus der Vorlage ersetzen, im `scout-agent`
   ersatzlos streichen.
4. `~/.claude/settings.json` auf `advisorModel` und ein `effortLevel`
   auf oberster Ebene prüfen (siehe Schritt 1).

## Verbrauch prüfen und begrenzen

- **Überwachen:** `/usage` zeigt den Verbrauch je Modell, den Anteil der
  Subagents und — bei aktivem Guthaben — die Monatsausgaben gegen das
  Limit. `/tasks` nennt Modell und Effort der laufenden Agents.
- **Harte Obergrenze:** das monatliche Ausgabenlimit für
  Nutzungsguthaben unter claude.ai › Einstellungen › Nutzung
  (`/usage-credits` öffnet die Seite).
- **Fable nur bewusst:** Zeigt `/model` neben Fable „Requires usage
  credits“, läuft es über Nutzungsguthaben (echtes Geld) statt übers
  Abo-Kontingent. In nicht-interaktiven Läufen (`-p`, Agent SDK) wird
  ohne Nachfrage abgerechnet.
- **Fast Mode** (bis zu 2,5-mal schneller, doppelter Preis) läuft bei
  Pro/Max über Nutzungsguthaben: aus lassen, bei Bedarf `/fast` pro
  Session. Für Opus 5.6 ist er auf Anthropics eigener Plattform erst
  angekündigt.

## Erkenntnisse und Stolperfallen

- **Der Advisor wird abgeschaltet:** für Abos und Console-Konten am
  5. Januar 2027. Anthropic empfiehlt stattdessen ein einzelnes starkes
  Modell. Agents, die festhängen, geben die Arbeit jetzt an den
  Hauptthread zurück.
- Die Aliase `opus`, `sonnet`, `haiku`, `fable` folgen der neuesten
  Version, die Claude Code kennt. In Enterprise-Organisationen bleibt der
  Standard Opus 5.5, bis die Organisation Opus 5.6 freigibt.
- **`modelSettings` folgt dem Alias nicht:** Der Schlüssel ist eine feste
  ID (`claude-opus-5-6`). Nach dem nächsten Modellwechsel gilt er nicht
  mehr, und das neue Modell läuft auf seinem Standard, zurzeit `medium`.
- `max` lässt sich nicht speichern (`effortLevel` und `modelSettings`
  gehen bis `xhigh`), nur per `/effort max` pro Session oder als
  `effort: max` im Agent-Frontmatter.
- **`/effort` wirkt auch auf Agents:** Agents ohne eigenes `effort`
  übernehmen auf dem Hauptmodell die in der Session gewählte Stufe. Nach
  `/effort max` läuft also auch der Plan-Agent auf `max`. Deshalb steht
  `effort` in jeder Agent-Datei; für eingebaute Agents legt es bei Bedarf
  die Umgebungsvariable `CLAUDE_CODE_SUBAGENT_EFFORT` fest.
- Agent-Frontmatter: `name`, `description`, `tools`, `disallowedTools`,
  `model` (Alias, volle ID oder `inherit`), `effort` und weitere. Die
  `description` muss gültiges YAML sein: kein `: ` in ungequotetem Text.
- Neue oder geänderte Agent-Dateien erkennt Claude Code nach wenigen
  Sekunden. Fehlt ein neuer Agent trotzdem, Claude Code neu starten.

## Quellen

- [Claude Opus 5.6 and Sonnet 5.6 (Anthropic)](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)
- [Opus 5.6 vs. Fable 5.2 (Artificial Analysis)](https://artificialanalysis.ai/de/models/releases/comparisons/claude-opus-5-6-vs-claude-fable-5-2)
- [Opus 5.6 vs. Sonnet 5.6 (Artificial Analysis)](https://artificialanalysis.ai/de/models/releases/comparisons/claude-opus-5-6-vs-claude-sonnet-5-6)
- [Sonnet 5.6 vs. Haiku 5.5 (Artificial Analysis)](https://artificialanalysis.ai/de/models/releases/comparisons/claude-sonnet-5-6-vs-claude-haiku-5-5)
- [Model configuration (Claude Code Docs)](https://code.claude.com/docs/en/model-config.md)
- [Subagents (Claude Code Docs)](https://code.claude.com/docs/en/sub-agents.md)
- [Advisor tool, abgekündigt (Claude Code Docs)](https://code.claude.com/docs/en/advisor.md)
- [Manage costs (Claude Code Docs)](https://code.claude.com/docs/en/costs.md)
