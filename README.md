# agent-tools

Agent tooling shared by the [Morphaion](https://github.com/morphaion) repositories.

- **Workflow plugin** `morphaion` for Claude Code: start an issue, open a pull request, report a spec finding, write a handoff note, all in step with the [Morphaion board](https://github.com/orgs/morphaion/projects/1).
- **GitHub conventions**: the labels of every repository in [`github/labels.json`](github/labels.json), applied with [`scripts/sync-labels.sh`](scripts/sync-labels.sh) (`--dry-run` first). Issue forms and the pull request template are organization defaults in [morphaion/.github](https://github.com/morphaion/.github).
- **Model and effort policy** for agents and skills: [`AGENTS.md`](AGENTS.md#model-and-effort).

## The workflow plugin

Install it once (Claude Code 2.1.275 or later):

```
/plugin install morphaion --marketplace morphaion/agent-tools
```

The Morphaion repositories also list the marketplace and enable the plugin in their `.claude/settings.json`, so Claude Code offers it when you open one of them.

| Command | Does |
|---|---|
| `/morphaion:start-issue <n>` | assigns the issue, moves it to In Progress, branches from an up-to-date `main` (`<n>-<topic>`), writes a plan for non-trivial work |
| `/morphaion:open-pr` | runs the gate and the reviewer, commits and pushes after your yes, opens the PR with `Closes #n`, moves the issue to In Review |
| `/morphaion:spec-finding <what>` | opens a `spec-finding` issue in morphaion/spec and links it to the current work (Claude may also run it by itself) |
| `/morphaion:handoff [topic]` | writes the session note in `agent-workbench/sessions/` |

The skills move cards with `morphaion-board` (in `plugins/morphaion/bin/`, on Claude's `PATH` while the plugin is enabled): `morphaion-board set core#4 "In Review"`, `get core#4`, `statuses`. It looks up the board's fields by name, so board changes need no change here.

### Hooks

`commit-guard` ([`hooks/commit-guard.sh`](plugins/morphaion/hooks/commit-guard.sh)) checks every Bash command Claude runs in a repository that enables the plugin:

| Command | Decision |
|---|---|
| a commit message or pull request with a `Co-Authored-By: Claude` trailer or a "Generated with Claude Code" line | denied |
| `gh pr merge` | denied: Ismail merges |
| a force push (`--force`, `-f`, `--force-with-lease`, `+refspec`) | denied |
| `git commit`, `git push` | asks, so each one has your consent, also in auto mode |
| a push that updates `main` | asks, with a warning: `strategy` has no branch protection |

Other commands pass without a prompt. Text inside commit messages and heredocs is not read as commands. Tests: `plugins/morphaion/hooks/test/commit-guard-test.sh`. The hook needs `jq` and `perl`; without `jq` it warns and lets commands through.

To try a change to the plugin before it is merged: `claude --plugin-dir ./plugins/morphaion`.

Guidance for agents working here: [`AGENTS.md`](AGENTS.md).

## License

Apache 2.0, see [`LICENSE`](LICENSE).
