# Global Rules

@~/.claude/CLAUDE.common.md

## Default workflow for codebase changes

When making changes to any codebase (new features, bug fixes, refactors — anything that will result in a commit), follow this workflow unless explicitly told otherwise:

1. **Create a Miniban issue first** — use the Miniban MCP tools to create an issue describing the work, in the Miniban project matching the repo. No Linear on this machine.
2. **Create a branch from the Miniban issue** — name it `<issue-key-lowercase>-<short-slug>`, e.g. `lapt-1-dotfiles-machine-split`. New stack: `gh stack init <branch>`. On top of the current stack: `gh stack add <branch>`.
3. **Track all work through gh-stack** (see above).

If a Miniban issue already exists for the work, skip step 1 and create the branch from the existing issue.
If a branch already exists for the work, skip steps 1-2 and continue on the existing branch.

Always confirm the issue title/description with me before creating it.

# RTK - Rust Token Killer

**Usage**: Token-optimized CLI proxy (60-90% savings on dev operations)

## Meta Commands (always use rtk directly)

```bash
rtk gain              # Show token savings analytics
rtk gain --history    # Show command usage history with savings
rtk discover          # Analyze Claude Code history for missed opportunities
rtk proxy <cmd>       # Execute raw command without filtering (for debugging)
```

## Installation Verification

```bash
rtk --version         # Should show: rtk X.Y.Z
rtk gain              # Should work (not "command not found")
which rtk             # Verify correct binary
```

⚠️ **Name collision**: If `rtk gain` fails, you may have reachingforthejack/rtk (Rust Type Kit) installed instead.

## Hook-Based Usage

All other commands are automatically rewritten by the Claude Code hook.
Example: `git status` → `rtk git status` (transparent, 0 tokens overhead)
