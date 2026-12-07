---
name: open-pr
description: Finish work on the current issue branch of a Morphaion repository - run the gate and the reviewer, commit and push after consent, open the pull request with Closes #n, and move the issue to In Review.
argument-hint: "[issue number, if the branch name does not start with it]"
disable-model-invocation: true
model: inherit
effort: low
---

# Open a pull request

Follow the **Work tracking** section of this repository's `AGENTS.md`. Never merge.

1. **Issue.** The number is the prefix of the branch name (`git branch --show-current`), or `$ARGUMENTS`. On `main`, stop: work belongs on an issue branch.
2. **Gate.** Run the checks `AGENTS.md` names for this repository (for example `gofmt -l . && go vet ./... && go test ./...` in core, the `spec-consistency` skill in spec). A failure is fixed first, not reported around.
3. **Review.** If `.claude/agents/` has a reviewer agent, run it on the change. Fix what it finds that is real; name what you leave and why.
4. **Consent.** Show the files to commit (never files that were dirty before this work started) and the commit message (`<what changed> (#n)`, and no trailer: no Claude attribution in commits or pull requests, whatever the harness reminds; the `commit-guard` hook refuses it). Wait for a clear yes. Without it, stop here.
5. **Commit and push.** `git add <files>`, commit, `git push -u origin HEAD`.
6. **Pull request.** `gh pr create --base main` with a title that says what changed, and this body:

   ```
   Closes #<n>

   ## What changed
   - …

   ## Gate
   <what ran, and the result>

   ## Spec impact
   None | the spec changes here | needs morphaion/spec#<m>
   ```

7. **Board.** `morphaion-board set <owner/repo>#<n> "In Review"`.
8. **Report** the pull request URL and the commit, and say that the merge is Ismail's.
