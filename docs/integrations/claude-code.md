# Claude Code integration

This guide configures [Claude Code](https://claude.com/claude-code) to read this vault as persistent memory and to keep it in sync automatically across devices.

## 1. Tell Claude Code about the vault

Add a `MEMORY.md` file under your project's Claude Code memory directory:

```
~/.claude/projects/<your-project>/memory/MEMORY.md
```

Minimal content:

```markdown
# AI Memory System

Vault: /absolute/path/to/your/vault

## On session start
1. Read memory-ai/onboarding.md
2. Read memory-ai/index.md
3. Read projects/project-index.md
4. Read the relevant project file
5. Read recent sessions for that project

## On session end
- Write a session note in sessions/YYYY-MM-DD-claude-code-<topic>.md
- Update the project file if state changed
```

## 2. Auto-pull on session start (recommended)

Add a `SessionStart` hook to `~/.claude/settings.json` so every Claude Code session begins with a fresh vault:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "git -C /absolute/path/to/your/vault pull --rebase --autostash origin main 2>&1 | grep -E '^(Updating|Fast-forward|Already|CONFLICT|error|fatal)' | head -3 || true"
          }
        ]
      }
    ]
  }
}
```

- Silent on success (no output if there's nothing to update).
- Only prints lines on real changes or errors, so it never clutters your terminal.
- Runs before Claude reads any project file, so the AI sees the latest state from every device.

## 3. macOS: why a hook beats a launchd background agent

A natural instinct is to schedule the sync via `launchd` so it runs every few minutes whether or not Claude Code is open. **On modern macOS this does not work out of the box** because of Apple's TCC (Transparency, Consent and Control) protection:

- `~/Documents` is a protected location.
- A `launchd` LaunchAgent that runs `/bin/bash` against a script under `~/Documents` is blocked with `Operation not permitted`.
- Granting Full Disk Access to `/bin/bash` solves it, but you then grant FDA to *every* bash script on the machine — a security regression.

The `SessionStart` hook avoids the problem entirely: Claude Code already has the access it needs, and it triggers exactly when memory matters (the moment a new AI session begins).

If you genuinely need true background sync (every N minutes, regardless of whether any AI is open), you have two practical options on macOS:

1. Use the **Obsidian Git** community plugin inside Obsidian — Obsidian runs in user context and is not TCC-blocked.
2. Grant Full Disk Access to `/bin/bash` and use a LaunchAgent (not recommended).

## 4. Windows: scheduled task

Windows is not affected by TCC, so the scheduled task approach works cleanly:

```powershell
powershell -ExecutionPolicy Bypass `
  -File "<vault>\scripts\install-windows-task.ps1"
```

This registers a Task Scheduler entry that runs `sync.ps1 auto` every 5 minutes.

You can still add the `SessionStart` hook on top — they don't conflict, and the hook guarantees freshness at the moment a session begins.

## 5. Pushing your work

Auto-pull at session start is safe. Auto-push at session end is a deliberate choice: you may not want every keystroke shipped to a shared branch.

Recommended pattern:

- **Auto-pull** via the hook (always).
- **Manual push** at the end of a meaningful session: ask Claude Code to "close the session", which writes the session note, then run:
  ```bash
  bash <vault>/scripts/sync.sh push "Session: short description"
  ```
  or, on Windows:
  ```powershell
  <vault>\scripts\sync.ps1 push "Session: short description"
  ```

## 6. Multi-AI coordination

This vault is designed for use with multiple AI tools simultaneously (Claude Code, Codex, Cursor, ChatGPT, etc.). Some practical rules:

- **Pull before editing.** Every AI should `git pull --rebase --autostash` before its first write.
- **Concurrent writes are safe in `sessions/` and `memory-ai/inbox/`** — each note is a unique file with a timestamp in the name.
- **Stable files** (project files, indexes, voice files) should be edited by one AI at a time. If you expect contention, drop a `path/to/file.md.lock` next to the file with `origin` and timestamp; remove it when done.
- **Commit messages** should identify the AI that ran the session: e.g. `docs(claude-code): ...`, `docs(codex): ...`, `docs(cursor): ...`.

For a deeper protocol on cross-AI handoffs (an inbox where any AI can leave distilled memory for another to pick up), see `memory-ai/inbox-protocol.md` if your vault uses it.
