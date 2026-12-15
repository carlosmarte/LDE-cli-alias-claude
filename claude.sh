# Claude Code shortcuts for Fable.
# Source this file from ~/.zshrc or ~/.bashrc.

: "${CLAUDE_BIN:=claude}"
: "${FABLE_SYSTEM_PROMPT_FILE:=${HOME}/.claude/fable-system-prompt.md}"

_fable_cli() {
  "$CLAUDE_BIN" \
    --model fable \
    --append-system-prompt-file "$FABLE_SYSTEM_PROMPT_FILE" \
    --system-prompt-snapshot off \
    --permission-mode "${FABLE_PERMISSION_MODE:-bypassPermissions}" \
    "$@"
}

fable() { _fable_cli "$@"; }
fablec() { _fable_cli --continue "$@"; }
fabler() { _fable_cli --resume "$@"; }

fabley() { fable "$@"; }
fableyc() { fablec "$@"; }
fableyr() { fabler "$@"; }

fablew() { _fable_cli --worktree --tmux "$@"; }
fablebg() { _fable_cli --bg "$@"; }
fableagent() { _fable_cli --agent "$@"; }
fableagents() { "$CLAUDE_BIN" agents "$@"; }
fableattach() { "$CLAUDE_BIN" attach "$@"; }
fablelogs() { "$CLAUDE_BIN" logs "$@"; }
fablestop() { "$CLAUDE_BIN" stop "$@"; }

fablesafe() {
  FABLE_PERMISSION_MODE=plan _fable_cli "$@"
}

fablerestricted() {
  FABLE_PERMISSION_MODE=default _fable_cli "$@"
}

fablefrompr() { _fable_cli --from-pr "$@"; }

fableultrareview() {
  if [ "$#" -eq 0 ]; then
    _fable_cli --effort high /ultrareview
  else
    _fable_cli --effort high "/ultrareview $*"
  fi
}

clsc() { "$CLAUDE_BIN" --continue "$@"; }
fablesc() { _fable_cli --continue "$@"; }
clq() { "$CLAUDE_BIN" -p "$@"; }
clfork() { _fable_cli --fork-session --continue "$@"; }
