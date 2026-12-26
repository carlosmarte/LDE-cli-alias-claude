# LDE-cli-alias-claude

Shell aliases around the Claude Code CLI so common launch modes are a few keystrokes: continue,
resume, plan, bypass permissions, worktrees, background sessions, and a Fable autonomous profile.
Everything lives in a single file, [`claude.sh`](claude.sh), and works in zsh and bash.

## Naming matrix

Shortcuts start with `cl` (default model) or `fable` (Fable profile). Suffixes combine, for
example `fableyc` is Fable + YOLO + continue.

| Suffix | Flag |
|---|---|
| `c` | `--continue` (most recent session in the current directory) |
| `r` | `--resume` (session id, or the interactive picker / search) |
| `p` | `--permission-mode plan` |
| `d` | `--debug` |
| `y` | `--permission-mode bypassPermissions` (YOLO) |
| `w` | `--worktree --tmux` (isolated git worktree) |

## Quick reference

| Shortcut | Mode / Model | Permissions | Session behavior |
|---|---|---|---|
| `cl` / `clc` / `clr` | Default | Standard | Fresh / continue / resume picker |
| `clp` / `cle` | Default | `plan` / `acceptEdits` | Fresh interactive |
| `cld` | Default + `-d` | Standard | Fresh with debug logging (`cld hooks,mcp` filters categories) |
| `cldy` / `cldyc` / `cldyr` | Default | `bypassPermissions` | Fresh / continue / resume picker |
| `fable` / `fablec` / `fabler` | `fable` + prompt | Standard | Fresh / continue / resume picker |
| `fablep` | `fable` + prompt (`xhigh`) | `plan` | High-effort architecture and planning |
| `fabley` / `fableyc` / `fableyr` | `fable` + prompt | `bypassPermissions` | Fresh / continue / resume picker |
| `fableyw` | `fable` + prompt | `bypassPermissions` | Isolated `--worktree` + `--tmux` pane |
| `fablebg "task..."` | `fable` + prompt | `bypassPermissions` | Detached `--bg` background session |
| `clq "question"` | `-p` | Non-interactive | Ephemeral one-shot answer |

Plain `fable`, `fablec`, `fabler` and `fablep` keep permission prompts. The `y` shortcuts,
`fablebg` and `fablesc` bypass them.

## Aliases

`claude` below stands for `$CLAUDE_BIN`, and `<fable>` stands for
`--model fable --append-system-prompt-file "$FABLE_PROMPT" --system-prompt-snapshot off`.

| Alias | Runs | What it does |
|---|---|---|
| `cl` | `claude` | Starts a fresh session. |
| `clc` | `claude -c` | Continues the most recent session in the current directory. |
| `clr` | `claude -r` | Resumes a session by id, or opens the picker. |
| `clp` | `claude --permission-mode plan` | Fresh session in plan mode. |
| `cle` | `claude --permission-mode acceptEdits` | Fresh session with file edits auto-accepted. |
| `cld` | `claude -d` | Fresh session with debug logging. |
| `cldy` | `claude --permission-mode bypassPermissions` | Fresh session with permission prompts bypassed. |
| `cldyc` | `claude --permission-mode bypassPermissions -c` | Continue, permissions bypassed. |
| `cldyr` | `claude --permission-mode bypassPermissions -r` | Resume, permissions bypassed. |
| `fable` | `claude <fable>` | Fresh Fable session. |
| `fablec` | `claude <fable> -c` | Continue with the Fable profile. |
| `fabler` | `claude <fable> -r` | Resume with the Fable profile. |
| `fablep` | `claude <fable> --permission-mode plan --effort xhigh` | Fable in plan mode at `xhigh` effort. |
| `fabley` | `claude <fable> --permission-mode bypassPermissions` | Fresh Fable session, permissions bypassed. |
| `fableyc` | `claude <fable> --permission-mode bypassPermissions -c` | Continue, Fable, permissions bypassed. |
| `fableyr` | `claude <fable> --permission-mode bypassPermissions -r` | Resume, Fable, permissions bypassed. |
| `clw` | `claude -w --tmux` | Fresh session in a git worktree and a tmux / iTerm2 pane. |
| `fableyw` | `claude <fable> --permission-mode bypassPermissions -w --tmux` | The same, with Fable and permissions bypassed. |
| `fablebg` | `claude <fable> --permission-mode bypassPermissions --bg` | Starts a detached background session and prints its id. |
| `clls` | `claude agents` | Lists background sessions. |
| `clat` | `claude attach` | Attaches to a background session by id or name. |
| `cllog` | `claude logs` | Prints a background session's recent output. |
| `clstop` | `claude stop` | Stops a background session. |
| `clsafe` | `claude --safe-mode` | Starts with all customizations disabled, for troubleshooting. |
| `clro` | `claude --restricted` | Starts without the command-running tools. |
| `clpr` | `claude --from-pr` | Resumes a session linked to a pull request. |
| `clrev` | `claude ultrareview` | Runs a cloud multi-agent code review. This is billed. |

