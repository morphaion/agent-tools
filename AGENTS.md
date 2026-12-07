# AGENTS.md

Guidance for AI agents (Claude Code, Codex, Cursor and others) working in this repository. Claude Code reads it through `CLAUDE.md`, which adds what is specific to Claude Code.

## What this is

`morphaion/agent-tools` holds the agent tooling shared by the Morphaion repositories (`morphaion/spec`, `morphaion/core`): a Claude Code plugin with the work-tracking workflow (start an issue, open a pull request, report a spec finding, write a handoff note), and the GitHub conventions every repository follows (labels, templates).

Tooling that only one repository needs stays in that repository's `.claude/`. It moves here when a second repository needs it.

## Working here

- Skills and agents are Markdown; scripts are POSIX shell or Bash with `jq` and `gh`, nothing else. A new tool needs a reason in the pull request.
- Board ids (project number, Status field and option ids) live in one place; skills read them from there, never repeat them.
- A change to the workflow itself starts in the `Work tracking` section of the repositories' `AGENTS.md`; the plugin follows it.
- Code, comments, documentation and commit messages in English.

## Work tracking

Work is tracked in GitHub Issues and the organization board (https://github.com/orgs/morphaion/projects/1; Status: Backlog, To Do, In Progress, In Review, Done).

- Every change starts from an issue in this repository. A plan in `agent-workbench/plans/` links its issue, and the issue links the plan.
- Branch `<issue-number>-<short-topic>`; the pull request says `Closes #<n>`. `main` is protected: changes land only through pull requests, and a maintainer merges.
- Work that spans repositories has one issue per repository, linked to each other.

## Agent workbench

Use `agent-workbench/` for anything produced while working that is not part of the tooling:

- `plans/`: a plan before a non-trivial change (one file per task)
- `notes/`: findings, design drafts
- `sessions/`: a short handoff note at the end of a working session
- `scratch/`: throwaway files; ignored by git

At the end of a session, write a handoff note in `sessions/` named `YYYY-MM-DD-topic.md`.
