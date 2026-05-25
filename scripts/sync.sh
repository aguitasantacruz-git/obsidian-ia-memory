#!/usr/bin/env bash
# Obsidian AI Memory — Git Sync Helper (macOS / Linux)
#
# Usage:
#   ./sync.sh pull
#   ./sync.sh push "Session: worked on project X"
#   ./sync.sh status
#   ./sync.sh auto                 # commit+pull+push, hostname-tagged
#
# Logs to ~/Library/Logs/ObsidianAIMemory/ (macOS) or ~/.local/share/obsidian-ai-memory/logs/ (Linux)

set -u

ACTION="${1:-status}"
MESSAGE="${2:-Session update}"

VAULT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "$(uname -s)" == "Darwin" ]]; then
    LOG_DIR="$HOME/Library/Logs/ObsidianAIMemory"
else
    LOG_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/obsidian-ai-memory/logs"
fi
mkdir -p "$LOG_DIR"

DEVICE="$(hostname)"
STAMP="$(date '+%Y-%m-%d %H:%M:%S')"
LOG_FILE="$LOG_DIR/sync-$DEVICE.log"

# Colors
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; CYAN='\033[0;36m'; NC='\033[0m'
ok()   { echo -e "${GREEN}✓${NC} $1"; echo "[$STAMP] OK: $1" >> "$LOG_FILE"; }
warn() { echo -e "${YELLOW}⚠${NC} $1"; echo "[$STAMP] WARN: $1" >> "$LOG_FILE"; }
err()  { echo -e "${RED}✗${NC} $1"; echo "[$STAMP] ERR: $1" >> "$LOG_FILE"; }
info() { echo -e "${CYAN}→${NC} $1"; }

command -v git >/dev/null 2>&1 || { err "Git not installed."; exit 1; }
[[ -d "$VAULT_PATH/.git" ]] || { err "Vault is not a git repo: $VAULT_PATH"; exit 1; }

cd "$VAULT_PATH"

case "$ACTION" in
    pull)
        info "Pulling latest changes..."
        if git pull --rebase --autostash origin main 2>&1 | tee -a "$LOG_FILE"; then
            ok "Pull complete"
        else
            warn "Pull issue (see $LOG_FILE)"
        fi
        ;;
    push)
        info "Saving session..."
        git add -A
        DATE_TAG="$(date '+%Y-%m-%d %H:%M')"
        if git commit -m "$MESSAGE [$DATE_TAG]" >> "$LOG_FILE" 2>&1; then
            if git push origin main >> "$LOG_FILE" 2>&1; then
                ok "Session saved and pushed"
            else
                warn "Committed locally but push failed — no remote configured?"
            fi
        else
            warn "Nothing to commit"
        fi
        ;;
    status)
        git status --short
        echo ""
        git log --oneline -5
        ;;
    auto)
        # Background-friendly: commit local changes (if any) with hostname tag, pull rebase, push.
        info "Auto sync on $DEVICE..."
        git add -A
        if ! git diff --cached --quiet; then
            git commit -m "docs: auto sync ai memory $DEVICE $(date '+%Y%m%d-%H%M%S')" >> "$LOG_FILE" 2>&1 || true
        fi
        if git pull --rebase --autostash origin main >> "$LOG_FILE" 2>&1; then
            git push origin main >> "$LOG_FILE" 2>&1 || warn "Push failed (see $LOG_FILE)"
            ok "Auto sync complete"
        else
            warn "Pull failed, sync aborted (see $LOG_FILE)"
        fi
        ;;
    *)
        echo "Usage: $0 [pull|push|status|auto] ['commit message']"
        exit 1
        ;;
esac
