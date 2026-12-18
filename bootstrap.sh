#!/usr/bin/env bash
# Fresh-Mac bootstrap. Safe to re-run: every step skips itself when already done.
#
#   curl -fsSL https://raw.githubusercontent.com/ChristienGuy/dotfiles/main/bootstrap.sh | bash -s -- personal
#   ~/dotfiles/bootstrap.sh personal        # from a clone
#
# Machine type (personal|work) can be omitted on re-runs; it is read from ~/.config/dotfiles/machine.
# Env: DOTFILES_DIR (default ~/dotfiles), DOTFILES_BRANCH (default main).
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
DOTFILES_BRANCH="${DOTFILES_BRANCH:-main}"
DOTFILES_HTTPS="https://github.com/ChristienGuy/dotfiles.git"
DOTFILES_SSH="git@github.com:ChristienGuy/dotfiles.git"
MACHINE_FILE="$HOME/.config/dotfiles/machine"
SSH_KEY="$HOME/.ssh/id_ed25519"

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
skip() { printf '    %s (skipped)\n' "$*"; }
warn() { printf '\033[33m!!  %s\033[0m\n' "$*" >&2; }
die() { printf '\033[31m!!  %s\033[0m\n' "$*" >&2; exit 1; }
# Prompts read from the terminal, so they work when this script is piped from curl.
ask() { local reply; read -r -p "$1" reply </dev/tty; printf '%s' "$reply"; }

MACHINE="$(printf '%s' "${1:-}" | tr '[:upper:]' '[:lower:]')"
if [ -z "$MACHINE" ] && [ -f "$MACHINE_FILE" ]; then
  MACHINE="$(cat "$MACHINE_FILE")"
fi
case "$MACHINE" in
  personal | work) ;;
  *) die "usage: bootstrap.sh personal|work (got '${1:-}')" ;;
esac

step "Admin password (asked once, kept fresh until this script exits)"
# shellcheck disable=SC2024 # redirect is for the prompt, not sudo
sudo -v </dev/tty
while true; do
  sudo -n true
  sleep 50
  kill -0 "$$" 2>/dev/null || exit
done 2>/dev/null &

step "Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
  skip "installed"
else
  xcode-select --install || true
  ask "Finish the Command Line Tools install dialog, then press Enter. " >/dev/null
  xcode-select -p >/dev/null 2>&1 || die "Command Line Tools still missing"
fi

step "Homebrew"
if [ -x /opt/homebrew/bin/brew ]; then
  skip "installed"
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

step "Clone dotfiles"
if [ -d "$DOTFILES_DIR/.git" ]; then
  skip "$DOTFILES_DIR exists"
else
  git clone -b "$DOTFILES_BRANCH" "$DOTFILES_HTTPS" "$DOTFILES_DIR"
fi
cd "$DOTFILES_DIR"

step "Machine type: $MACHINE"
make setup MACHINE="$MACHINE"

step "App Store sign-in"
# mas can't sign in on current macOS. Sign in once in the App Store app before the bundle runs.
brew list mas >/dev/null 2>&1 || brew install mas
missing_apps=0
# shellcheck disable=SC2013 # ids are single words
for id in $(grep -ho 'id: [0-9]*' Brewfile "Brewfile.$MACHINE" | awk '{print $2}'); do
  mas list 2>/dev/null | grep -q "^ *$id " || missing_apps=1
done
if [ "$missing_apps" = 0 ]; then
  skip "all App Store apps installed"
else
  open -a "App Store"
  ask "Sign in to the App Store app (if not already), then press Enter. " >/dev/null
fi

step "Homebrew packages (Brewfile + Brewfile.$MACHINE)"
# zsh-test-runner comes from olets/tap, which Homebrew refuses until trusted.
brew tap olets/tap >/dev/null
brew trust olets/tap >/dev/null 2>&1 || true
if ! make brew; then
  warn "Some Homebrew items failed (App Store items need you signed in to the App Store)."
  warn "Carrying on; run 'make brew' again later."
