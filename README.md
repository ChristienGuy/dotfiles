# dotfiles

Dotfiles for zsh, git, Starship and Claude Code, managed with [GNU Stow](https://www.gnu.org/software/stow/). One repo, two machine types: `personal` and `work`.

## Packages

Home packages (contents mirror `$HOME`):

- **`zsh/`** — `.zshrc`, `.zprofile`, `.zsh/` (core, aliases, functions, antidote plugins, ztr tests). Tool PATH blocks (pnpm, bun, vite-plus, mole) are no-ops when the tool is absent. Node/Python via mise if installed, else nvm.
- **`git/`** — shared `.gitconfig` (name, SSH signing, `zed --wait`); includes `~/.gitconfig.local`.
- **`starship/`** — `~/.config/starship.toml`.

Claude packages (contents mirror `~/.claude`):

- **`claude-common/`** — `CLAUDE.common.md` (Welsh, gh-stack, git writing style), statusline, keybindings, hooks, output styles.
- **`claude-personal/`** — `CLAUDE.md` (Miniban workflow, RTK) + `settings.json`.
- **`claude-work/`** — `CLAUDE.md` (Linear workflow) + `settings.json`.

Each machine's `CLAUDE.md` imports `@~/.claude/CLAUDE.common.md`.

Brewfiles: `Brewfile` (every machine) + `Brewfile.personal` / `Brewfile.work`.

## New machine

```bash
# 1. Homebrew, then clone
git clone git@github.com:ChristienGuy/dotfiles.git ~/dotfiles && cd ~/dotfiles

# 2. Record machine type (writes ~/.config/dotfiles/machine)
make setup MACHINE=personal   # or work

# 3. Apps + CLIs (olets/tap provides zsh-test-runner, needed by the pre-commit hook)
brew trust olets/tap
make brew

# 4. Move aside anything stow would collide with
for f in ~/.zshrc ~/.zprofile ~/.gitconfig; do [ -f $f ] && [ ! -L $f ] && mv $f $f.backup; done

# 5. Per-machine files (not tracked), then stow
$EDITOR ~/.gitconfig.local    # see below
make install

# 6. gh-stack
gh extension install github/gh-stack
```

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
