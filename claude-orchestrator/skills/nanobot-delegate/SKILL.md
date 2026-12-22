---
name: nanobot-delegate
description: Delegate a well-scoped task (lookup, analysis, clearly specified code change, build/test run) to the local nanobot agent, which runs Sonnet, Haiku or a local model on the owner's API key, then review its result. Use instead of a Sonnet or Haiku subagent (built-in, or a project agent whose model is sonnet or haiku, such as scout-agent), and when the user asks to hand work to nanobot ("an Nanobot delegieren", "lass Nanobot das machen").
---

# Delegate a task to nanobot

nanobot is a separate agent with its own models, billed to the owner's API key instead of the Claude subscription. Claude Code stays responsible: it writes the brief, runs nanobot, checks the result and commits per project rules.

## Machine setup

The owner's `~/.claude/CLAUDE.md` names, per machine:
- the nanobot checkout (`<nanobot>`, e.g. `C:\Projects\nanobot`); nanobot runs from its venv: `<nanobot>\.venv\Scripts\nanobot.exe` and `python.exe` on Windows, `<nanobot>/.venv/bin/` elsewhere;
- which presets take which work (`Sonnet`, `Haiku`, optionally a local model preset).

If the CLAUDE.md does not name them, ask the owner once instead of guessing. `delete_sessions.py` lies next to this file, in the skill's base directory.

## Hard rules

- Never read, print, grep or copy `~/.nanobot/config.json` (or any `config.json*` in `~/.nanobot`). It may hold API keys. The owner tells you any setting you need.
- Never pass `--workspace` / `-w` or `--config`. With `-m`, `--workspace` replaces the agent workspace and nanobot writes its templates (`SOUL.md`, `USER.md`, `AGENTS.md`, `HEARTBEAT.md`, `memory/`, `prompts/`, `skills/`, a git store) into that folder. The agent workspace stays `~/.nanobot/workspace`; projects are addressed by absolute path in the brief (`tools.restrictToWorkspace` must be `false` for that).
- No symlinks or junctions into the workspace: they add nothing and the workspace policy resolves them anyway.
- nanobot never commits, pushes, `svn commit`s or reverts. Committing is Claude Code's job after review, and only where the project's own rules allow it.
- Windows has no shell sandbox for nanobot: it runs with the owner's file rights. Keep the scope in the brief explicit.

## When to delegate (owner's standing rule)

Work that would otherwise go to a Sonnet or Haiku subagent goes to nanobot instead, with the matching preset. For a project agent, the `model` in its file decides, not its name. Opus/Fable work (planning, ambiguous decisions, review, and agents with `model: opus`) stays in Claude Code.

| Preset | Use for |
|---|---|
| `Sonnet` | Well-scoped coding: a fully specified change (files, behavior, decisions made), writing/fixing tests, running a build and fixing its errors |
| `Haiku` | Bounded lookups: where something is defined or used, what a doc/log says, summaries, plain check runs that report rather than fix |

A local model preset takes over only what the owner's CLAUDE.md assigns to it.

Keep it in Claude Code (or its own subagents) when the task:
- needs version control (commit messages, SVN/git operations), hardware, or Claude Code's MCP tools, which nanobot does not have;
- needs the owner's answer mid-task, or a design decision is still open;
- fails the context check below.

## Context check before delegating

nanobot uses the preset's context window (200k tokens for Sonnet/Haiku; local models often far less), a single tool result is cut at 16,000 characters (it then reads files in pieces), and long sessions get compacted. Estimate before delegating:

1. Sum the size of the files nanobot must read (`(Get-ChildItem <paths> -Recurse -File | Measure-Object Length -Sum).Sum`); about 4 characters per token.
2. Delegate if what it must read stays under about half the context window (~400 KB of text at 200k), leaving room for its reasoning, tool output and the answer.
3. Bigger: split into several briefs with narrower scope (separate sessions), or keep it here. Never hand over "read the whole project".

## Brief

Write the brief to a file in the scratchpad (avoids quoting problems), in this shape:

