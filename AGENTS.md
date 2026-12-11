# AGENTS.md: Roamsa — two desktop 'operating systems' for Ubuntu

Instructions for AI coding agents (Claude Code, Codex, Cursor, Copilot and others) working in this repository. People can read it too.

## What this is
Roamsa turns Ubuntu 26.04 LTS into something that looks and feels like its own OS, with two skins: OVERCLOCK (neon command deck) and Bauhaus Play (a printed poster you can click).

## Stack
Hyprland compositor + Quickshell (QML) shell, shell scripts, a little Python and CSS.

## Run it
```bash
./install.sh      # installs Roamsa for the current user
./uninstall.sh    # removes it and restores the normal desktop
```

## Deploy
Not a website. Users install it with `install.sh`.

## Layout
- `assets/`: images, fonts and other assets
- `bin/`: command-line entry points
- `boot/`: boot / startup pieces
- `build/`: build helpers
- `config/`: configuration files
- `docs/`: documentation and notes
- `session/`: login session files
- `share/`: shared data files
- `shell/`: Quickshell (QML) UI
- `tools/`: developer tools

## Project rules
- This runs on Pankaj's real laptop. Never change anything that could stop him logging in; test risky changes in a nested session first and keep `uninstall.sh` working.
- QML lives under `shell/`; keep each skin's files separate.

## Owner rules (same in every one of Pankaj's repos)

### Git identity: hard rule
- Author every commit as the owner only:
  ```bash
  git config user.name "K S Pankaj"
  git config user.email "pankqx@gmail.com"
  ```
- Never commit with `17rhytms@gmail.com` or any other email.
- No `Co-Authored-By` lines, no "Generated with ..." lines, no AI or tool names and no session links in commit messages, PR titles or PR descriptions.
- Small commits with plain messages that say what changed. Never push a broken build to `main`.

### Safety
- Never commit secrets: `.env` files, API keys, tokens, service-role keys, passwords. Keep `.env.example` (if any) up to date with the names only.
- Do not commit `node_modules/`, build output, caches or editor junk.
- Do not add a dependency without saying what it does and why it is needed.

### Working with Pankaj
- Pankaj rebuilds and extends these projects himself with his private build guides. When he asks how something works or asks for help with a step, explain it in plain English and give a hint first. Write the full solution only when he asks for it.
- Prefer readable code over clever code. Add a short comment where the reason is not obvious.
- Update the README when setup or behaviour changes.
