#!/usr/bin/env bash
# Obsidian AI Memory — macOS / Linux Installer
# https://github.com/YOUR_USER/obsidian-ia-memory

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; WHITE='\033[1;37m'; GRAY='\033[0;37m'; NC='\033[0m'

ok()   { echo -e "${GREEN}✓ ${NC}$1"; }
info() { echo -e "${CYAN}  ${NC}$1"; }
warn() { echo -e "${YELLOW}⚠ ${NC}$1"; }
err()  { echo -e "${RED}✗ ${NC}$1"; exit 1; }
header() { echo -e "\n${GRAY}─────────────────────────────────────────${NC}"; echo -e "${WHITE}  $1${NC}"; echo -e "${GRAY}─────────────────────────────────────────${NC}"; }

# ── Banner ────────────────────────────────────────────────────────────────────
clear
echo ""
echo -e "${CYAN}  ╔═══════════════════════════════════════════╗"
echo -e "  ║   Obsidian AI Memory — Installer v1.0    ║"
echo -e "  ║   Universal Persistent Memory for AIs    ║"
echo -e "  ╚═══════════════════════════════════════════╝${NC}"
echo ""

# ── Vault name ────────────────────────────────────────────────────────────────
header "Step 1: Vault name"
info "This is the folder name for your Obsidian vault."
read -rp "  Vault name [my-knowledge]: " VAULT_NAME
VAULT_NAME="${VAULT_NAME:-my-knowledge}"
ok "Vault name: $VAULT_NAME"

# ── Install path ──────────────────────────────────────────────────────────────
header "Step 2: Installation path"
DEFAULT_PATH="$HOME/Documents"
info "Where should the vault be created?"
info "Default: $DEFAULT_PATH"
read -rp "  Path [$DEFAULT_PATH]: " VAULT_PATH
VAULT_PATH="${VAULT_PATH:-$DEFAULT_PATH}"
FULL_PATH="$VAULT_PATH/$VAULT_NAME"
ok "Will install to: $FULL_PATH"

# ── Confirm ───────────────────────────────────────────────────────────────────
echo ""
read -rp "  Continue? [Y/n]: " CONFIRM
[[ "$CONFIRM" =~ ^[Nn]$ ]] && warn "Installation cancelled." && exit 0

# ── Create structure ──────────────────────────────────────────────────────────
header "Step 3: Creating folder structure"

for folder in "" "_templates" "memory-ai" "projects" "sessions" "agents" "scripts"; do
    dir="$FULL_PATH${folder:+/$folder}"
    mkdir -p "$dir"
    [[ -n "$folder" ]] && ok "Created: $folder"
done

# ── Copy scripts ──────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for script in install.ps1 install.sh sync.ps1; do
    src="$SCRIPT_DIR/$script"
    dst="$FULL_PATH/scripts/$script"
    [[ -f "$src" && ! -f "$dst" ]] && cp "$src" "$dst" && ok "Copied: $script"
done

# ── Memory files ──────────────────────────────────────────────────────────────
header "Step 4: Writing memory files"

cat > "$FULL_PATH/memory-ai/onboarding.md" << 'EOF'
# AI Onboarding

This is the entry point for any AI working in this system.

## Mandatory reading (in order)
1. memory-ai/index.md
2. projects/project-index.md
3. The specific project file
4. Recent session notes for this project

## Mandatory writing (when done)
- Session note: sessions/YYYY-MM-DD-ai-project-name.md
- Update project file if state changed
- Sync: git pull --rebase && git push

## Golden rule
Obsidian is not the project — it's the operational map.
Projects live in their own folders or repos.
Obsidian holds the context needed to continue.
EOF
ok "memory-ai/onboarding.md"

cat > "$FULL_PATH/memory-ai/index.md" << 'EOF'
# Memory Index

This index connects all AI-assisted work across platforms.

## Active areas

| Area | File | Purpose |
|---|---|---|
| Projects | projects/project-index.md | Map of all active projects |
| Sessions | sessions/ | Chronological work logs |
| Protocol | memory-ai/protocol.md | Reading/writing rules |
| Devices | memory-ai/devices.md | Device list and paths |

## AI reading rules
1. Read this index
2. Read projects/project-index.md
3. Read the specific project file
4. Read recent related sessions
5. Only then act on files

## AI writing rules
1. Never store secrets, tokens, API keys, or .env
2. Never paste full chat logs
3. Summarize decisions, paths, files, and next steps
4. Link to large files instead of duplicating them
5. Record uncertainty as pending, not fact
EOF
ok "memory-ai/index.md"

cat > "$FULL_PATH/memory-ai/protocol.md" << 'EOF'
# Memory Protocol

## Goal
Any AI can continue a previous work session by reading this vault,
even if the session happened on a different platform, device, or model.

## Minimum session record
- Project name
- Objective
- Context received
- Actions taken
- Files created or modified
- Decisions made
- Final state
- Pending items
- Recommended next action

## Where to write

| Content type | Location |
|---|---|
| Session log | sessions/YYYY-MM-DD-ai-project-name.md |
| Project state | projects/YYYY-project-name.md |
| Project index | projects/project-index.md |

## Source of truth priority
1. Remote Git repo
2. Project files in Obsidian
3. Most recent session notes
EOF
ok "memory-ai/protocol.md"

cat > "$FULL_PATH/memory-ai/devices.md" << EOF
# My Devices

| Device | OS | Vault path | Status | Last seen |
|---|---|---|---|---|
| $(hostname) | $(uname -s) | $FULL_PATH | Active | $(date +%Y-%m-%d) |