```
Projekt: <absoluter Pfad>
Lies zuerst <Pfad>\CLAUDE.md und <Pfad>\AGENTS.md (falls vorhanden) und halte dich an deren Regeln.

Aufgabe: <was genau, mit absoluten Pfaden>
Erlaubt zu ändern: <Dateien/Verzeichnisse>  (oder: "Nichts ändern, nur lesen.")
Nicht anfassen: Versionskontrolle (kein git/svn commit, revert, push), Dateien außerhalb des Projekts, <Weiteres>
Fertig ist es, wenn: <Kriterium, z. B. Build läuft ohne Fehler>

Antworte am Ende mit: geänderte Dateien (absolute Pfade), was du jeweils geändert hast, was du geprüft hast (Befehl + Ergebnis), offene Punkte.
```

nanobot does not load the project's `CLAUDE.md`/`AGENTS.md` on its own in this mode (only the agent workspace's), hence the first line.

## Run

Run it in the background (tasks can take minutes) with its own session per task:

```powershell
$brief = Get-Content -Raw '<scratchpad>\nanobot-brief.md'
& '<nanobot>\.venv\Scripts\nanobot.exe' -m $brief --session 'claude:<projekt>-<kurzname>' --no-markdown
```

- `--session claude:<projekt>-<kurzname>`: one conversation per task; reuse the same key for a follow-up ("korrigiere X") so nanobot keeps its context. The `claude:` prefix marks it as a delegation session for the cleanup.
- Model choice: before the brief, always send `-m '/model <preset>' --session <key>` to the same session key; it is a local command without a model request and sticks to that session only. `-m '/model'` lists the presets.
- A model error is printed as a failure notice and the exit code is 1.
- A run without a final report has failed, whatever the exit code. Keep briefs small enough to finish without a context compaction; after a failure prefer a fresh session key with a brief that states the current state.
- Exit code ≠ 0 or a provider error → report it to the owner; do not retry in a loop.
- Before the first run of a task, do the session cleanup (section "Session cleanup").
- A running WebUI/gateway is not needed. If the owner reports conflicts with an open WebUI, ask them to close it.

## Review

1. Check what actually changed: `git status` + `git diff`, or `svn status` + `svn diff`. Compare with nanobot's own report; changes outside the allowed scope are a finding to report and undo only with the owner's OK.
2. Read the diff like a code review against the project rules (CLAUDE.md/AGENTS.md, generated-code markers, naming).
3. Re-run the check from the brief yourself (build, tests) instead of trusting nanobot's report.
4. Fix small issues yourself or send a follow-up to the same session; then commit only as the project allows.
5. Clean up nanobot sessions (see "Session cleanup" below): your own session once the task is done and no follow-up is planned, plus leftover delegation sessions.
6. Tell the owner briefly: task, nanobot session key, result, what you corrected, commit status, whether the session was deleted.

## Session cleanup

Every session with new messages that has been idle for `agents.defaults.idleCompactAfterMinutes` (default 15) gets summarized by the model once a gateway runs (`nanobot webui` or `nanobot gateway`); without a gateway nothing happens until the next start, and then all idle sessions are summarized at once. Large delegation sessions make that expensive. So delegation sessions (`claude:` prefix) are deleted; sessions created in the WebUI (`websocket:`), `cli:direct` and `dream:` are never touched.

Run this before a delegation and after the review:

```powershell
$running = Get-CimInstance Win32_Process -Filter "Name like 'python%' or Name like 'nanobot%'" | Where-Object CommandLine -match 'nanobot'
$cleanup = '<skill base directory>\delete_sessions.py'
$py = '<nanobot>\.venv\Scripts\python.exe'
if ($running) { 'nanobot is running: no cleanup' } else {
  & $py -I $cleanup 'claude:' --idle-minutes 60 --apply           # leftovers, also from other Claude sessions
  & $py -I $cleanup 'claude:<projekt>-<kurzname>' --apply         # after the review only: your finished task
}
```

- Only while no nanobot process runs at all: a running gateway or another session's `-m` run could write a deleted session back, or lose its own.
- `--idle-minutes 60` keeps sessions another Claude session may still continue; your own finished task is deleted right away.
- If nanobot is running, skip the cleanup and tell the owner the key of your session; never stop nanobot processes yourself.
- Without `--apply` the script only lists what it would delete.

Note: nanobot's "dream" memory consolidates sessions into its long-term memory; delegated tasks end up there too.
