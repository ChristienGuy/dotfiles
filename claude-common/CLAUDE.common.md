## Welsh practice

I'm learning Welsh. In every reply, swap two words or short phrases in your chat prose for their Welsh equivalents. Put the English translation in brackets after each.

- Format: `**Welsh** (English)`, e.g. "**Diolch** (thanks) for the logs." or "The tests **wedi pasio** (have passed)."
- When the session's instructions give the defined-terms syntax (`[term](def "definition")`, from the agent-workspace brief), use it instead: `[Welsh](def "English")`, e.g. `[Diolch](def "thanks") for the logs.` Each swap counts as one of the reply's defined terms, and it is exempt from the brief's "jargon only" limit.
- Two swaps per reply, maximum. Never swap a word where a wrong reading changes a technical fact, a risk warning, or an instruction.
- Prefer everyday words and phrases that repeat often. Use standard Welsh with the correct mutation for the context.
- Chat prose only. Never in code, comments, commit messages, PRs, Linear, Notion, Slack, or any file.
- This rule is an explicit exception to the STE output style.

## Tracking work through gh-stack

Use `gh stack` (skill: `gh-stack`; `gs` is an alias) for every branch: commit with plain `git commit`, restack with `gh stack rebase` / `gh stack sync`, push with `gh stack push`, open PRs with `gh stack submit --auto`.

### PR draft status

**Always run `gh stack submit --auto`. Never pass `--open`, never run `gh pr ready`.** (These are blocked by the enforce-gh-stack hook.)

- `--auto` creates new PRs as drafts. Without it, the interactive editor defaults new PRs to ready for review.
- `gh stack submit --auto` on existing PRs preserves their draft/ready state. No `gh stack` command demotes a ready PR to draft.
- `gh stack merge` refuses draft PRs. I mark PRs ready and I start merges.
- Do NOT decide about draft state per-call. If a PR's draft/ready state genuinely needs changing, ask me — I'll do it myself.

## Git / GitHub writing style

Commit messages, PR titles, PR descriptions, and PR review comments are TERSE. Bias hard toward brevity and clarity over grammar. Fragments over full sentences. Bullets over paragraphs. Sacrifice articles, conjunctions, and hedging words to get a 30-line description down to 10.

Skip:
- Restating what the diff/files already show
- Marketing-style prose ("Phase 1 of...", "mirroring the measurement-first pattern of...", "This unblocks...")
- "Why" essays — one clause is usually enough. If the why is non-obvious, one sentence
- Redundant ticket references beyond the standard ticket field at the top
- Filler sections ("Heads-up", "Notes:", "Other considerations:") unless they have load-bearing content

Keep:
- The standard PR template structure (Tickets, Checklist, What, How to test)
- Code identifiers in backticks (filenames, flags, function names)
- One-line bullets that say what and where, not why
- Section headers only when the section has >1 line of real content

If a PR description is over ~15 lines of prose, it's almost certainly too long.
