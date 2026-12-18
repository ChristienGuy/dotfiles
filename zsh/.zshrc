source ~/.zsh/.zsh_core

export PATH="$HOME/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# Tool PATHs: each block is a no-op on machines without the tool.

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
if [ -d "$PNPM_HOME" ]; then
  case ":$PATH:" in
    *":$PNPM_HOME:"*) ;;
    *) export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH" ;;
  esac
fi

# bun
if [ -d "$HOME/.bun" ]; then
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
  [ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"
fi

# Vite+ (https://viteplus.dev)
[ -f "$HOME/.vite-plus/env" ] && . "$HOME/.vite-plus/env"

# Mole shell completion
if command -v mole >/dev/null && output="$(mole completion zsh 2>/dev/null)"; then
  eval "$output"
fi

# Machine-specific overrides (not tracked). Last, so it wins.
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
