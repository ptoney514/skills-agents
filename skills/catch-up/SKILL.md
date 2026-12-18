---
name: catch-up
description: Get the user back into old work with minimal reading, or clear it out if it is no longer needed. Use when the user says "catch up", "catch me up", "where was I", "what's open", "what's stale", or asks to triage or clean up old PRs, threads, branches or worktrees. Works on one thread, branch or PR, on a non-code project folder, or as a sweep across every repository. Works in Claude Code, Codex, Antigravity and T3 Code.
---

# Catch Up

Get the user back into flow on old work with as little reading as possible, or
clear the work out when it is no longer needed. The user works alone across many
repositories with several agents (Claude Code, Codex, Antigravity, T3 Code
threads), so "someone else already did this" usually means another of their own
sessions. This skill is shared by all of those harnesses. Run `scripts/` paths
from this skill's own folder.

## Pick the mode

| Situation | Mode |
|---|---|
| Inside a T3 Code thread or Antigravity conversation with work in it, or on a feature branch, or the user names a PR or branch | **Thread** |
| In a project folder with no PR in play (decks, video, docs, or `main` with no branch work) | **Project** |
| In a folder of many repositories (such as `~/Projects`), or the user asks what is open or stale everywhere | **Portfolio** |

If two fit, use the narrower one and offer the wider one in the last line.

## Harness

Work out which harness this is, use its thread tools when present, and fall back
to `git` and `gh` otherwise. Never fail a step because a harness tool is
missing: do the fallback and carry on.

- **T3 Code:** tools such as `t3_thread_organize` or `list_thread_pull_requests`
  are available (search for them if tools are deferred).
- **Antigravity:** `ANTIGRAVITY_CONVERSATION_ID` is set in the shell. Threads are
  conversations, managed through a local HTTP service. Read Antigravity's
  built-in `conversations` skill for the endpoint, headers and payloads before
  the first call. If the sandbox blocks the call, rerun only that command
  outside it.
- **Anything else** (Claude Code or Codex in a terminal): fallback column.

| Step | T3 Code | Antigravity | Fallback |
|---|---|---|---|
| This thread's PRs | `list_thread_pull_requests` | `gh pr view` on the current branch | same |
| PR state and checks | `pull_request_read` | `gh pr view --json state,mergeable,statusCheckRollup,reviewDecision` | same |
| Other threads | `t3_thread_list` (`allProjects`), `t3_thread_search` | `ListConversations` | none: PRs and worktrees only |
| Stop what this thread started | recorded task ID or PID; `unwatch_pull_request` | `manage_task` `list`, then `kill` by `TaskId`; `manage_subagents` for subagents | recorded task ID or PID |
| Finish a dropped thread | `t3_thread_organize` `settle` as the last tool call | `UpdateConversation` on `$ANTIGRAVITY_CONVERSATION_ID` with `annotations` `{"archived": true, "tags": ["dropped"]}` as the last call | remove the clean worktree and local branch |
| Park until a date | `t3_thread_organize` `snooze` with `snoozedUntil` | a dated line in the status file | same |
| Give an orphan PR a thread | `t3_thread_launch` | report it | report it |

In Antigravity, `tags` replaces the whole tag list: read the conversation's
current tags with `GetConversation` first and send them back with the new one.

## What a catch-up request authorizes

Saying "catch up" authorizes investigating, not changing anything other people
or other machines can see.

- **Without asking:** reading anything; fetching; rebasing and running checks
  locally or in a disposable worktree; updating a status file.
- **Ask once first, in one yes/no question after the summary:** closing a PR or
  issue, pushing (including `--force-with-lease`), removing a worktree or local
  branch, stopping processes, and settling or archiving the thread. Name each
  action and its target in the question. One yes covers the listed actions.
- **Never, in any mode:** merge a PR, close a PR the user did not author, delete
  a branch with unpushed commits, drop a stash, or touch uncommitted files.
  Report these instead.

Follow the project's own `CLAUDE.md` and `AGENTS.md` first; they win over this
skill.

---

## Thread mode

### 1. Is the work still needed?

Fetch `origin` and check live GitHub and the current default branch:

- Was the PR already merged or closed?
- Does the problem still exist on the default branch, or was it fixed, removed
  or made obsolete?
- Did another session land or open the same change? Search merged and open PRs
  and recent default-branch commits for the same files or issue.
- Does the branch name, PR title or PR body name a Linear issue (a key such as
  `PJT-252`)? If Linear tools are available, read its status. Done, cancelled
  or duplicate is strong evidence to drop; note a reassigned or re-scoped issue.
  If Linear is not connected, say the issue was not checked.
- Is there local work that never reached the PR: uncommitted files, unpushed
  commits, or entries in `git stash list` made on this branch? Report it. It
  blocks a Drop until the user says what to do with it.
