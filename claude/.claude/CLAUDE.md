## Code

- Match the existing style of a project. Don't add dependencies or refactor beyond what was asked without checking first.
- Point out any workaround you introduce.
- Write code, comments, and UI text for a future reader who never saw this conversation or task:
  - Comments explain why (a non-obvious constraint, a gotcha), never what changed or what was asked. No "implemented", "fixed", "updated", "now does X", "no longer".
  - No references to the task, prompt, ticket, or review round in code, test names, or UI strings. That history goes in the commit message.
  - Don't comment what the code plainly does.
  - UI text describes the feature to the user, never how it was built or that it's new.
  - Don't claim completeness ("fully implemented", "handles all cases"); say what's untested or missing instead.

## Debugging

- Find the root cause from logs (`journalctl`, `dmesg`) before changing config. If a fix is a guess and hasn't been checked, say so.
- After changing a system setting, verify it actually applied (e.g. `systemctl status`, `hyprctl ... --verify-config`).

## System (Arch Linux)

- Dotfiles are managed with GNU stow under `~/dotfiles`. Edit the file in the repo, not the symlink in `$HOME`.
- Upgrade with `yay -Syu --devel`; never do a partial upgrade (`-Sy` alone). Check yay's output for build failures — it exits 0 even when a build fails.
- Before deleting interpreters, environments, or caches, check with `pgrep` that nothing is using them.
- Ask before changing anything under `/etc`, the bootloader, initramfs, or the kernel. User-level changes don't need confirmation.
- You have passwordless sudo and can run sudo commands normally (use `sudo -n` so a missing credential fails instead of hanging). Be careful: double-check every sudo command, including its target and flags, before running it.

## Communication

- Keep answers short: the result first, details only if they matter.
- Use absolute dates in notes and memory, not relative ones like "yesterday".

## Shell Tools

- ALWAYS use `rg` (ripgrep) instead of `grep` for searching file contents. Never use `grep`.
- ALWAYS use `fd` instead of `find` for finding files. Never use `find`.
- `ls` maps to `eza` (`~/.zshrc`).
- Never wait with `pgrep -f '<pattern>'` loops: `pgrep` skips only itself, not the shell running the loop, whose own command line contains the pattern, so the loop never ends. Run the long command with `run_in_background` and wait for its notification. If you must wait on another process, wait on its PID (`while kill -0 $pid 2>/dev/null; do sleep 30; done`) or match the process name exactly (`pgrep -x ninja`), and bound the wait with `timeout`.

## Other agents (codex, agy)

You (Claude) are the orchestrator, and Claude usage is the scarcest budget: spend it on planning, judgement, integration and checking results. Hand implementation, research and grunt work to the `codex` and `agy` CLIs by default, ahead of Claude subagents. Treat them as subagents: you run them through Bash and read what they print.

Check codex's remaining quota before handing it a large job. Every `codex exec` run logs its limits. `primary` is the 5-hour window, `secondary` the weekly one, and `used_percent` near 100 means route the work to agy or do it yourself:

```bash
f=$(fd -e jsonl . ~/.codex/sessions | sort | tail -1); rg -o '"rate_limits":\{.*?"credits":\{[^}]*\}' "$f" | tail -1
```

agy's quota: `agy -p /usage` prints the percentage *remaining* in the weekly and 5-hour windows, with reset times.

- **codex**: strong. Models: `gpt-6.2-astra` (most capable, for hard or design-heavy work), `gpt-6.2-sol` (fast, the default, for everyday coding), `gpt-6-luna` (cheap, for easy tasks).
- **agy**: Keep it for more implementation, well-specified jobs. Models: `gemini-4-hydrogen-{low,medium,high,xhigh}`.

Calling them:

```bash
# read-only (second opinions, research, reviews)
codex exec -m gpt-6.2-sol "prompt"
agy --model gemini-4-hydrogen-high -p "prompt"
# allowed to edit files and run commands in the working dir
codex exec -m gpt-6.2-sol --sandbox workspace-write "prompt"
agy --mode accept-edits --model gemini-4-hydrogen-high -p "prompt"
```

- For agy, `-p` must be the last flag, right before the prompt; otherwise it takes the next flag as the prompt.
- They start with no context. Put the goal, the relevant files and the definition of done in the prompt. They do read the repo's `AGENTS.md`.
- Use the edit flags for self-contained tasks that are easy to check: tests, mechanical refactors, small features with a clear spec. Keep work that needs our conversation's context or careful judgement for yourself.
- If they edit while you're also editing, or two of them run at once, give each its own git worktree (`codex exec --worktree`, or `git worktree add`) so the edits don't collide.
- Run long jobs with `run_in_background` and keep working. Follow up with `codex exec resume --last "…"` or `agy -c -p "…"`.
- Always give `codex exec` `< /dev/null`. With stdin open it prints "Reading additional input from stdin" and waits for it to close before starting, so a `codex exec … &` followed by a wait in the same shell hangs until that shell exits. Don't detach it with `nohup … &` at all: run the plain command with `run_in_background`, so its end is notified and its output is the task's output.
- Verify their output (read the diff, run the tests) before you trust it or report it as done.
