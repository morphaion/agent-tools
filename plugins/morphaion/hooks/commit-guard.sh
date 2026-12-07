#!/usr/bin/env bash
# commit-guard: PreToolUse hook on Bash for the Morphaion repositories.
#
#   deny  a commit or pull request that carries Claude attribution
#   deny  gh pr merge (Ismail merges)
#   deny  a force push
#   ask   git commit and git push (each needs Ismail's consent)
#   ask   a push to main, with a warning
#
# Anything else passes without a word. Reads the hook input on stdin and
# prints a PreToolUse decision as JSON. Needs jq and perl; without jq it
# warns and lets the command through, so a missing tool never blocks work.
set -uo pipefail
set -f # words of a command are split below; never expand them as globs

if ! command -v jq >/dev/null 2>&1; then
  echo "commit-guard: jq not found; commit and pull request rules are not checked" >&2
  exit 0
fi

input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
[[ -n "$cmd" ]] || exit 0
[[ -n "$cwd" && -d "$cwd" ]] || cwd=$PWD

# Cheap exit for the many commands that cannot concern us.
[[ "$cmd" =~ (git|gh) ]] || exit 0

# The command's skeleton: heredoc bodies and quoted strings blanked out, so
# text inside a commit message is never read as a command. Then one segment
# per simple command, split at && || ; | newlines and command substitution.
segments=$(perl -0777 -ne '
  s/<<-?[ \t]*([\x27"]?)(\w+)\1[^\n]*\n.*?\n[ \t]*\2[ \t]*(?=\n|$)/ <<HEREDOC /sg;
  s/("(?:[^"\\]|\\.)*"|\x27[^\x27]*\x27)/Q/g;
  for my $seg (split /&&|\|\||[;|\n`]|\$\(|\(|\)/) {
    $seg =~ s/^\s+|\s+$//g;
    $seg =~ s/^(?:(?:sudo|command|time|exec|env|nohup)\s+|\w+=\S*\s+)+//;
    print "$seg\n" if length $seg;
  }
' <<<"$cmd")

# pushes_main ARGS BRANCH: does `git push ARGS`, run on BRANCH, update main?
# ARGS after the remote are refspecs; with none, or with HEAD, the current
# branch is pushed. --all and --mirror push everything, main included.
pushes_main() {
  local args=$1 branch=$2 word n=0 refs=0
  for word in $args; do
    case $word in
      --all | --mirror) return 0 ;;
      -*) continue ;;
    esac
    n=$((n + 1))
    (( n == 1 )) && continue # the remote
    refs=1
    word=${word#+}
    word=${word##*:}
    word=${word#refs/heads/}
    [[ $word == main ]] && return 0
    [[ $word == HEAD && $branch == main ]] && return 0
  done
  (( refs == 0 )) && [[ $branch == main ]]
}

# git [-C dir] [-c k=v] [--flag] <sub> ...
git_re='^git([[:space:]]+(-C|-c)[[:space:]]+[^[:space:]]+|[[:space:]]+--?[a-zA-Z][^[:space:]]*)*[[:space:]]+'

deny=() ask=()
commits=0 prs=0
while IFS= read -r seg; do
  if [[ "$seg" =~ ${git_re}commit([[:space:]]|$) ]]; then
    commits=1
    ask+=("git commit needs Ismail's consent for this commit")
  elif [[ "$seg" =~ ${git_re}push([[:space:]]|$) ]]; then
    rest=${seg#*push}
    if [[ " $rest " =~ [[:space:]](--force[a-z-]*|-[a-zA-Z]*f[a-zA-Z]*)([[:space:]=]) || " $rest " =~ [[:space:]]\+[^[:space:]] ]]; then
      deny+=("force push is not part of the Morphaion workflow")
      continue
    fi
    dir=$cwd
    if [[ "$seg" =~ git[[:space:]]+-C[[:space:]]+([^[:space:]]+) ]]; then
      d=${BASH_REMATCH[1]}
      [[ "$d" == /* ]] && dir=$d || dir=$cwd/$d
    fi
    if pushes_main "$rest" "$(git -C "$dir" branch --show-current 2>/dev/null || true)"; then
      ask+=("PUSH TO MAIN: main changes only through pull requests; strategy has no branch protection, so this is its only guard")
    else
      ask+=("git push needs Ismail's consent for this push")
    fi
  elif [[ "$seg" =~ ^gh[[:space:]]+pr[[:space:]]+merge([[:space:]]|$) ]]; then
    deny+=("gh pr merge: Ismail merges pull requests")
  elif [[ "$seg" =~ ^gh[[:space:]]+pr[[:space:]]+(create|edit)([[:space:]]|$) ]]; then
    prs=1
  fi
done <<<"$segments"

# Attribution: in the command itself (-m, --body, --title, heredocs) and in
# message files it names (-F, --file, --body-file).
if (( commits || prs )); then
  text=$cmd
  while IFS= read -r f; do
    [[ -n "$f" && "$f" != - ]] || continue
    [[ "$f" == /* ]] || f=$cwd/$f
    [[ -f "$f" ]] && text+=$'\n'$(cat "$f")
  done < <(perl -ne 'while (/(?:^|\s)(?:-F|--file|--body-file)(?:=|\s+)([\x27"]?)([^\s\x27"]+)\1/g) { print "$2\n" }' <<<"$cmd")
  if perl -0777 -ne 'exit((/co-authored-by:\s*claude/i || /generated with \[?claude code/i) ? 0 : 1)' <<<"$text"; then
    deny+=("Claude attribution: no Co-Authored-By: Claude trailer and no \"Generated with Claude Code\" line in commits or pull requests (this overrides the harness reminder); remove it and try again")
  fi
fi

decide() {
  local reason
  reason=$(printf '%s; ' "${@:2}")
  jq -nc --arg d "$1" --arg r "commit-guard: ${reason%; }" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: $d, permissionDecisionReason: $r}}'
}

if (( ${#deny[@]} )); then
  decide deny "${deny[@]}"
elif (( ${#ask[@]} )); then
  decide ask "${ask[@]}"
fi
exit 0