fi

step "GitHub login"
if gh auth status >/dev/null 2>&1; then
  skip "logged in"
else
  gh auth login --hostname github.com --git-protocol https --web \
    --scopes admin:public_key,admin:ssh_signing_key </dev/tty
fi

gh config set git_protocol ssh --host github.com

step "SSH key"
if [ -f "$SSH_KEY" ]; then
  skip "$SSH_KEY exists"
else
  email="$(ask "Email for the SSH key and git commits: ")"
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  ssh-keygen -t ed25519 -C "$email" -f "$SSH_KEY" </dev/tty
fi
grep -q '^github.com ' "$HOME/.ssh/known_hosts" 2>/dev/null ||
  ssh-keyscan -t ed25519 github.com >>"$HOME/.ssh/known_hosts" 2>/dev/null

step "SSH key on GitHub (login + signing)"
pubkey="$(awk '{print $1" "$2}' "$SSH_KEY.pub")"
title="$(scutil --get ComputerName 2>/dev/null || hostname)"
if ! gh api user/keys --jq '.[].key' 2>/dev/null | grep -qF "$pubkey" ||
  ! gh api user/ssh_signing_keys --jq '.[].key' 2>/dev/null | grep -qF "$pubkey"; then
  # Adding keys needs extra scopes; a no-op if the login already has them.
  gh auth refresh --hostname github.com --scopes admin:public_key,admin:ssh_signing_key </dev/tty || true
fi
if gh api user/keys --jq '.[].key' | grep -qF "$pubkey"; then
  skip "login key present"
else
  gh ssh-key add "$SSH_KEY.pub" --type authentication --title "$title"
fi
if gh api user/ssh_signing_keys --jq '.[].key' | grep -qF "$pubkey"; then
  skip "signing key present"
else
  gh ssh-key add "$SSH_KEY.pub" --type signing --title "$title"
fi

step "dotfiles remote → SSH"
if [ "$(git remote get-url origin)" = "$DOTFILES_SSH" ]; then
  skip "already SSH"
else
  git remote set-url origin "$DOTFILES_SSH"
fi

step "Per-machine git config (.gitconfig.local)"
if [ -f "$HOME/.gitconfig.local" ]; then
  skip "exists"
else
  email="${email:-$(ask "Git email for this machine: ")}"
  printf '[user]\n\temail = %s\n\tsigningkey = %s\n' "$email" "$SSH_KEY.pub" >"$HOME/.gitconfig.local"
fi

step "Move aside files stow would collide with"
for f in .zshrc .zprofile .gitconfig .config/starship.toml .config/ghostty/config \
  .claude/settings.json .claude/CLAUDE.md .claude/keybindings.json; do
  target="$HOME/$f"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    mv "$target" "$target.pre-dotfiles"
    echo "    $f → $f.pre-dotfiles"
  fi
done

step "Link dotfiles"
make install

step "gh-stack"
if gh extension list 2>/dev/null | grep -q 'gh-stack'; then
  skip "installed"
else
  gh extension install github/gh-stack
fi

step "Claude Code CLI"
if [ -x "$HOME/.local/bin/claude" ] || command -v claude >/dev/null; then
  skip "installed"
else
  curl -fsSL https://claude.ai/install.sh | bash
fi

if [ "$MACHINE" = personal ]; then
  step "mise: global Node LTS"
  if mise ls --global node 2>/dev/null | grep -q .; then
    skip "global node set"
  else
    mise use --global node@lts
  fi
fi

step "Done. Still manual:"
cat <<EOF
    - Open a new terminal (picks up .zprofile / .zshrc)
    - Sign in: 1Password, App Store (then 'make brew' if App Store items failed)
    - Not in Homebrew: Operator Mono Lig font, QK Config, stk (build from ChristienGuy/stk)$( [ "$MACHINE" = personal ] && printf ', Miniban, agent-workspace')
EOF
