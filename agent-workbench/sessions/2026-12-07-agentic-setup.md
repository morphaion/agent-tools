# 2026-12-07: Agentic setup of the Morphaion repositories

## Done

- **Per-repository Claude Code config** (`.claude/`, tracked): core has a format-and-vet hook on every `.go` edit, the gate on stop, and the `core-reviewer` agent; spec has the document sync reminder, the `spec-consistency` skill, the `spec-reviewer` agent and the `/decide` skill. Commits core ab82d7c, spec 4691302; morphaion/spec#4 (PR #15), morphaion/spec#5 (PR #16).
- **AGENTS.md** is the tool-neutral guidance in core, spec and agent-tools; `CLAUDE.md` imports it and adds the Claude Code specifics. morphaion/core#4, morphaion/spec#1, morphaion/agent-tools#1.
- **Work tracking on GitHub**: org board https://github.com/orgs/morphaion/projects/1 with Status Backlog, To Do, In Progress, In Review, Done, Canceled; `main` protected (pull requests only, no required approval, merged branches deleted); the flow is in the **Work tracking** section of each `AGENTS.md`.
- **GitHub conventions**: labels as data (`github/labels.json`, `scripts/sync-labels.sh`, applied to all four repositories); organization issue forms (task, spec finding, decision) and the pull request template in morphaion/.github. morphaion/agent-tools#2, morphaion/.github#1.
- **Model and effort policy** in `AGENTS.md` here: Haiku for mechanical work, Sonnet for judgment, Opus never by default, `maxTurns` on agents. morphaion/agent-tools#5; applied in morphaion/core#8 and morphaion/spec#10.
- **Workflow plugin** `morphaion` (marketplace `agent-tools`): `/morphaion:start-issue`, `open-pr`, `spec-finding`, `handoff`, and `morphaion-board`. morphaion/agent-tools#3; enabled in morphaion/core#10 and morphaion/spec#12.
- **First real runs**: `spec-reviewer` over spec 0c53fd5 found one real gap (morphaion/spec#14) and one false positive; `spec-finding` filed it.

## Decisions (Ismail)

- GitHub Issues and the org board replace Jira for Morphaion; branch and pull request per issue; Ismail merges.
- `agent-tools` is its own repository; `main` is protected in every repository; agent guidance moves to `AGENTS.md`.
- Status set: Backlog, To Do, In Progress, In Review, Done, Canceled.
- Cost: a hobby budget. Everyday sessions on Sonnet at medium effort; Opus only for design sessions on the model.

## Open

- The plugin has no icon: the logo in spec `brand/` is not licensed, so it was not copied. Ismail's call.
- The board's built-in workflows are off (the API cannot turn them on); the skills move cards by hand. They can be turned on in the project settings.
- Lesson: check reviewer findings before filing them (one of three was a false positive).

## Next

1. A new session on Sonnet in `core`: `/morphaion:start-issue 1` (parser milestone 4; plan accepted in `core/agent-workbench/plans/2026-12-07-morph-instances.md`).
2. Then morphaion/core#2 (examples) with the `example-triager` agent (morphaion/core#6), and morphaion/core#3 (CI) together with the spec CI (morphaion/spec#2).
