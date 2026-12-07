---
name: spec-finding
description: Report a Morphaion spec finding - two places that disagree, or something the spec or grammar does not cover - as an issue in morphaion/spec, linked to the work where it was found. Use when work in core or elsewhere hits a spec problem.
argument-hint: <short description of the finding>
model: haiku
effort: low
allowed-tools: Bash(gh issue create *) Bash(gh issue comment *) Bash(gh issue list *) Bash(gh repo view *) Bash(git branch *) Bash(morphaion-board *)
---

# Spec finding: $ARGUMENTS

1. **Not a duplicate.** `gh issue list -R morphaion/spec --label spec-finding --state open --search "<keywords>"`. If one already covers it, comment there instead and stop.
2. **Gather.** From the work at hand: where it was found (repository, file, issue or PR), each location that disagrees as `file:line` with what it says, which side is the source of truth (`docs/model.md` for the model, `docs/grammar.ebnf` for syntax; "not known yet" is allowed), and a proposed fix if there is one.
3. **Create.** `gh issue create -R morphaion/spec --label spec-finding --label <area:model|area:language> --assignee @me` with a short title naming the concept, and a body with the sections **Found in**, **What disagrees**, **Source of truth**, **Proposed fix**. Add the label `gap` when the spec lacks the construct altogether.
4. **Board.** `morphaion-board set <new issue URL> "To Do"` when the current work waits on it, otherwise `"Backlog"`.
5. **Link back.** If the current branch belongs to an issue (`<n>-…`), `gh issue comment <n> --body "Spec finding: <new issue URL>"`.
6. **Report** the issue URL in one line. The spec is changed in morphaion/spec, never from here.
