# agent-tools

Agent tooling shared by the [Morphaion](https://github.com/morphaion) repositories.

- **Workflow plugin** for Claude Code: start an issue, open a pull request, report a spec finding, write a handoff note, all in step with the [Morphaion board](https://github.com/orgs/morphaion/projects/1). *(in progress, see #3)*
- **GitHub conventions**: the labels of every repository in [`github/labels.json`](github/labels.json), applied with [`scripts/sync-labels.sh`](scripts/sync-labels.sh) (`--dry-run` first). Issue forms and the pull request template are organization defaults in [morphaion/.github](https://github.com/morphaion/.github).
- **Model and effort policy** for agents and skills: [`AGENTS.md`](AGENTS.md#model-and-effort).

Guidance for agents working here: [`AGENTS.md`](AGENTS.md).

## License

Apache 2.0, see [`LICENSE`](LICENSE).
