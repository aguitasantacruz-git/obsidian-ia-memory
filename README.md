# 🧠 Obsidian AI Memory — Universal Persistent Memory System

> One vault. Every AI. Every device. One source of truth.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-blue)]()
[![Obsidian](https://img.shields.io/badge/Obsidian-compatible-purple)](https://obsidian.md)

---

## What is this?

**Obsidian AI Memory** is an open system that uses [Obsidian](https://obsidian.md) as a **universal operational memory** shared across all your AI tools and platforms:

- ✅ Claude Code
- ✅ Codex / GitHub Copilot
- ✅ Claude (web / API)
- ✅ ChatGPT / Custom GPTs
- ✅ Cursor, Windsurf, Cline
- ✅ Any AI that can read Markdown

**Result:** Every AI you use reads the same context, continues where you left off, and updates the same shared memory — regardless of platform, device, or model.

---

## How it works

```
┌─────────────────────────────────────────────────┐
│              Your Obsidian Vault                │
│                                                 │
│  memory-ai/       → AI onboarding + protocols  │
│  projects/        → One file per active project │
│  sessions/        → Chronological work logs     │
│  agents/          → AI configs + prompts        │
│  _templates/      → Reusable note templates     │
└────────────────────┬────────────────────────────┘
                     │ reads + writes
          ┌──────────┼──────────┐
          ▼          ▼          ▼
    Claude Code    Codex      Claude
    Cursor         ChatGPT    Windsurf
    (any AI)       (any AI)   (any AI)
```

Every AI session starts by reading the vault and ends by writing back a session note. No more lost context between conversations.

---

## Quick Install (5 minutes)

### Windows
```powershell
# Run as Administrator
.\scripts\install.ps1
```

### macOS / Linux
```bash
bash scripts/install.sh
```

The installer will:
1. Ask for your vault name and path
2. Create the full folder structure
3. Copy all templates
4. Generate your starter files
5. Optionally init a Git repo

---

## Manual Setup

### 1. Install Obsidian
Download from [obsidian.md](https://obsidian.md/download)

### 2. Create your vault folder
```bash
# Choose any name and path you prefer
mkdir ~/Documents/my-knowledge
```

### 3. Open as vault in Obsidian
`Open folder as vault` → select your folder

### 4. Configure Claude Code
Create `.claude/projects/{your-project}/memory/MEMORY.md`:

```markdown
# AI Memory System

Vault: /path/to/your/vault

## On session start
1. Read memory-ai/index.md
2. Read projects/project-index.md
3. Read relevant project file
4. Read recent sessions

## On session end
- Write session note: sessions/YYYY-MM-DD-ai-project-name.md
- Update project file if state changed
- git pull && git push (if using Git sync)
```

---

## File Structure

```
your-vault/
│
├── 📄 README.md                    ← This file
│
├── 📁 memory-ai/                   ← Core AI memory
│   ├── index.md                    ← Master index (AI reads this first)
│   ├── onboarding.md               ← AI session start protocol
│   ├── protocol.md                 ← Rules for reading/writing memory
│   ├── devices.md                  ← Your devices and paths
│   └── external-sources.md        ← Memory files from other AI tools
│
├── 📁 projects/                    ← One file per project
│   └── project-index.md           ← Master project list
│
├── 📁 sessions/                    ← Work logs (auto-generated)
│   └── .gitkeep
│
├── 📁 agents/                      ← AI configurations + prompts
│   └── .gitkeep
│
├── 📁 _templates/                  ← Copy these to start new notes
│   ├── session.md
│   └── project.md
│
└── 📁 scripts/                     ← Automation
    ├── install.ps1                 ← Windows installer
    ├── install.sh                  ← macOS/Linux installer
    └── sync.ps1                    ← Git sync helper
```

---

## AI Session Protocol

### Starting a session
Paste this into any AI tool:

```
You are working within a persistent memory system backed by Obsidian.

Vault location: /path/to/your/vault

MANDATORY READING (in order):
1. memory-ai/onboarding.md
2. memory-ai/index.md
3. projects/project-index.md
4. The specific project file
5. Recent sessions for this project

DO NOT touch any files until you have read the memory.
Report what active projects you see, then wait for instructions.
```

### Ending a session
Tell the AI:
```
Close the session
```

The AI will:
- Summarize what was done
- Write a session note
- Update the project file
- Sync the vault (if Git configured)

---

## Git Sync (optional but recommended)

Syncing your vault via Git lets you continue work across multiple devices.

```bash
cd /path/to/your/vault
git init
git remote add origin https://github.com/YOUR_USER/my-knowledge.git
git push -u origin main
```

Then before each session:
```bash
git pull --rebase --autostash origin main
```

After each session:
```bash
git add -A
git commit -m "Session: brief description"
git push
```

> **Note:** Never store secrets, API keys, or `.env` files in the vault.

---

## Multi-device Setup

Edit `memory-ai/devices.md` to register your devices:

```markdown
| Device     | OS      | Vault path                          | Status |
|------------|---------|-------------------------------------|--------|
| My Laptop  | Windows | C:\Users\YOU\Documents\my-knowledge | Active |
| My Mac     | macOS   | /Users/YOU/Documents/my-knowledge   | Active |
```

Each device clones the same Git repo and works from the same vault.

---

## Multi-user / Team Setup

If you want to share memory with a colleague:

1. Create a shared private GitHub repo
2. Each person clones it
3. Work on personal branches for sessions
4. Merge decisions + project state to `main`

```bash
git checkout -b sessions/my-name
# ... work ...
git add -A && git commit -m "Session"
git push origin sessions/my-name
# Merge important updates to main
```

---

## Contributing

This is an open system. Contributions welcome:

- 📝 Better templates
- 🤖 AI-specific integration guides (Cursor, Windsurf, etc.)
- 🐚 Shell scripts for other platforms
- 🌍 Translations
- 💡 New use cases

Please open an issue or PR.

---

## License

MIT — use freely, modify, share, contribute.

---

## Credits

Built to solve a real problem: AI tools forget everything between sessions.  
This system makes memory persistent, portable, and shared.
