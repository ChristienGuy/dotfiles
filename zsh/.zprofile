eval "$(/opt/homebrew/bin/brew shellenv)"

# Machine-specific login env (not tracked)
[ -f ~/.zprofile.local ] && source ~/.zprofile.local
