# Claude Code shell shortcuts (zsh / bash). Source this file from ~/.zshrc or ~/.bashrc.

# ------------------------------------------------------------------------------
# Claude Code — Base Variables (export either one before sourcing to override)
# ------------------------------------------------------------------------------
if [ -z "${CLAUDE_BIN:-}" ]; then
  if [ -x "$HOME/.local/bin/claude" ]; then
    CLAUDE_BIN="$HOME/.local/bin/claude"
  else
    CLAUDE_BIN="claude"   # fall back to whatever is on PATH
  fi
fi
: "${FABLE_PROMPT:=$HOME/.agents/prompts/claude/fable-autonomous_execution_mode.md}"

# Aliases below are single-quoted so the variables expand when the alias runs.
# That keeps argument boundaries intact, including paths that contain spaces.

# ------------------------------------------------------------------------------
# Core Shortcuts (Consistent Naming Matrix)
#   c  = --continue (most recent in cwd)
#   r  = --resume   (interactive picker / search)
#   p  = --permission-mode plan
#   d  = --debug
#   y  = --permission-mode bypassPermissions (YOLO)
#   w  = --worktree --tmux (isolated git worktree)
# ------------------------------------------------------------------------------
alias cl='"$CLAUDE_BIN"'   # fresh session
alias clc='"$CLAUDE_BIN" -c'   # continue the most recent session in cwd
alias clr='"$CLAUDE_BIN" -r'   # resume by id, or open the session picker
alias clp='"$CLAUDE_BIN" --permission-mode plan'   # fresh session in plan mode
alias cle='"$CLAUDE_BIN" --permission-mode acceptEdits'   # fresh session, edits auto-accepted
alias cld='"$CLAUDE_BIN" -d'   # fresh session with debug logging

# Bypass Permissions (YOLO)
alias cldy='"$CLAUDE_BIN" --permission-mode bypassPermissions'   # YOLO fresh
alias cldyc='"$CLAUDE_BIN" --permission-mode bypassPermissions -c'   # YOLO continue
alias cldyr='"$CLAUDE_BIN" --permission-mode bypassPermissions -r'   # YOLO resume

# ------------------------------------------------------------------------------
# Fable Autonomous Execution Mode
#   - Uses --model fable
#   - Uses --append-system-prompt-file to preserve Claude Code native tool harness
#   - Uses --system-prompt-snapshot off so prompt file edits apply immediately on -c/-r
#   (Swap back to --system-prompt-file ONLY if your .md replaces the full harness)
# ------------------------------------------------------------------------------
_FABLE_FLAGS=(
  --model fable
  --append-system-prompt-file "$FABLE_PROMPT"
  --system-prompt-snapshot off
)

alias fable='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}"'   # Fable fresh
alias fablec='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" -c'   # Fable continue
alias fabler='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" -r'   # Fable resume
alias fablep='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode plan --effort xhigh'   # Fable high-effort planning

# Fable + Bypass Permissions (Autonomous YOLO)
alias fabley='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode bypassPermissions'   # Fable YOLO fresh
alias fableyc='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode bypassPermissions -c'   # Fable YOLO continue
alias fableyr='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode bypassPermissions -r'   # Fable YOLO resume

# ------------------------------------------------------------------------------
# High-Leverage Workflow Shortcuts (from CLI capabilities)
# ------------------------------------------------------------------------------
# Isolated parallel execution in a dedicated git worktree + tmux/iTerm2 pane
alias clw='"$CLAUDE_BIN" -w --tmux'   # worktree + tmux pane
alias fableyw='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode bypassPermissions -w --tmux'   # Fable YOLO in a worktree

# Background autonomous daemon + management helpers
alias fablebg='"$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode bypassPermissions --bg'   # Fable YOLO background session
alias clls='"$CLAUDE_BIN" agents'   # list background sessions
alias clat='"$CLAUDE_BIN" attach'   # attach to a background session
alias cllog='"$CLAUDE_BIN" logs'   # print a background session's recent output
alias clstop='"$CLAUDE_BIN" stop'   # stop a background session

# Safe / Troubleshooting / Review modes
alias clsafe='"$CLAUDE_BIN" --safe-mode'   # all customizations disabled
alias clro='"$CLAUDE_BIN" --restricted'   # no command-running tools
alias clpr='"$CLAUDE_BIN" --from-pr'   # resume a session linked to a PR
alias clrev='"$CLAUDE_BIN" ultrareview'   # cloud multi-agent code review (billed)

# ------------------------------------------------------------------------------
# Smart Functions (Handle edge cases aliases cannot)
# ------------------------------------------------------------------------------
# Drop same-named aliases from other alias files, or the definitions below fail to parse.
unalias clsc fablesc clq clfork 2>/dev/null

# Smart Continue: continues most recent session in cwd, or starts fresh if none exists
clsc() {
  "$CLAUDE_BIN" -c "$@" 2>/dev/null || "$CLAUDE_BIN" "$@"
}

# Smart Fable Autonomous Continue: continues in YOLO Fable mode, or starts fresh
fablesc() {
  "$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode bypassPermissions -c "$@" 2>/dev/null \
    || "$CLAUDE_BIN" "${_FABLE_FLAGS[@]}" --permission-mode bypassPermissions "$@"
}

# Quick one-shot headless query (no session saved to disk).
# --bare skips the hooks/LSP startup tax but only authenticates with ANTHROPIC_API_KEY,
# so it is added only when that key is set.
clq() {
  if [ -n "${ANTHROPIC_API_KEY:-}" ]; then
    "$CLAUDE_BIN" --bare -p --no-session-persistence "$@"
  else
    "$CLAUDE_BIN" -p --no-session-persistence "$@"
  fi
}

# Fork current conversation into a new branch session without mutating the original
clfork() {
  "$CLAUDE_BIN" -c --fork-session "$@"
}
