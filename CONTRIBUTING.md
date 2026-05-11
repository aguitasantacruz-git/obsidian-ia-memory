# Contributing to Obsidian AI Memory

Thank you for improving this system!

## What you can contribute

- **Better templates** — Improve session or project templates
- **New AI integrations** — Cursor, Windsurf, Copilot, Gemini, etc.
- **Shell scripts** — Better installers, sync scripts, hooks
- **Translations** — Core memory files in other languages
- **Use cases** — Real-world examples of how you use this
- **Bug fixes** — Anything broken in the scripts

## How to contribute

1. Fork this repo
2. Create a branch: `git checkout -b feature/my-improvement`
3. Make your changes
4. Test the installer on a clean machine if possible
5. Open a Pull Request with a clear description

## Guidelines

- Keep everything generic — no personal paths, names, or credentials
- Scripts must work on Windows (PowerShell) AND macOS/Linux (bash)
- New AI integrations should go in `docs/integrations/`
- Test with a fresh install before submitting

## Ideas for contributions

- [ ] Obsidian plugin for one-click session creation
- [ ] GitHub Action for automatic vault backup
- [ ] Integration guide for Cursor
- [ ] Integration guide for Windsurf
- [ ] Integration guide for Gemini/Copilot
- [ ] macOS Automator workflow for quick sync
- [ ] Windows Task Scheduler setup for auto-sync
- [ ] Multi-user team workflow guide
