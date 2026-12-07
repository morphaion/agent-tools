#!/usr/bin/env bash
# Tests for commit-guard.sh: feeds it Bash tool inputs and checks the decision
# (deny, ask, or none). Run from anywhere; exits 1 if a case fails.
set -uo pipefail

hook="$(cd "$(dirname "$0")/.." && pwd)/commit-guard.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Two repositories: one on main, one on an issue branch.
for b in main 9-topic; do
  git init -q -b "$b" "$tmp/$b"
done
printf 'Fix it (#9)\n\nCo-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>\n' >"$tmp/9-topic/bad-msg.txt"
printf 'Fix it (#9)\n' >"$tmp/9-topic/good-msg.txt"
printf 'Closes #9\n\n🤖 Generated with [Claude Code](https://claude.com/claude-code)\n' >"$tmp/9-topic/bad-body.md"

pass=0 fail=0
check() { # check <want> <branch dir> <command>
  local want=$1 dir=$tmp/$2 cmd=$3 out got
  out=$(jq -nc --arg c "$cmd" --arg d "$dir" '{tool_name: "Bash", tool_input: {command: $c}, cwd: $d}' | bash "$hook")
  got=none
  [[ -z "$out" ]] || got=$(jq -r '.hookSpecificOutput.permissionDecision' <<<"$out")
  if [[ "$got" == "$want" ]]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    printf 'FAIL want %-4s got %-4s  %s\n      %s\n' "$want" "$got" "$cmd" "$out"
  fi
}

b=9-topic

# Attribution: deny.
check deny $b 'git commit -m "Fix it (#9)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"'
check deny $b "git commit -q -m \"\$(cat <<'EOF'
Fix it (#9)

co-authored-by: claude <noreply@anthropic.com>
EOF
)\""
check deny $b 'git commit -F bad-msg.txt'
check deny $b "cd $tmp/$b && git add -A && git commit --file=bad-msg.txt"
check deny $b 'gh pr create --title "Fix" --body "Closes #9

🤖 Generated with [Claude Code](https://claude.com/claude-code)"'
check deny $b 'gh pr edit 12 --body-file bad-body.md'

# Merge and force push: deny.
check deny $b 'gh pr merge 12 --squash'
check deny $b 'git push --force origin 9-topic'
check deny $b 'git push -f'
check deny $b 'git push -uf origin HEAD'
check deny $b 'git push --force-with-lease'
check deny $b 'git push origin +9-topic'

# Commit and push: ask.
check ask $b 'git commit -m "Fix it (#9)"'
check ask $b 'git commit -F good-msg.txt'
check ask $b "git -C $tmp/$b commit -m x"
check ask $b 'git -c user.name=x commit --amend --no-edit'
check ask $b 'git push -u origin HEAD'
check ask $b 'git push'
check ask $b 'go test ./... && git add -A && git commit -m "x" ; git push'

# Push to main: ask, with the warning.
check ask main 'git push'
check ask main 'git push -u origin HEAD'
check ask $b 'git push origin main'
check ask $b 'git push origin HEAD:main'
check ask $b 'git push origin HEAD:refs/heads/main'
check ask $b 'git push --all'
main_reason=$(jq -nc --arg c 'git push origin HEAD:main' --arg d "$tmp/$b" '{tool_input: {command: $c}, cwd: $d}' | bash "$hook" | jq -r .hookSpecificOutput.permissionDecisionReason)
if [[ "$main_reason" == *"PUSH TO MAIN"* ]]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL main warning missing: $main_reason"; fi

# Deny beats ask in one command.
check deny $b 'git commit -m x && gh pr merge 3'

# Harmless: no decision.
check none $b 'git status --short'
check none $b 'git log --oneline --grep commit'
check none $b 'git diff --stat'
check none $b 'gh pr view 12'
check none $b 'gh pr list --state all'
check none $b 'echo "git push --force" > notes.txt'
check none $b 'grep -rn "gh pr merge" docs/'
check none $b 'git show HEAD:README.md'
check none main 'git switch main && git pull --ff-only'
check none $b 'ls -la'

echo "commit-guard: $pass passed, $fail failed"
(( fail == 0 ))
