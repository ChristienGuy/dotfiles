SHELL := /bin/zsh

# Machine type (personal | work), written once by `make setup MACHINE=...`.
MACHINE_FILE := $(HOME)/.config/dotfiles/machine
# Accepts MACHINE= or machine=, any case; falls back to the recorded type.
override MACHINE := $(shell printf '%s' '$(or $(MACHINE),$(machine),$(shell cat $(MACHINE_FILE) 2>/dev/null))' | tr '[:upper:]' '[:lower:]')

# Stow packages that mirror $HOME
HOME_PACKAGES := zsh starship git ghostty
# Claude packages: contents mirror ~/.claude
CLAUDE_DIR := $(HOME)/.claude
CLAUDE_PACKAGES := claude-common claude-$(MACHINE)

STOW := stow --no-folding --ignore='\.test\.zsh$$' --ignore='\.zsh_plugins\.zsh$$'

# --- zsh lint + test ---
ZTR_PATH := /opt/homebrew/share/zsh-test-runner/ztr.zsh
ZSH_DIR := zsh/.zsh
SOURCE_FILES := $(ZSH_DIR)/.zsh_core $(ZSH_DIR)/.zsh_aliases $(ZSH_DIR)/.zsh_functions
TEST_FILES := $(wildcard $(ZSH_DIR)/.*.test.zsh)

.PHONY: help setup machine brew install uninstall restow claude-personal-overlap claude-personal-overlap-remove lint links test check

help:
	@echo "Usage:"
	@echo "  make setup MACHINE=personal|work   Record machine type (once per machine)"
	@echo "  make brew                          brew bundle: Brewfile + Brewfile.<machine>"
	@echo "  make install                       Stow home + Claude packages for this machine"
	@echo "  make uninstall                     Unstow everything"
	@echo "  make restow                        Re-stow everything (fixes stale links)"
	@echo "  make claude-personal-overlap       Work Mac only: stow personal Claude into ~/.claude-personal"
	@echo "  make check                         zsh lint, dangling symlinks, tests"
	@echo ""
	@echo "Machine: $(or $(MACHINE),<unset>)"
	@echo "Home packages: $(HOME_PACKAGES)"
	@echo "Claude packages -> $(CLAUDE_DIR): $(CLAUDE_PACKAGES)"

setup:
	@case "$(MACHINE)" in personal|work) ;; *) echo "usage: make setup MACHINE=personal|work (got '$(MACHINE)')"; exit 1 ;; esac
	@mkdir -p $(dir $(MACHINE_FILE))
	@echo "$(MACHINE)" > $(MACHINE_FILE)
	@echo "==> machine = $(MACHINE)"

machine:
	@case "$(MACHINE)" in personal|work) ;; *) echo "Machine type unset. Run: make setup MACHINE=personal|work"; exit 1 ;; esac

brew: machine
	@# One bundle run, so App Store / password prompts happen once.
	cat Brewfile Brewfile.$(MACHINE) | brew bundle --file=-

install: machine
	@for pkg in $(HOME_PACKAGES); do echo "==> stow $$pkg -> ~"; $(STOW) --target=$(HOME) $$pkg; done
	@mkdir -p $(CLAUDE_DIR)
	@for pkg in $(CLAUDE_PACKAGES); do echo "==> stow $$pkg -> $(CLAUDE_DIR)"; $(STOW) --target=$(CLAUDE_DIR) $$pkg; done
	@[ -f ~/.gitconfig.local ] || echo "!! ~/.gitconfig.local missing: set user.email + user.signingkey (see README)"

uninstall: machine
	@for pkg in $(HOME_PACKAGES); do echo "==> unstow $$pkg"; stow --target=$(HOME) --delete $$pkg; done
	@for pkg in $(CLAUDE_PACKAGES); do echo "==> unstow $$pkg"; stow --target=$(CLAUDE_DIR) --delete $$pkg; done

restow: machine
	@for pkg in $(HOME_PACKAGES); do echo "==> restow $$pkg"; $(STOW) --target=$(HOME) --restow $$pkg; done
	@for pkg in $(CLAUDE_PACKAGES); do echo "==> restow $$pkg"; $(STOW) --target=$(CLAUDE_DIR) --restow $$pkg; done

# Migration overlap: personal Claude still runs on the work Mac via CLAUDE_CONFIG_DIR.
# Remove once the personal Mac takes over (Miniban LAPT-1, phase 3).
claude-personal-overlap:
	@mkdir -p $(HOME)/.claude-personal
	@for pkg in claude-common claude-personal; do echo "==> stow $$pkg -> ~/.claude-personal"; $(STOW) --target=$(HOME)/.claude-personal $$pkg; done

claude-personal-overlap-remove:
	@for pkg in claude-common claude-personal; do stow --target=$(HOME)/.claude-personal --delete $$pkg; done

lint:
	@echo "==> Linting (zsh -n)..."
	@fail=0; \
	for f in $(SOURCE_FILES); do \
		zsh -n "$$f" || fail=1; \
	done; \
	[ $$fail -eq 0 ] && echo "All files passed syntax check."

links:
	@echo "==> Checking tracked symlinks..."
	@dangling=$$(git ls-files | while IFS= read -r f; do [ -L "$$f" ] && [ ! -e "$$f" ] && echo "$$f -> $$(readlink "$$f")"; done; true); \
	if [ -n "$$dangling" ]; then echo "Dangling symlinks:"; echo "$$dangling"; exit 1; fi; \
	echo "No dangling symlinks."

test:
	@echo "==> Running tests (ztr)..."
	@fail=0; \
	for f in $(TEST_FILES); do \
		echo "--- $$f ---"; \
		zsh -c 'source $(ZTR_PATH) && source "'"$$f"'"' || fail=1; \
		echo; \
	done; \
	exit $$fail

check: lint links test
