# Dotfiles

Configuration for an Arch Linux machine with KDE Plasma 6 that looks and works like macOS 27 Golden Gate, dark mode only.

![Desktop with the menu bar and the Dock](docs/screenshots/desktop.webp)

|                                                    |                                                         |
| -------------------------------------------------- | ------------------------------------------------------- |
| ![Dolphin as Finder](docs/screenshots/finder.webp) | ![Launchpad](docs/screenshots/launchpad.webp)           |
| ![Alacritty](docs/screenshots/terminal.webp)       | ![Control Center](docs/screenshots/control-center.webp) |
| ![Login screen](docs/screenshots/login.webp)       | ![Lock screen](docs/screenshots/lock.webp)              |
| ![Restart alert](docs/screenshots/restart.webp)    |                                                         |

- To set up a new machine, read [docs/install.md](docs/install.md).
- To learn which file controls which part of the desktop, read [docs/desktop.md](docs/desktop.md).

## Layout

Folders of three kinds live here. Stow packages are linked into `$HOME`. Copied folders are copied by `install.sh`, because KDE or the system cannot use symlinks for them. The rest are lists and docs.

| Folder             | Kind             | Holds                                                                                                                |
| ------------------ | ---------------- | -------------------------------------------------------------------------------------------------------------------- |
| `zsh/`             | stow             | `.zshrc`, modules in `.zshrc.d/`, powerlevel10k prompt                                                               |
| `git/`             | stow             | `.gitconfig`: identity, SSH signing, pager                                                                           |
| `ssh/`             | stow             | `.ssh/config` for GitHub                                                                                             |
| `mise/`            | stow             | Global tool versions: bun, deno, node LTS, rust stable, uv                                                           |
| `alacritty/`       | stow             | Terminal look, Shift+Enter for Claude Code                                                                           |
| `fontconfig/`      | stow             | SF Pro for the UI, Noto Sans Thai for Thai                                                                           |
| `vscode/`          | stow             | VS Code configuration and keybindings                                                                                |
| `bin/`             | stow             | Scripts in ~/.local/bin, for example timer.sh (Solidtime time entries)                                               |
| `agents/`          | stow             | Shared by all agents: `RULES.md`, the `tasks` and `design-references` skills, the browser MCP script and its service |
| `claude/`          | stow             | Claude Code configuration, hooks, statusline, `RTK.md`, `STYLE.md`                                                   |
| `opencode/`        | stow             | opencode configuration and rtk plugin                                                                                |
| `codex/`           | stow             | Codex rules, hooks and `config.toml.example`                                                                         |
| `antigravity/`     | stow             | Antigravity rules, MCP servers and rtk hook                                                                          |
| `icons/`           | stow             | Control Center menu bar icon                                                                                         |
| `kde/`             | copied           | Snapshot of the KDE configuration, `save.sh`, `apply.sh`, and `hidden-apps.txt` (apps hidden from Launchpad)         |
| `plasma-packages/` | copied           | KWin scripts, KWin effect, login splash, menu bar clock, Control Center PKGBUILD                                     |
| `system/`          | copied with sudo | Boot splash configuration and the SDDM login screen                                                                  |
| `packages/`        | list             | Packages from the Arch repos and the AUR                                                                             |
| `docs/`            | docs             | Install guide, desktop reference and screenshots                                                                     |

## install.sh

```sh
./install.sh            # show the steps and the three phases
./install.sh check      # report what still differs from this repo; changes nothing
./install.sh fonts      # run one step; every step is safe to run again
```

The steps are `packages`, `stow`, `system`, `fonts`, `wallpaper`, `theme`, `plasma`, `boot`, `kde` and `apps`. [docs/install.md](docs/install.md) gives the order.

## Stow

The packages use `--no-folding`, so stow links each file and never a whole folder. Apps then keep their own state (sessions, caches, credentials) outside this repo.

```sh
stow --no-folding zsh      # link one package
stow -D zsh                # remove its links
stow -n -v --no-folding zsh   # dry run
```

## Secrets

Secrets never go into this repo.

- `~/.zshrc.local` holds the AI gateway URL and key. It loads at the end of `.zshrc`. The template is `zsh/.zshrc.local.example`. Keep the file at mode 600.
- `~/.codex/config.toml` holds the gateway host. It stays out of the repo. The template is `codex/.codex/config.toml.example`.
- `.gitignore` blocks SSH keys, `.pem` and `.key` files and `.zshrc.local`.
- Before you commit a new `kde/save.sh` snapshot, read the diff for secrets.

## zsh modules

Files in `zsh/.zshrc.d/` load in name order.

| File                | Purpose                                           |
| ------------------- | ------------------------------------------------- |
| `10-env.zsh`        | PATH, BROWSER                                     |
| `15-history.zsh`    | History options                                   |
| `20-mise.zsh`       | mise activation                                   |
| `25-bun.zsh`        | bun PATH and completions                          |
| `30-plugins.zsh`    | Completions, autosuggestions, fzf                 |
| `40-aliases.zsh`    | eza and bat in place of ls and cat                |
| `50-navigation.zsh` | zoxide and cd aliases                             |
| `60-git.zsh`        | git aliases                                       |
| `70-ai.zsh`         | opencode PATH, `cc` for claude, `oc` for opencode |
| `80-prompt.zsh`     | powerlevel10k                                     |
| `85-p10k-theme.zsh` | macOS colors for the prompt                       |
| `90-syntax.zsh`     | Syntax highlighting in macOS colors (loads last)  |

## Coding agents

Claude Code, Codex, opencode and Antigravity get the same setup.

- Rules: `claude/.claude/RTK.md`, `STYLE.md`, `agents/.agents/RULES.md`, `~/brain/AGENTS.md` and the simple-english system prompt. Antigravity also imports the ponytail `AGENTS.md`. Claude and Antigravity use `@` imports, opencode lists the files in `instructions`, and Codex prints them from a `SessionStart` hook.
- rtk: each agent calls `rtk hook <agent>`. opencode has no command hooks, so it calls it from a plugin.
- Codex skips new or changed hooks until you trust them with `/hooks`.

Claude Code, Codex and Antigravity use the AI gateway from `~/.zshrc.local`. opencode is the personal agent and keeps its own providers.

These files stay out of the repo on purpose: sessions, credentials and caches in `~/.claude`, and `cli.json` and `service.json` in `~/.config/opencode`. `service.json` holds a password.