## Functions

| Function | What it does |
|---|---|
| `clsc` | Continues the most recent session in the current directory, or starts fresh if that fails. |
| `fablesc` | The same, with Fable and permissions bypassed. |
| `clq "question"` | One-shot headless answer that saves no session. Adds `--bare` when `ANTHROPIC_API_KEY` is set, because bare mode cannot use a normal Claude login. |
| `clfork` | Forks the most recent session into a new one and leaves the original untouched. |

`clsc` and `fablesc` hide error output from the continue attempt, and they start a fresh session
whenever the continued one exits with an error, not only when there was nothing to continue.

## Configuration

Set either variable before the file is sourced to override it.

| Variable | Default | Purpose |
|---|---|---|
| `CLAUDE_BIN` | `$HOME/.local/bin/claude` if it exists, otherwise `claude` from `PATH` | The Claude Code executable. |
| `FABLE_PROMPT` | `$HOME/.agents/prompts/claude/fable-autonomous_execution_mode.md` | Prompt file appended to Claude Code's system prompt by every `fable*` shortcut. |

The `fable*` shortcuts fail until the `FABLE_PROMPT` file exists. The file is appended with
`--append-system-prompt-file`, so it layers on top of Claude Code's own system prompt instead of
replacing it, and `--system-prompt-snapshot off` makes edits to it apply on the next continue or
resume. Paths containing spaces are supported.

## Install

The aliases are sourced from `~/.zshrc`. The recommended location for the file is
`/Users/Shared/LDE/cli-aliases/claude.sh` so it is shared across users on the machine.
The loader below reads only that folder; to keep the file elsewhere, source it directly.

```sh
mkdir -p /Users/Shared/LDE/cli-aliases
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-claude/main/claude.sh \
  -o /Users/Shared/LDE/cli-aliases/claude.sh

# add the shared loader to ~/.zshrc, unless it is already there
grep -qF '>>> LDE cli-aliases loader >>>' ~/.zshrc || cat >> ~/.zshrc <<'ZSH'

# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
ZSH

source ~/.zshrc
```

Or, if you have this repo cloned, source it straight from the checkout:

```sh
echo 'source /path/to/LDE-cli-alias-claude/claude.sh' >> ~/.zshrc
```

### The `~/.zshrc` loader

One loader block in `~/.zshrc` serves every `LDE-cli-alias-*` repo. It sources each `*.sh` file in
`/Users/Shared/LDE/cli-aliases/`, so adding another alias file needs no further `~/.zshrc` edit:

```zsh
# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
```

> [!WARNING]
> - **Add it once.** The block is shared by all `LDE-cli-alias-*` repos. Do not add one per repo.
> - **Remove older single-file lines.** If `~/.zshrc` still has a line such as
>   `[ -f /Users/Shared/LDE/cli-aliases/claude.sh ] && source ...`, delete it, or the file loads twice.
> - **Every `*.sh` file in the folder runs in every new terminal.** Keep only files you trust there,
>   and do not make the folder writable by other users. Other file types are ignored.
> - **Name clashes: the last file wins.** Files load in alphabetical order, so if two define the
>   same name, the later filename takes effect.
> - **Keep the files fast.** A command that runs while a file loads, such as `$(brew --prefix)` or
>   `eval "$(tool init)"`, slows down every new terminal. Put it inside a function instead.
> - **zsh only.** `(N)` is a syntax error in bash. In `~/.bashrc`, use the version below.

```bash
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh; do
  if [ -f "$_lde_alias_file" ]; then source "$_lde_alias_file"; fi
done
unset _lde_alias_file
```

### Installing with an AI agent

[`AGENTS.md`](AGENTS.md) contains step-by-step instructions for a coding agent (Claude Code,
Codex, Cursor, etc.) to install `claude.sh` into your `~/.zshrc`. The agent defaults to the
shared path above and asks for confirmation before downloading or editing anything.

## Update

Re-run the `curl` command above to overwrite the file with the latest version, then
`source ~/.zshrc` or open a new shell.

## Uninstall

Delete the file. Leave the loader in `~/.zshrc`, because other `LDE-cli-alias-*` files use it:

```sh
rm /Users/Shared/LDE/cli-aliases/claude.sh
```

## Verify

```sh
alias | grep -E '^(cl|fable)'
cl --version
alias fable        # shows the Fable flags
clq "say ok"
```

## License

[MIT](LICENSE)
