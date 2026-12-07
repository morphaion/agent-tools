# commit-guard hook

Issue: https://github.com/morphaion/agent-tools/issues/9

## Goal

Turn the commit and pull request rules into a mechanism, in every Morphaion repository through the `morphaion` plugin: no Claude attribution in commits or pull requests, consent before each commit and push, pull requests merged only by Ismail, no force pushes, and extra care for pushes to `main`.

## Approach

1. **One script, one hook.** `plugins/morphaion/hooks/hooks.json` registers a `PreToolUse` hook with matcher `Bash`. It runs `plugins/morphaion/hooks/commit-guard.sh` from `${CLAUDE_PLUGIN_ROOT}`. The script reads the tool input JSON from stdin and prints a decision as JSON:
   - `deny` with a reason, for attribution, merge and force push;
   - `ask` with a reason, for commit, push and push to `main`;
   - nothing (exit 0), for everything else, so harmless commands never prompt.
   The script uses `jq` and bash only. `jq` is already a requirement of the existing repository hooks.
2. **Parse the command, not the text.** Split the command line on `&&`, `||`, `;`, `|` and newlines, and look at each segment. A segment matches `git` (optionally `git -C <dir>` or `git -c k=v`) followed by the subcommand, or `gh pr create|edit|merge`. This catches `cd x && git commit`, and a `git log --grep commit` stays harmless because the subcommand is `log`.
3. **Attribution check on the message, not the whole command.** Extract the text of `-m`, `-F <file>` (read the file if it exists), and heredoc bodies, and for `gh pr` the `--body`, `--body-file` and `--title` values. Deny when the text contains `Co-Authored-By: Claude` (any case) or `Generated with [Claude Code]`. A `-F` file that cannot be read is not denied; the commit fails later anyway.
4. **Protected branch.** `git push` to `main` is detected from an explicit `main`, `HEAD:main`, or the current branch being `main` (`git branch --show-current`). It asks, with a warning.
5. **Force push.** Deny `--force`, `-f` and `--force-with-lease` on `git push`. `--force-if-includes` is not used in this workflow and is denied too, because it starts with `--force`.
6. **Skill.** `open-pr` step 4: replace "plus the trailer this repository's rules ask for" with "no trailer: no Claude attribution in commit messages or pull requests".
7. **README.** Add a short "Hooks" section to the root `README.md` listing the four rules.

## Steps

1. `plugins/morphaion/hooks/hooks.json` and `plugins/morphaion/hooks/commit-guard.sh`.
2. `plugins/morphaion/hooks/test/commit-guard-test.sh`: feeds sample `tool_input` JSON and checks the decision for every row of the table in the issue, plus harmless commands (`git status`, `git log --grep commit`, `gh pr view`, `gh pr list`, `git diff`). Uses a temporary directory for `-F` files.
3. Update the `open-pr` skill and the README.
4. Check: `claude --plugin-dir ./plugins/morphaion` in `core` and `strategy`; try one command of each kind and confirm the decision.
5. Pull request with `Closes #9`, gate results, and the test output.

## Open questions

- **Scope of "ask" for `git commit`.** The issue says every commit asks. Confirm this is wanted even in auto mode, since it slows the rhythm of an agent working on a branch. Proposed: keep it; it is the explicit consent rule.
- **Fallback when `jq` is missing.** Proposed: the hook exits 0 without a decision and prints a warning on stderr, so a missing tool does not block work; the rules still hold in the instructions.
- **Hook reach.** The hook runs only where the plugin is enabled. `morphaion` is enabled in `core`, `spec` and `strategy`, not in `github-profile`. That repository has no commits in this workflow, so this is accepted.

## Gate

- `shellcheck plugins/morphaion/hooks/*.sh` (if available), then `plugins/morphaion/hooks/test/commit-guard-test.sh`.