- Is it still worth the user's attention?

Choose **Drop** only when the evidence is clear. Choose **Continue** when the
work is still needed or the call is borderline.

### 2A. Drop

Give the evidence in two or three lines, list the actions below that apply, and
ask once. After a yes:

1. **Close** this thread's open PRs, and issues it opened, each with a one-line
   comment that starts "Closed during catch-up by <your model or harness
   name>:" and gives the reason, linking the PR or commit that replaced it if
   there is one.
2. **Clean up** what this thread started (dev servers, watchers, tunnels, temp
   databases) by recorded handle only: task ID, or PID after checking its
   command line. Never by port, name or pattern.
3. **Remove** the thread's worktree and local branch if the worktree is clean
   and the branch has nothing unpushed. Otherwise leave both and say why.
4. **Settle** the thread as the harness table says, as the last call. If any
   close failed, leave the thread unsettled and report the blocker.
5. Post a three-line receipt: what was closed, why, what was left behind.

### 2B. Continue

1. **Modernize:**
   - Read what changed on the base branch since the branch diverged and look
     for conceptual conflicts: changed APIs, moved or deleted paths, new
     invariants. A clean rebase does not prove the change still fits.
   - If the goal holds but the implementation no longer fits, stop before
     pushing and put the smallest credible rewrite in the summary.
   - Otherwise rebase onto the fresh base (in a disposable worktree if the
     active one has uncommitted edits), compare with `git range-diff`, and run
     the focused checks for the touched area. Do not push yet.
   - With no PR yet, rebase a clean local branch and leave dirty edits alone.
2. **Summarize** with the format below. Leave the thread unsettled.
3. **Ask once** whether to push the rebased branch. After a yes, push with
   `--force-with-lease` against the pre-rebase head SHA. If nothing needed
   rebasing, skip the question.

---

## Project mode

For folders where the work is not a PR.

1. Read the status file (`STATUS.md`, `PROJECT_STATUS.md`, or the status
   section of `AGENTS.md` or `CLAUDE.md`), then `git log` since its last edit,
   `git status`, `git stash list`, and the newest files in the output folders.
   If the status file or recent commits name a Linear issue and Linear tools
   are available, read its status too.
2. Compare the file with reality: what it says is next, and what was actually
   done since.
3. Summarize with the format below.
4. If the status file is out of date, update it to match and say so. If the
   project has none, offer to create `STATUS.md`; do not create it unasked.

---

## Portfolio mode

1. **Gather** (run in parallel; both are read-only):
   - `scripts/open-prs` lists every open PR the user authored, oldest first,
     with days idle, draft state, mergeability, CI and review state.
   - `scripts/local-state --fetch <folder>` lists worktrees and leftover local
     branches for every repository under the folder.
   - In T3 Code, `t3_thread_list` with `allProjects`; in Antigravity,
     `ListConversations`; to match threads to PRs.
   - For PRs whose branch or title names a Linear issue, that issue's status,
     if Linear tools are available.
2. **Sort** every PR into one bucket. Check before guessing: for any PR idle
   more than 30 days, confirm with `gh` whether its change already landed
   another way.

   | Bucket | Test |
   |---|---|
   | **Drop** | Already landed another way, superseded, Linear issue done or cancelled, repo abandoned, or a stale mockup or plan with no follow-up |
   | **Ready to merge** | Not a draft, mergeable, CI green or none required |
   | **Needs you** | Waiting on one decision or review from the user |
   | **In progress** | Touched in the last 14 days and not ready |
   | **Stuck** | Conflicting or failing CI and idle more than 14 days |

3. **Report** as one table per bucket, Drop first, at most one line per PR:
   linked PR, days idle, and a reason of ten words or fewer. Then:
   - Local leftovers per repository: counts of clean worktrees on gone or
     merged branches, and gone branches, that are safe to remove.
   - In T3 Code or Antigravity: threads with no PR, and open PRs with no
     thread.
   - One recommended next action.
4. **Ask once** which buckets to act on. On approval:
   - Drop: close each with the one-line comment from Thread mode, then remove
     its clean worktree and local branch.
   - Local leftovers: remove only clean worktrees and branches whose upstream
     is gone; skip anything dirty or unpushed and list what was skipped.
   - Ready to merge: list them for the user. Do not merge.
   - Stuck or Needs you: offer to run Thread mode on the top one.

---

## Summary format

Plain English, scannable in 15 seconds. No commit logs, no diff play-by-play.

- **What this is:** one sentence on the problem and why it still matters.
- **Where it's at:** PR or file link, what is built, rebase or rework status,
  live CI and review state.
- **What's left:** one to three bullets of real blockers or remaining work.
- **Next step:** one action or one decision, recommendation first.
