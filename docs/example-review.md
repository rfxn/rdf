---
title: A Full Review
parent: Guides
nav_order: 8
description: "A real RDF code review, start to finish: one must-fix and four should-fix findings on RDF's own tmux feature, each with steps, evidence and a suggested fix."
---

# A full review, as written
{: .no_toc }

Before its commit on December 30, 2026, `rdf-reviewer` checked `rdf run claude --tmux` (short form `rdf c -t`), the feature that
keeps a session alive when SSH drops. This is what it wrote. Local paths and its closing note are trimmed,
and marked where that leaves a gap.

| What it found | Severity | How it showed it |
|---------------|----------|------------------|
| Two launches could mix up accounts | Must-fix | Wrong in 11 of 25 pairs |
| Attach lost the exit status after a split | Should-fix | Returned 0 when the tool had exited 3 |
| An extra Ctrl+C while quitting lost the result | Should-fix | Sent one more key 4 to 32 ms after quitting |
| Ctrl+B then Ctrl+Z froze the terminal | Should-fix | No prompt and no tmux; typing just echoed |
| A test that could not fail | Should-fix | Removed the code it covers; it still passed |

All five were fixed before the feature was committed, in
[`efbc20a`](https://github.com/rfxn/rdf/commit/efbc20a). In our rerun after the fix, 0 of 25
pairs went wrong, and [a test](https://github.com/rfxn/rdf/blob/main/tests/tmux.bats) now
starts sessions at the same moment to keep it that way.

{: .note }
To run one on your own branch, use `/rdf:r-review --sentinel`. See
[Pipeline and quality gates](pipeline.md#review-without-the-pipeline).

1. TOC
{:toc}

## The review

**Target:** [local path trimmed] (full depth, code class)
**Verdict:** MUST-FIX

There is one must-fix, three should-fix, one test that cannot fail, and some nits. I reproduced everything below on tmux 3.5a with a stub `claude`, unless marked otherwise. I could not run `/r-verify-claim` here, so the reproductions are the evidence.

[paragraph about the reviewer's working copy trimmed]

#### Pass 1: Anti-Slop
CLEAN.

#### Pass 3: Security

**1. MUST-FIX: two launches that start the server together can run one under the other's account, with IS_SANDBOX=1**
- **Where:** `lib/cmd/tmux.sh:152-154`
- **Steps:** with no rdf server running, start `rdf c @work --tmux=w` and `rdf c @personal --root --tmux=p` at the same moment in two terminals, as after a reboot or a terminal restoring its tabs.
- **Observed:** wrong in 11 of 25 pairs, with no artificial delay. The `@work` session showed `ACCT=work CFG=.../.claude-personal SB=1`.
- **Expected:** `@work` has no `CLAUDE_CONFIG_DIR` and no `IS_SANDBOX`.
- **Why:** `show-environment -g` finds no server, so this launch does not know which names to clear. The other launch then starts the server, and its environment becomes the global one.
- **Fix:** always add the names rdf manages to `vars`, whatever the server reports:
  - `CLAUDE_CONFIG_DIR`, `CODEX_HOME`, `IS_SANDBOX`, `RDF_ACCOUNT`, `RDF_CLAUDE_ACCOUNT`
  - the credential and provider names in `_run_env`
- **Tested:** adding `IS_SANDBOX` plus the `-u` names from `_RUN_ENV` gave 0 of 25. That variant does not cover a launch with no account picked, so use the fixed list. I did not test the fixed list itself.
- CH_RESULT: REPORTED
- CH_REASON: the accepted "same instant" collision covers duplicate names only; this one is silent.

#### Pass 2: Regression

**2. SHOULD-FIX: `rdf attach` loses the exit status and last screen if a split was the active pane**
- **Where:** `lib/cmd/tmux.sh:166-168, 177`
- **Steps:**
  1. Run `rdf c --tmux=s`, split the pane, and detach with the split active.
  2. Run `rdf attach s`, close the split, and quit the tool (exit 3).
- **Observed:** returns 0 and prints no last screen. The session stays in the list as `exited`.
- **Expected:** last screen, status 3, session removed.
- **Why:** `_tmux_find` returns the active pane, so `_tmux_finish` later looks for a pane that no longer exists.
- **Fix (tested):** key on the tool's token instead, and fall back to the pane id when there is none: `_tmux list-panes -s -t "=$1" -F '#{@rdf_run}' | grep -m1 .`
- CH_RESULT: REPORTED
- CH_REASON: no guard in the callers; `@rdf_run` already exists for this purpose.

**3. SHOULD-FIX: one extra Ctrl+C or Ctrl+D while quitting loses the result or leaves the terminal stuck**
- **Where:** `lib/cmd/tmux.sh:27-33` (pane) and `155-161, 176-177` (launcher)
- **Steps:** send one more key 4 to 32 ms after the tool's quit key. Holding Ctrl+C or Ctrl+D can do this.
- **Observed in the pane script:**
  - Ctrl+D gave status 0 and no last screen at most delays from 4 to 16 ms.
  - Ctrl+C at 12 to 14 ms often left the client attached to a dead screen.
- **Observed in the launcher:** Ctrl+C at about 16 to 24 ms kills `rdf` before `_tmux_finish` runs. There is no output, and the session is left behind as `exited`.
- **Status:** the newer copy fixes the pane half. The launcher half still fails there at 18 to 24 ms.
- **Fix (tested):** put `trap '' INT QUIT TSTP` before both client calls (lines 155 and 176). With it, all 30 runs from 14 to 24 ms were correct. Panes still receive Ctrl+C, because tmux resets signals for them (`spawn.c:432` in 3.5a, `:410` in 3.2a).
- CH_RESULT: REPORTED
- CH_REASON: the existing `trap :` protects the shell, but not `read` or the `tmux` child commands.

**4. SHOULD-FIX: prefix then Ctrl+Z freezes the terminal**
- **Where:** `lib/tmux.conf` (missing unbind)
- **Steps:** run `rdf c --tmux=s`, press Ctrl+B then Ctrl+Z, and type a command.
- **Observed:** no prompt and no tmux; typed text just echoes. Plain tmux returns to the shell with `[1]+ Stopped`.
- **Why:** the tmux client stops only itself (`client.c:799`), while the `rdf` shell keeps waiting in the foreground. A second Ctrl+Z followed by `fg` recovers it, but nothing tells the user that.
- **Fix (tested):** add `unbind -T prefix C-z` after the user configs are sourced.
- CH_RESULT: REPORTED
- CH_REASON: this is a default tmux key, and nothing in the config or docs handles it.

**5. SHOULD-FIX: a test assertion that cannot fail**
- **Where:** `tests/tmux.bats:213-214`
- **Steps:** replace the `rdf_die "already inside another tmux..."` line (`tmux.sh:173`) with `:`. The test still passes.
- **Why:** `run` has no terminal, so `_tmux_require_tty` exits 2 first and the refusal is never reached.
- **Fix:** type the command in a `_term` with `TMUX` set, and check for "already inside another tmux".
- CH_RESULT: REPORTED
- CH_REASON: confirmed by the mutant.

#### Nits
- **Exit status claim, `docs/cli.md`:** it says `rdf c` returns the tool's own status. If a split outlives the tool, `rdf c` returns 0 (tool exited 3). Add that exception.
- **XDG config, `lib/tmux.conf:12`:** `$XDG_CONFIG_HOME/tmux/tmux.conf` is not read, though plain tmux reads it. A `prefix C-a` set there was ignored.
- **Length check, `tmux.sh:142-146`:** it counts characters, not bytes, and leaves out the variable names. 6,000 Chinese characters, or 11,900 ASCII characters plus 200 extra variables, fail with tmux's bare "command too long".
- **Environment claim, `docs/accounts.md`:** "Each launch keeps its own environment" has two gaps:
  - A function exported by the first launch's shell was callable in a later session.
  - A 17,000-byte variable was dropped.
- **Session named `help`:** a directory called `help` creates this session, and `rdf attach help` then prints usage. Reserve the name in `_tmux_check_name` and `_tmux_auto_name`.

#### Verified sound
- `remain-on-exit on`, a `new-session` line and an invalid option in the user's config did not break a launch or its exit.
- Ctrl+Z typed at a running stub tool is harmless.
- The attach test catches removal of `-d`, and the environment test catches removal of the server-variable clearing.

#### Not verified
- Real Claude Code or Codex, including Claude Code's own Ctrl+Z suspend; I found no answer in its bundle.
- Running on tmux 3.2a, bash 3.2 or 4.1, or macOS. For 3.2a I read only selected source.
- The rest of `docs/accounts.md`. `docs/` is excluded from the review tree, so I saw only the diff.

#### Summary
MUST-FIX: 1 | SHOULD-FIX: 4 | INFORMATIONAL: 5

#### Suppression Log
DISCARDED_FINDINGS: 1
- D-001: `tmux.sh:27` | Ctrl+Z at exit hangs the session | the stub was still waiting for input, so this came from my stub, not the wrapper
