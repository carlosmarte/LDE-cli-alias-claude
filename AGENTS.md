# AGENTS.md

Instructions for AI coding agents working in or with this repository.

## What this repo is

A single shell file, `claude.sh`, that defines `cl*` and `fable*` aliases and four small
functions around the Claude Code CLI. There is no build, no tests, and no dependencies. See
`README.md` for what each shortcut does.

## Task: install `claude.sh` into the user's `~/.zshrc`

When a user asks you to install, set up, or enable the Claude Code aliases, follow this
procedure. **Do not download, write, or edit anything until the user has confirmed the plan in
step 2.**

### 1. Decide the install path

- **Default:** `/Users/Shared/LDE/cli-aliases/claude.sh`
- Use the default unless the user names a different location.
- The default directory may not exist yet. Plan to create it with `mkdir -p`.

### 2. Ask and confirm before doing anything

Present the plan to the user in one short message and wait for an explicit yes. The plan must
state:

1. The source: `https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-claude/main/claude.sh`
   (or the local checkout path if the repo is already cloned on this machine).
2. The destination file (the default path above, or the user's override).
3. That `~/.zshrc` will be appended with a `source` line guarded by a file-exists check, unless
   it already loads the destination (see step 4).
4. Whether the destination file already exists and will be overwritten.
5. Whether `~/.zshrc` already contains a `claude.sh` source line or a loop that sources every
   file in the destination directory (if so, you will not add a duplicate).
6. Whether any other sourced file defines the same names. Check with
   `grep -nE 'alias (cl|fable)[a-z]*=' ~/.zshrc "$(dirname "$DEST")"/*.sh`. Whichever file is
   sourced last wins, so name each overlap and say which definition will take effect. In
   particular, `fable` and `fablec` in this file keep permission prompts; an older definition
   may have bypassed them.
7. Whether the Fable prompt file exists (see step 5). The `fable*` shortcuts fail without it.

Offer the user the chance to change the destination path. If the user declines or does not
answer, stop. Do not proceed on an assumed yes.

### 3. Pull the file

Only after confirmation:

```sh
mkdir -p "$(dirname "$DEST")"
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-claude/main/claude.sh -o "$DEST"
```

If the repo is already cloned locally, copying `claude.sh` from the checkout is acceptable
instead of `curl`. If `curl` fails, report the error and stop. Do not fall back to writing the
aliases from memory.

Sanity-check the download before installing it: the file should be plain text containing only
comments, the `CLAUDE_BIN` / `FABLE_PROMPT` / `_FABLE_FLAGS` assignments, `alias cl...` and
`alias fable...` lines, one `unalias` line, and the functions `clsc`, `fablesc`, `clq` and
`clfork`. If it contains anything else, stop and show it to the user.

### 4. Wire it into `~/.zshrc`

First check for an existing line:

```sh
grep -nE 'claude\.sh|cli-aliases' ~/.zshrc
```

If a line already sources the chosen destination, or a loop sources every `*.sh` file in its
directory, skip this step. If a line sources `claude.sh` from a different path, tell the user
and ask whether to replace it. Otherwise append:

```sh
cat >> ~/.zshrc <<'ZSH'

# LDE-cli-alias-claude aliases
[ -f /Users/Shared/LDE/cli-aliases/claude.sh ] && source /Users/Shared/LDE/cli-aliases/claude.sh
ZSH
```

Substitute the real destination if the user chose a different path. Append only. Do not rewrite
or reorder other content in `~/.zshrc`, and do not touch `~/.zprofile`, `~/.bashrc`, or any other
shell file unless the user asks.

### 5. Check the prerequisites

```sh
command -v claude || ls -l "$HOME/.local/bin/claude"
ls -l "${FABLE_PROMPT:-$HOME/.agents/prompts/claude/fable-autonomous_execution_mode.md}"
```

- If Claude Code is not installed, say so. The aliases are harmless but will not run.
- If the prompt file is missing, tell the user that every `fable*` shortcut will fail until it
  exists, or until `FABLE_PROMPT` is exported with another path before `claude.sh` is sourced.
  Do not create or write the prompt file yourself; its contents are the user's to decide.

### 6. Verify

Load the file in a clean zsh so the user's current shell and other alias files are not involved:

```sh
zsh -fc 'source "$1" && alias | grep -cE "^(cl|fable)" && whence -w clsc fablesc clq clfork' _ "$DEST"
```

Expect `27`, followed by four lines ending in `function`. Then tell the user to run
`source ~/.zshrc` or open a new terminal, and show them `clc` and `fable` as the two shortcuts
to try first.

Do not launch an interactive Claude Code session, a background session (`fablebg`), or
`clrev` to verify the install. `clrev` is billed, and the others start real sessions.

### Summary of guard rails

- Default destination: `/Users/Shared/LDE/cli-aliases/claude.sh`.
- Always ask and confirm before pulling the file and before editing `~/.zshrc`.
- Never overwrite an existing destination file or `~/.zshrc` line without saying so first.
- Append to `~/.zshrc`; never rewrite it.
- Never create or edit the Fable prompt file as part of an install.
- Never delete or edit another alias file to resolve a name overlap without the user's say-so.

## Task: update an existing install

Re-run step 3 to the same destination (confirm first, since it overwrites), then step 6.
`~/.zshrc` does not need to change.

## Task: uninstall

Confirm first, then remove the `source` block from `~/.zshrc` (if step 4 added one) and delete
the destination file.

## Using the shortcuts as an agent

Shell aliases are not loaded in the non-interactive shells agents run commands in. If a user
asks you to run one, run the underlying `claude` command from the README table instead. Do not
add `--permission-mode bypassPermissions` to a command unless the user asked for the shortcut
that includes it.

## Editing `claude.sh`

- Keep the naming matrix: `cl` or `fable` prefix, then `c`, `r`, `p`, `d`, `y`, `w` suffixes.
- Keep each alias on one line, single-quoted, with a trailing `#` comment. Single quotes make
  `$CLAUDE_BIN` and `${_FABLE_FLAGS[@]}` expand when the alias runs; a double-quoted alias
  truncates at the first array element.
- Use a function only when an alias cannot do the job, and add its name to the `unalias` line.
- The file must keep working in both zsh and bash.
- Check every flag against `claude --help` before adding it.
- Keep the README tables and the expected alias count in step 6 in sync with the file.
