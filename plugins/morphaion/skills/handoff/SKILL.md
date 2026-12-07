---
name: handoff
description: Write the handoff note at the end of a working session in a Morphaion repository - what changed, decisions, what is next - in agent-workbench/sessions/, with links to the issues and pull requests it touched.
argument-hint: "[topic]"
disable-model-invocation: true
model: inherit
effort: low
---

# Handoff note

1. **Name.** `agent-workbench/sessions/YYYY-MM-DD-<topic>.md` with today's date; `<topic>` is `$ARGUMENTS` or two to four words for the session's main work. If the file exists, add to it.
2. **Content.** Use the template in `agent-workbench/README.md`: **Done**, **Decisions**, **Next**. Plain sentences. Name each issue and pull request as `owner/repo#n` with its state; give commit hashes for what landed. Decisions say who decided. Next is the first thing the next session does, in order.
3. **Where it lands.** On an issue branch, the note is part of that pull request: say so and leave the commit to the `open-pr` flow. On `main`, do not commit there: propose a branch `<n>-handoff` for the issue the session worked on most, and wait for consent.
4. **Report** the path of the note and its Next list.
