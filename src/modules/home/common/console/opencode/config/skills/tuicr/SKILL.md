---
name: tuicr
description: Use tuicr to review diffs in a TUI. Use when the user asks to review code changes, inspect a diff interactively, or leave/copy structured review comments with tuicr.
---

# tuicr

`tuicr` is a TUI code review tool for git/jj/hg repos. It shows a diff, lets a human review/comment, and exports structured review notes.

## When to use

- User asks to review current changes, a commit range, or a PR diff interactively.
- User asks to launch tuicr or to produce review comments via tuicr.
- You need a human to review agent-generated changes in a terminal UI.

Do not use for non-interactive diff inspection; use `git diff`/`jj diff`/`rg` instead.

## Core rule

Decide intent first:

1. **User-led review** (default): open/find tuicr session for the user to review. Do not add your own comments or pre-review your own patch.
2. **Agent-led review**: only when user explicitly asks you to review with tuicr and add comments. If adding comments, identify the author clearly.

If ambiguous, ask which workflow they want.

## Quick start

```bash
tuicr                       # open target selector
tuicr -w                    # review uncommitted working-tree changes
tuicr -r main..HEAD         # review commit range
tuicr --file path/to/file   # review an untracked file (or include with -r)
tuicr pr 123                # review a PR/MR
```

Common keys (inside TUI): `j/k` scroll, `{`/`}` prev/next file, `c` comment line, `C` comment file, `v` range comment, `r` mark reviewed, `y` copy review, `:wq` save+quit, `?` help.

## Non-interactive/session commands

Use these to inspect or manage saved sessions without driving the TUI:

```bash
tuicr review list --repo /path/to/repo
tuicr review comments --repo /path/to/repo --session <slug>
tuicr review add --session <slug> --file <path> --line <N> --body "..." --author agent
tuicr review delete --session <slug> --comment-id <id>
tuicr review rm --session <slug>
```

Prefer `--repo /path/to/repo` (checkout root). `tuicr review list` with no session can return empty if repo root is ambiguous; use the repo root or `--all`.

## Agent workflow (user-led review)

1. Confirm repo root.
2. Launch tuicr in the appropriate scope (`-w` for uncommitted, `-r ...` for range). In this environment, run it in the user's terminal context when possible; if you cannot attach a TUI, tell the user the exact command to run.
3. Poll for review comments before starting to work (do not guess or begin fixes before feedback arrives). Re-check until comments are present or the user confirms review is done:
   ```bash
   tuicr review comments --repo /path/to/repo --session <slug>
   ```
4. Address comments. Treat them as user feedback. Do not claim review is done if comments were not read.

## Change-detection / "check for changes"

tuicr's TUI reads the diff as a snapshot (no live file-watch). To "check for changes" before/after review:

```bash
git status --short
git diff --stat
# or for a range
git diff --stat main..HEAD
```

If the diff changed since the tuicr session was created, relaunch tuicr (or open a new session) so the review matches current code. Mention the new diff stat to the user.

## Notes

- `tuicr` supports git, jj, and Mercurial repos; don't pre-gate on `.git`.
- `--stdout` prints export to stdout instead of clipboard.
- Config: `~/.config/tuicr/config.toml` (Linux). See upstream docs for keys/themes.
- Keep reviews scoped; prefer `-w` or an explicit `-r` range.
