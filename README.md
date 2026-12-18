# dotfiles

Dotfiles for zsh, git, Starship and Claude Code, managed with [GNU Stow](https://www.gnu.org/software/stow/). One repo, two machine types: `personal` and `work`.

## Packages

Home packages (contents mirror `$HOME`):

- **`zsh/`** — `.zshrc`, `.zprofile`, `.zsh/` (core, aliases, functions, antidote plugins, ztr tests). Tool PATH blocks (pnpm, bun, vite-plus, mole) are no-ops when the tool is absent. Node/Python via mise if installed, else nvm.
- **`git/`** — shared `.gitconfig` (name, SSH signing, `zed --wait`); includes `~/.gitconfig.local`.
- **`starship/`** — `~/.config/starship.toml`.
- **`ghostty/`** — `~/.config/ghostty/` (config + NightOwlDark theme). Fonts: Fira Code Nerd Font (Brewfile), Operator Mono Lig (manual).

Claude packages (contents mirror `~/.claude`):

- **`claude-common/`** — `CLAUDE.common.md` (Welsh, gh-stack, git writing style), statusline, keybindings, hooks, output styles.
- **`claude-personal/`** — `CLAUDE.md` (Miniban workflow, RTK) + `settings.json`.
- **`claude-work/`** — `CLAUDE.md` (Linear workflow) + `settings.json`.

Each machine's `CLAUDE.md` imports `@~/.claude/CLAUDE.common.md`.

Brewfiles: `Brewfile` (every machine) + `Brewfile.personal` / `Brewfile.work`.

## New machine

```bash
curl -fsSL https://raw.githubusercontent.com/ChristienGuy/dotfiles/main/bootstrap.sh | bash -s -- personal   # or work
```

`bootstrap.sh` installs Command Line Tools + Homebrew, clones to `~/dotfiles`, records the machine type, runs `make brew`, logs in to GitHub, creates an SSH key and adds it for login + signing, writes `~/.gitconfig.local`, moves colliding files to `*.pre-dotfiles`, runs `make install`, installs gh-stack + Claude Code, and (personal) sets a global Node LTS via mise. Safe to re-run; each step skips when done. Prints what's left to do by hand.

Before `main` has it: `DOTFILES_BRANCH=<branch>` and fetch `bootstrap.sh` from that branch.

## Per-machine files (not tracked)

| File | Holds |
|------|-------|
| `~/.gitconfig.local` | `user.email`, `user.signingkey`, `includeIf` blocks |
| `~/.zshrc.local` | tokens, machine-only PATHs (pyenv, Herd) |
| `~/.zprofile.local` | login env (e.g. `GITHUB_ACCESS_TOKEN`) |

`~/.gitconfig.local` example:

```ini
[user]
	email = you@example.com
	signingkey = /Users/<you>/.ssh/id_ed25519.pub
```

## Usage

```bash
make help       # targets + current machine/packages
make install    # stow home + Claude packages
make restow     # fix stale links
make uninstall  # remove links
make brew       # brew bundle for this machine
make check      # zsh lint + ztr tests
```

Migration-only (work Mac, until the personal Mac takes over): `make claude-personal-overlap` stows `claude-common` + `claude-personal` into `~/.claude-personal`; `make claude-personal-overlap-remove` undoes it.
