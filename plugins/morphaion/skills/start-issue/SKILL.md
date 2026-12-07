---
name: start-issue
description: Start work on a GitHub issue of a Morphaion repository - assign it, move it to In Progress on the board, branch from an up-to-date main, and write a plan for non-trivial work.
argument-hint: <issue number>
disable-model-invocation: true
model: haiku
effort: low
allowed-tools: Bash(gh issue view *) Bash(gh issue edit *) Bash(gh issue comment *) Bash(gh repo view *) Bash(morphaion-board *) Bash(git status *) Bash(git switch *) Bash(git pull *) Bash(git branch *)
---

# Start issue $ARGUMENTS

Follow the **Work tracking** section of this repository's `AGENTS.md`. Stop and ask when a step does not fit.

1. **Read the issue.** `gh issue view $ARGUMENTS --json number,title,body,state,assignees,labels,url`. If it is closed, or there is no issue number, stop and say so.
2. **Clean start.** `git status --short`. Uncommitted changes that are not yours (made before this session) come along on the new branch and stay out of every commit: name them. Then `git switch main && git pull --ff-only`.
3. **Assign and move.** `gh issue edit $ARGUMENTS --add-assignee @me`, then `morphaion-board set <owner/repo>#$ARGUMENTS "In Progress"` (owner/repo from `gh repo view --json nameWithOwner --jq .nameWithOwner`).
4. **Branch.** `git switch -c <n>-<topic>`, where `<topic>` is two to four lowercase words from the title, joined by `-`.
5. **Plan, for non-trivial work.** More than one file of real change, or a design choice to make: write `agent-workbench/plans/YYYY-MM-DD-<topic>.md` (goal, approach, steps, open questions; first line links the issue URL), then `gh issue comment $ARGUMENTS --body "Plan: agent-workbench/plans/<file>"`. Show the plan and wait for approval before changing code.
6. **Report** in two lines: issue, branch, and whether a plan is waiting for approval.
