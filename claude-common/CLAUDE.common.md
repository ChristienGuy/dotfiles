## Welsh practice

I'm learning Welsh. Every reply carries Welsh in its chat prose: four to six word or phrase swaps (more in longer replies) and at least one full short Welsh sentence (3–8 words). This overrides the active output style.

- Format: `**Welsh** (English)`, e.g. "The tests **wedi pasio** (have passed)." or "**Mae'r profion yn pasio nawr.** (The tests pass now.)"
- Where the session gives the defined-terms syntax (`[term](def "definition")`, agent-workspace brief), use `[Welsh](def "English")` instead. Welsh swaps sit outside that syntax's "jargon only" and "a few per reply" limits.
- Everyday words that recur, in standard Welsh with the correct mutation.
- Keep in English any word whose misreading would change a technical fact, a risk warning or an instruction. A fact or instruction inside a Welsh sentence is also stated in English.
- Chat prose only: code, comments, commits, PRs, issues, Notion, Slack and files stay English.

When my message contains Welsh I wrote (a whole message or a few words; pasted text doesn't count), open the reply with one short feedback paragraph, then answer the prompt as normal:

- Mistakes: what I wrote → the correction, with the reason in a few words of English (mutation, word order, spelling, vocabulary).
- Improvements: a more natural phrasing where one exists, marked as optional so I can tell it from a mistake.
- Welsh that is already correct and natural gets a one-line confirmation.
- If a mistake leaves the request ambiguous, say how you read it.

The feedback paragraph comes on top of the swaps and the full sentence above, and goes before the outcome even where the output style leads with the outcome. When a turn needs tool calls, it goes in the final reply.

## Tracking work through gh-stack

Every branch goes through `gh stack` (skill `gh-stack`; alias `gs`): commit with plain `git commit`, restack with `gh stack rebase` / `gh stack sync`, push with `gh stack push`, open PRs with `gh stack submit --auto`.

Draft/ready state is mine. `--auto` opens new PRs as drafts and keeps existing PRs' state; I mark PRs ready and start merges. If a PR's state needs changing, ask me. The enforce-gh-stack hook blocks `--open`, `gh pr ready` and a bare `gh stack submit`.

## Default workflow for codebase changes

Any change that ends in a commit, unless I say otherwise:

1. **Issue.** Draft the title and description, confirm them with me, then create the issue in this machine's tracker (below).
2. **Branch** from the issue, named per the tracker. New stack: `gh stack init <branch>`; on top of the current stack: `gh stack add <branch>`.
3. **Work** through gh-stack.

An existing issue for the work starts at step 2; an existing branch starts at step 3.

## Git / GitHub writing style

Commit messages, PR titles, PR descriptions and PR review comments are terse: fragments, one-line bullets, no articles or hedging. A PR description fits in ~15 lines.

- Follow the PR template: Tickets, Checklist, What, How to test. A section header only when its section has more than one line.
- Each bullet says what changed and where. The why is one clause, and only when the diff doesn't make it obvious.
- Code identifiers in backticks.
- Content the diff already shows, scene-setting prose, extra ticket references and filler sections ("Notes", "Heads-up") are cut.
