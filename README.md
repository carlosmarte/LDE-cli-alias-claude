# LDE-cli-alias-claude

Shell shortcuts for Claude Code, with a consistent Fable model profile and session/workflow commands. The shortcuts live in [`claude.sh`](claude.sh) and work in Bash and Zsh.

## Install

Install the file in a shared location:

```sh
mkdir -p /Users/Shared/LDE/cli-aliases
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-claude/main/claude.sh \
  -o /Users/Shared/LDE/cli-aliases/claude.sh
```

Add the matching source line to `~/.zshrc` or `~/.bashrc`:

```sh
source /Users/Shared/LDE/cli-aliases/claude.sh
```

Alternatively, source `claude.sh` directly from a local checkout. Open a new shell or run `source ~/.zshrc` / `source ~/.bashrc` to load the functions.

Claude Code must be installed separately and available as `claude`. The default appended prompt file is `$HOME/.claude/fable-system-prompt.md`; create it before using the Fable shortcuts, or set `FABLE_SYSTEM_PROMPT_FILE` to another path. The path is quoted, so spaces are supported. Set `CLAUDE_BIN` before sourcing the file to use a custom executable path.

## Fable shortcuts

All Fable shortcuts use `--model fable`, append the configured prompt file with `--append-system-prompt-file`, disable prompt snapshots with `--system-prompt-snapshot off`, and default to `--permission-mode bypassPermissions`.

| Function | What it does |
|---|---|
| `fable [prompt]` | Start a new Fable session. |
| `fablec [prompt]` | Continue the most recent session. |
| `fabler [session-id]` | Resume a session or open the session picker. |
| `fabley`, `fableyc`, `fableyr` | Short-name equivalents for fresh, continue, and resume. |
| `fablew [prompt]` | Start in a worktree and tmux using `--worktree --tmux`. |
| `fablebg [prompt]` | Start a background session using `--bg`. |
| `fableagent <name> [prompt]` | Use a named Claude Code agent. |
| `fableagents [args]` | Run the Claude Code `agents` command. |
| `fableattach [args]` | Run the Claude Code `attach` command. |
| `fablelogs [args]` | Run the Claude Code `logs` command. |
| `fablestop [args]` | Run the Claude Code `stop` command. |
| `fablesafe [prompt]` | Use plan permission mode instead of bypassing permissions. |
| `fablerestricted [prompt]` | Use the default permission mode, which prompts according to Claude Code settings. |
| `fablefrompr <PR> [prompt]` | Start from a pull request with `--from-pr`. |
| `fableultrareview [prompt]` | Run `/ultrareview` with high effort. Define that slash command in Claude Code to use it. |

The default Fable mode bypasses permission prompts. Use `fablesafe` or `fablerestricted` when you want permission checks instead.

## General Claude shortcuts

| Function | What it does |
|---|---|
| `clsc` | Continue the most recent Claude Code session. |
| `fablesc` | Continue the most recent session with the Fable profile. |
| `clq "question"` | Run a non-interactive Claude Code prompt. |
| `clfork [prompt]` | Fork the most recent session using the Fable profile. |

These are shell functions rather than aliases, so arguments are forwarded without `eval` and configured executable/prompt paths containing spaces remain intact.

## Update and uninstall

Re-run the `curl` command to update `claude.sh`. To uninstall, remove the `source` line from the shell startup file and delete the installed `claude.sh`.

## License

[MIT](LICENSE)
