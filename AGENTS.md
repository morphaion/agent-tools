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

Work is tracked in GitHub Issues and the organization board (https://github.com/orgs/morphaion/projects/1; Status: Backlog, To Do, In Progress, In Review, Done, Canceled).

- Every change starts from an issue in this repository. A plan in `agent-workbench/plans/` links its issue, and the issue links the plan.
- Branch `<issue-number>-<short-topic>`; the pull request says `Closes #<n>`. `main` is protected: changes land only through pull requests, and a maintainer merges.
- Work that is dropped: close the issue as not planned (`gh issue close --reason "not planned"`) with a comment saying why, and set Status to Canceled.
- Work that spans repositories has one issue per repository, linked to each other.

## Model and effort

Every agent and skill names its `model` and `effort` in its frontmatter, so cost stays low and predictable. Morphaion is run on a hobby budget.

- **Haiku** for mechanical work: running a command and sorting its output, moving cards, filling a template.
- **Sonnet** for judgment: reviewing a change, writing Morph, checking a claim against its source.
- **Opus** never by default. A session that needs it (a design decision about the model) chooses it with `/model`, not an agent.
- **Effort** `low` unless the task needs more; `medium` for reviews, `high` only for work whose whole point is depth.
- **Agents** set `maxTurns`, so a run that goes wrong stops early.
- **Skills** that need the conversation (they write about the work just done) keep `model: inherit` and run in the main context. Skills that only read files run forked (`context: fork`), so their reading stays out of the main context.

| Name | Kind | Repository | Model | Effort | Turns | Note |
|---|---|---|---|---|---|---|
| `core-reviewer` | agent | core | sonnet | medium | 25 | review against fixed rules |
| `spec-reviewer` | agent | spec | sonnet | high | 30 | meaning of a change; runs once per spec PR |
| `example-triager` | agent | core | haiku | medium | 30 | runs the parser, sorts failures; unclear ones go back to the session |
| `sufficiency-tester` | agent | spec | sonnet | high | 40 | writes a whole process in Morph; rare |
| `source-checker` | agent | spec | sonnet | low | 40 | web reading; compares claim and quote |
| `spec-consistency` | skill | spec | sonnet | low | | forked, `agent: Explore` |
| `whitepaper-sync` | skill | spec | sonnet | low | | forked |
| `decide` | skill | spec | inherit | medium | | edits the spec in the session |
| `release` | skill | spec | inherit | low | | a checklist |
| `morph-construct` | skill | core | inherit | | | the coding session's own model |
| `start-issue` | skill | plugin | haiku | low | | `gh` calls only |
| `spec-finding` | skill | plugin | haiku | low | | fills the spec-finding form |
| `open-pr` | skill | plugin | inherit | low | | writes the PR from the work just done |
| `handoff` | skill | plugin | inherit | low | | writes the session note from the conversation |

The main session: Sonnet at medium effort for everyday work. Switch to Opus (`/model`) only for a design session on the model itself, and back afterwards.

## Agent workbench

Use `agent-workbench/` for anything produced while working that is not part of the tooling:

- `plans/`: a plan before a non-trivial change (one file per task)
- `notes/`: findings, design drafts
- `sessions/`: a short handoff note at the end of a working session
- `scratch/`: throwaway files; ignored by git

At the end of a session, write a handoff note in `sessions/` named `YYYY-MM-DD-topic.md`.
