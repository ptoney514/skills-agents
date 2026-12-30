# Catch Up

Gets you back into old work with as little reading as possible, or clears it
out when it is no longer needed. Adapted from the `catch-up` skill in
[t3dotgg/tstack](https://github.com/t3dotgg/tstack) for solo work across many
repositories and several agent harnesses.

## How to use it

Say "catch up" or "catch me up". The skill picks a mode from where you are:

| Where you are | Mode | What you get |
|---|---|---|
| A feature branch, a named PR, a T3 Code thread or an Antigravity conversation | Thread | A drop-or-continue call, a local rebase if continuing, and a four-line summary |
| A project folder with no PR in play | Project | The status file compared with what actually happened, then the same summary |
| A folder of many repositories, such as `~/Projects` | Portfolio | Every open PR sorted into Drop, Ready to merge, Needs you, In progress or Stuck, plus leftover worktrees and branches |

## What it will not do without asking

It reads, fetches and rebases locally on its own. It asks once before closing a
PR or issue, pushing, removing a worktree or branch, stopping processes, or
settling a thread. It never merges a PR, closes a PR you did not author, drops
a stash, or touches uncommitted or unpushed work.

## Where it runs

Claude Code, Codex, Antigravity, and T3 Code. It is listed in
`scripts/shared-skills.txt`, so `scripts/sync-skills.sh` links it into all of
them. It uses T3 Code's thread tools or Antigravity's conversation service when
they are present and falls back to `git` and `gh` otherwise.

## Requirements

- An authenticated GitHub CLI (`gh`).
- Optional: a Linear connection, to check the status of issues named in branch
  names or PR titles.

## Helper scripts

Both are read-only unless noted.

- `scripts/open-prs [owner/repo]` lists every open PR you authored, oldest
  first, with days idle, draft state, mergeability, CI and review state.
- `scripts/local-state [--fetch] [dir ...]` lists worktrees and leftover local
  branches. `--fetch` runs `git fetch --prune` first.