## Rules
- Before working: git pull --rebase --autostash origin main
- After working: create session note + git commit + git push
- Never store secrets or .env in the vault
- Never sync .git folders via cloud storage
EOF
ok "memory-ai/devices.md"

cat > "$FULL_PATH/projects/project-index.md" << 'EOF'
# Project Index

| Project | Local path | Status | Last session |
|---|---|---|---|
| Example | /path/to/project | Active | sessions/... |

## Naming conventions
- Project file: projects/YYYY-project-name.md
- Session file: sessions/YYYY-MM-DD-ai-project-name.md
EOF
ok "projects/project-index.md"

# ── Templates ─────────────────────────────────────────────────────────────────
cat > "$FULL_PATH/_templates/session.md" << 'EOF'
---
date: YYYY-MM-DD
ai: [Claude Code / Codex / Claude / ChatGPT / ...]
project: project-name
device: device-name
---

# Session {DATE} — {PROJECT}

## Context received
- [What was asked]

## Actions taken
- [ ] Action 1

## Files created or modified
- path/to/file.ext

## Decisions made
- Decision: reason

## Final state
[Where things stand]

## Pending
- [ ] Task A

## Recommended next action
[What the next AI should do to continue]
EOF
ok "_templates/session.md"

cat > "$FULL_PATH/_templates/project.md" << 'EOF'
---
name: Project Name
status: Active
created: YYYY-MM-DD
---

# {PROJECT NAME}

## Objective
[Goal]

## Paths by device
- My Computer: /path/to/project

## Remote repository
- GitHub: https://github.com/...

## Current state
[Summary]

## Deliverables
- [Description + path]

## Pending
- [ ] Next step
EOF
ok "_templates/project.md"

# ── .gitignore ────────────────────────────────────────────────────────────────
cat > "$FULL_PATH/.gitignore" << 'EOF'
# Secrets
.env
.env.*
*.key
*.pem
secrets/
credentials.json

# OS
.DS_Store
Thumbs.db
desktop.ini

# Obsidian cache
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/cache

# Build
node_modules/
__pycache__/
*.pyc

# Large files
*.zip
*.tar.gz
*.mp4
EOF
ok ".gitignore"

# ── Claude memory template ────────────────────────────────────────────────────
cat > "$FULL_PATH/CLAUDE-MEMORY-TEMPLATE.md" << EOF
---
name: AI Memory System
description: Integration with Obsidian persistent memory
type: reference
---

# AI Memory System

Vault: $FULL_PATH

## On session start
1. Read: memory-ai/onboarding.md
2. Read: memory-ai/index.md
3. Read: projects/project-index.md
4. Read: specific project file
5. Read: recent related sessions

## On session end
- Write: sessions/YYYY-MM-DD-ai-project-name.md
- Update project file if state changed
- Run: git pull --rebase && git push
EOF
ok "CLAUDE-MEMORY-TEMPLATE.md"

# ── .gitkeep ──────────────────────────────────────────────────────────────────
touch "$FULL_PATH/sessions/.gitkeep" "$FULL_PATH/agents/.gitkeep"

# ── First session ─────────────────────────────────────────────────────────────
TODAY=$(date +%Y-%m-%d)
cat > "$FULL_PATH/sessions/${TODAY}-setup.md" << EOF
---
date: $TODAY
ai: Installer
project: system-setup
device: $(hostname)
---

# Setup Session — Obsidian AI Memory

## Actions taken
- [x] Folder structure created
- [x] Memory files written
- [x] Templates created

## Installation details
- Vault: $FULL_PATH
- Device: $(hostname)
- Date: $TODAY

## Next actions
1. Open Obsidian → "Open folder as vault" → select $FULL_PATH
2. Copy CLAUDE-MEMORY-TEMPLATE.md to your Claude Code project memory
3. Register your devices in memory-ai/devices.md
EOF
ok "First session note written"

# ── Git ───────────────────────────────────────────────────────────────────────
header "Step 5: Git (optional)"

if command -v git &>/dev/null; then
    read -rp "  Initialize a Git repository? [y/N]: " INIT_GIT
    if [[ "$INIT_GIT" =~ ^[Yy]$ ]]; then
        cd "$FULL_PATH"
        git init -q
        git add -A
        git commit -q -m "Initial setup: Obsidian AI Memory v1.0"
        ok "Git initialized + initial commit"

        read -rp "  Remote URL (leave blank to skip): " GIT_REMOTE
        if [[ -n "$GIT_REMOTE" ]]; then
            git remote add origin "$GIT_REMOTE"
            git branch -M main
            ok "Remote added: $GIT_REMOTE"

            read -rp "  Push now? [y/N]: " PUSH_NOW
            [[ "$PUSH_NOW" =~ ^[Yy]$ ]] && git push -u origin main && ok "Pushed to remote"
        fi
    fi
else
    warn "Git not found — skipping Git setup"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}  ╔═══════════════════════════════════════════╗"
echo -e "  ║          Installation complete!           ║"
echo -e "  ╚═══════════════════════════════════════════╝${NC}"
echo ""
ok "Vault: $FULL_PATH"
echo ""
info "Next steps:"
echo -e "  ${GRAY}1. Open Obsidian${NC}"
echo -e "  ${GRAY}2. Click 'Open folder as vault'${NC}"
echo -e "  ${GRAY}3. Select: $FULL_PATH${NC}"
echo -e "  ${GRAY}4. Copy CLAUDE-MEMORY-TEMPLATE.md to your Claude Code project memory${NC}"
echo -e "  ${GRAY}5. Say to any AI: 'Read the vault and tell me where we are'${NC}"
echo ""
