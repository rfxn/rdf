# RDF Current-State Spec (living)

The maintained current-state view of RDF's architecture. Unlike the dated
`docs/specs/*.md` design records (each a point-in-time proposal that stays
frozen as a historical archive), this file tracks what RDF *is* right now.

## How this file works

`/r-ship` Stage 3e folds each shipped plan's outcome into this file as a dated
delta block (`## <version> (<date>)`) with ADDED / MODIFIED / REMOVED lines
derived from the plan File Map (New→ADDED, Modified→MODIFIED, Deleted→REMOVED)
and the changelog. The newest block is prepended at the top, so reading
top-to-bottom gives the reverse-chronological history of what changed. The fold
is user-approved and lightweight (a few bullets), and is skipped for
`bugfix`-tier releases, since a defect fix does not change the architecture. The
dated design specs remain the authoritative rationale for each change.

## 3.9.6 (2026-12-30)

ADDED: `rdf run --tmux[=NAME]` and `rdf attach` (`lib/cmd/tmux.sh`, `lib/tmux.conf`): Claude Code or Codex in
a named session on RDF's own tmux server (`tmux -L rdf`), with the launching shell's environment and account.
ADDED: Claude login expiry in `rdf account list`, `rdf attach list` and `rdf peers`, read from the stored date
and never the tokens; warnings in the last three days.
ADDED: `rdf mode [NAME | list] [PATH]` (`lib/cmd/mode.sh`): copies `modes/<dir>/context.md` to
`.rdf/governance/mode.md` and sets the index `Mode:` line; `development` removes the file.
ADDED: `rdf profile apply [PATH] [--type LIST]` (`lib/cmd/profile.sh`): writes matching profiles to
`.rdf/governance/reference/` only. `/r-init` runs it, so plugin installs get profiles.
MODIFIED: planner, dispatcher, engineer, QA, reviewer and UAT read `mode.md`. Gate selection is
`max(mode_floor, security_floor, min(scope_gate, tier_cap))`, and Gate 3 under a mode is sentinel-full.
MODIFIED: `rdf doctor` README checks WARN unless `.rdf/docs-level` is `level-2` or `level-3`.
MODIFIED: README and docs home are landing pages built from `assets/src`; docs use long command forms.

## 3.9.5 (2026-11-14)

ADDED: `rdf peers [<name>] [--here] [--json]` (`lib/cmd/peers.sh`): read-only view of live Claude Code
sessions on every registered account. Reads each account's `sessions/<pid>.json` registry (live by
`kill -0`, plus `/proc/<pid>/stat` start time against `procStart` on Linux), the transcript tail
(`ai-title`, `last-prompt`, `permissionMode`, `session-owner`, `gitBranch`; `permissionMode` falls back
to the last top-level value in the whole file, since Claude Code writes it on few records) and RDF
progress files;
attributes the account by the (accountUuid, organizationUuid) pair from `.claude.json`. Stderr hints
for unshared registries and for live sockets with no registry entry (the tripwire for a Claude Code
layout change).
MODIFIED: `rdf account` shares `sessions` (`_ACCOUNT_SHARED`), so the built-in `ListAgents` and
`SendMessage` reach sessions on other accounts; `link` merges an account's real `sessions/` into
`~/.claude/sessions` (any conflict leaves it untouched); `link` no longer creates Codex homes, only
`add` does; `primary` refuses while the target has its own `sessions/`.
MODIFIED: docs site restructured into guides, reference and project sections; README is a landing page.

## 3.9.4 (2026-10-25)

ADDED: `rdf-claims` agent (`canonical/agents/claims.md`; `agent-meta.json` `claims`: opus, high, Write
without Edit): fresh-context claims check of text before it is posted. Pins the state (a commit, a
working tree against a base, or a deploy or run) and hashes the text; compares the live PR head when
`gh` reads are allowed; probes a full clean checkout (`git archive` only for tarball claims, since it
drops export-ignore paths); per-claim verdicts CONFIRMED, WRONG, OVERSTATED, STALE, UNVERIFIABLE,
CONTROLLER-ONLY and PENDING with replacement text; report verdict decided in the order DO NOT POST,
INCOMPLETE, POST WITH REPLACEMENTS, POST AS IS; treats the checked text as data; its prompt limits
writes to the report, the evidence folder and a `mktemp -d` scratch checkout.
MODIFIED: agent roster from 6 to 7 canonical agents (9 generated with the two variants); the
`.claude-plugin/plugin.json` agent list and the AGENTS.md roster include claims.
MODIFIED: the `tests/adapter-common.bats` 3.6.5 emitter-fixture test compares frontmatter for every
agent in the frozen tar and pins the tar's agent list to the frozen 3.7.0 catalog, so adding an agent
no longer breaks it.

## 3.9.3 (2026-10-24)

ADDED: `rdf tokens --codex` (`state/rdf-tokens.sh`): Codex CLI rollouts under
`${CODEX_HOME:-~/.codex}/sessions` scoped by `session_meta.cwd` (path boundary) or `--session`
with spawned threads; per-response `token_usage_record` rows deduplicated by `response_id`
(cumulative `token_count` deltas as the fallback), Standard/Fast tier, the over-272K rate per
request only; `by_kind` (review = read-only sandbox, write), `by_effort`, and account-wide
`quota` (peak and latest `used_percent` per reset window and limit, from every rollout in the
window; null with `--session`).
ADDED: `rdf tokens --pricing [--json]`: the embedded `_tok_prices` table with `as_of`, age,
earliest promotional expiry and source pages; Anthropic rows carry 5m/1h cache-write, cache-read,
fast, long-prompt and US-residency rates; OpenAI rows Standard, Fast and long-context rates.
ADDED: `/r-env` (`canonical/commands/r-env.md`) over `state/rdf-env.sh`: read-only environment
assessment (code intelligence plugin and language server per primary language, tools, fd limit,
sandbox dependencies, Claude Code currency, settings, CLAUDE.md and memory sizes, price-table
age) with fixes for the host's package manager; brief mode embedded by
`rdf-state.sh --full --env` for `/r-start`; `rdf doctor` `env` scope (default set, WARN only).
MODIFIED: a model id matches a price key only as the exact id or the id plus a date, @version or
-vN suffix; unlisted models report unpriced.
MODIFIED: `rdf doctor --scope harness` Bash output row: `bashOutputMaxChars` above 30000 warns;
`BASH_MAX_OUTPUT_LENGTH` is OK (it sizes only the read-back window).

## 3.9.2 (2026-10-24)

ADDED: `canonical/reference/read-discipline.md`: the read ladder (locate first; read whole
under 400 lines; map or a 200-250 line window above; a whole large file only when editing or
reviewing across it) and LSP code intelligence use; planner, engineer, qa and reviewer carry
it as a constraint and list `LSP` in their tools (`adapters/claude-code/agent-meta.json`).
ADDED: `rdf tokens` cache rebuilds (`state/rdf-tokens.sh`): turns after an idle gap past the
cache TTL that rewrite at least half of a 50K+ token context, costed as the write price minus a
cache read; `--json` gains `rebuilds`, `--summary` `rebuild_events` and `rebuild_cost_usd`.
ADDED: `rdf doctor --scope harness` subagent prompt cache TTL row (`lib/cmd/doctor.sh`): the
effective TTL and its source in Claude Code's documented order (`FORCE_PROMPT_CACHING_5M`,
`CLAUDE_CODE_SUBAGENT_PROMPT_CACHE_TTL`, `subagentPromptCacheTtl`, `ENABLE_PROMPT_CACHING_1H`,
else the automatic 5m); always OK, never writes settings.
MODIFIED: read thresholds 500 -> 400 lines (`/r-util-code-map` default, `/r-audit`,
`/r-init`); `/r-audit` reviewers map large files inline instead of invoking a skill that
subagents cannot call.
MODIFIED: mutation checks run only the targeted tests per mutant, then the full suite once
(engineer red step, reviewer regression pass, core governance, language testing references).

## 3.9.1 (2026-10-23)

ADDED: `rdf account default <name>|-` (`lib/cmd/account.sh`): `~/.rdf/accounts.default`
names the account launchers use when neither `@name` nor `cuse` picks one; `rdf_launch`
reads the file directly (`RDF_CLAUDE_ACCOUNT` still wins); `list` shows it, `remove` clears it.
ADDED: `rdf account primary <name> [--dry-run]`: moves the target's per-account entries
(everything outside `_ACCOUNT_SHARED`, plus `.claude.json`) into `~/.claude` and the old
primary's into `~/.claude-<old>`, rewrites the registry, rewrites config-dir paths in
`plugins/*.json` in place, and re-links every account; preflight refuses on live sessions
(session pid files, `daemon/roster.json`, processes by comm/argv0/`/proc` exe), symlinked
entries, own copies of shared entries and macOS; renames before the registry write are
undone on failure, never onto a recreated path.
MODIFIED: bash 3.2 floor: `command` calls whose failure is handled run in a subshell
(`_account_try`, `context-audit.sh` find probe, `_rdf_atomic_write`, rdf-bus mkdirs,
migrate cp fallbacks); rule in CONTRIBUTING.md; macOS CI smokes context-audit.
MODIFIED: `/r-ship` 1d gate and Stage 3e fold, `docs/platform-triage.md` and this file
use `## X.Y (date)` headers.

## 3.9.0 (2026-10-22)

ADDED: `rdf account` (`lib/cmd/account.sh`): registry `~/.rdf/accounts` (`name<TAB>dir`,
primary as the `@primary` marker); extra accounts get `~/.claude-<name>` (mode 700) holding
their own login, `.claude.json`, plugins and org-managed settings, with an allowlist of
shared entries (projects, history, paste-cache, file-history, tasks, todos, plans,
CLAUDE.md, settings, skills, agents, commands, rules, output-styles, RDF deploy dirs)
symlinked to `~/.claude`; links never replace an existing path.
ADDED: `rdf shell init [--sandbox]` (`lib/cmd/shell.sh`): bash/zsh launchers `claude`,
`c`, `cs`, `ch`, `cuse` plus helpers `rdf_launch` / `rdf_cli`; `@name` or `cuse` selects an
account (primary launches with `CLAUDE_CONFIG_DIR` unset), drops credential/provider env
vars, and fails closed unless rdf reports unknown account (rc 2) for a same-named path.
MODIFIED: `bin/rdf` dispatches `account` and `shell`; `tests/Makefile` runs
`account.bats` and `shell.bats`.

## 3.8.1 (2026-09-24)

ADDED: `rdf_phase_hook_install` / `rdf_phase_hook_uninstall` (`state/rdf-bus.sh`):
per-repo activation of the phase scope guard: `includeIf "onbranch:rdf/phase-**"` →
`rdf-hooks.inc` → `core.hooksPath=<git-common-dir>/rdf-hooks`, with a static
passthrough that chains the project's own hooks (git ≥ 2.23).
MODIFIED: `state/git-hooks/pre-commit` runs in any project: session id from the
phase branch name, worktree and main-root plan pointers, NUL-safe path lists;
anti-pattern classes scan shell files only and are opt-in outside RDF via
`# anti-pattern-enable:` in `.rdf/governance/ignore.md`.
MODIFIED: `/r-build` parallel-worktree dispatch: dispatchers launch inside each phase
worktree (no harness `isolation`) and fail the phase anywhere else; setup records the
base branch in `.rdf/work-output/base-branch-<SID>` and refuses a detached HEAD, a
submodule, or an uncommitted plan; merge rebases inside the worktree and ff-merges by
`refs/heads/` name; cleanup copies result files out of the worktree first.
MODIFIED: CI lints `state/git-hooks/pre-commit`; `ignore-defaults.md` no longer
excludes `docs/specs/`.

## 3.8.0 (2026-09-24)

ADDED: role-based model + effort routing: `adapters/claude-code/agent-meta.json`
`model`/`effort`/`variants` (planner fable·high; dispatcher opus·high; engineer,
reviewer opus·xhigh; qa, uat opus·medium; variants `rdf-engineer-focused` medium,
`rdf-reviewer-challenge` high), validated by `rdf_agent_routing_errors`
(`lib/rdf_common.sh`) and emitted by `adp_agent_frontmatter`/`adp_emit_agents`.
ADDED: `rdf tokens` (`state/rdf-tokens.sh`, `lib/cmd/tokens.sh`): local token and
list-price cost report from Claude Code transcripts (message.id dedup, jq 1.5 floor);
`/r-save` records a per-session `tokens` summary and `/r-start` shows its cost.
ADDED: `rdf doctor --scope harness` (15th scope): Opus 5.5 effort pin,
`CLAUDE_CODE_EFFORT_LEVEL` flattening, Bash output limit; `catalogs` validates
routing, `sync` counts exclude variants, `--json` output is escaped.
MODIFIED: canonical text dispatches by agent name (no per-call `model:`);
`/r-spec` and `/r-plan` advise a Fable session; challenge reviews use
`rdf-reviewer-challenge`; the dispatcher escalates focused → base engineer.
MODIFIED: `state/rdf-bus.sh` `rdf_session_init` adopts `CLAUDE_CODE_SESSION_ID`
(session pointers persist across Bash calls); `state/rdf-state.sh`
`_session_pick` walks back over same-state hook lines; `lib/cmd/sync.sh` never
creates a canonical agent; precompact follows the resolver order; `/r-build`
worktree setup guards the id and clears a retried phase's leftovers.
MODIFIED: README, RDF.md, WORKFORCE.md, demo walkthrough, multi-tool-parity §4b,
privacy, framework and session-safety references; `docs/platform-triage.md`
3.8 block.
REMOVED: per-call `model: "sonnet"` dispatch directives from canonical agents and
commands.

## 3.7.0 (2026-09-02)

ADDED: `lib/adapter_common.sh`: shared `adp_*` emitters (agents, skills,
scripts, reference, hash sidecars, atomic staging) used by the claude-code,
claude-plugin, and agent-skills adapters; byte-identity fixture-tested.
ADDED: skills-native Claude Code output: `adapters/claude-code/output/skills/
<name>/SKILL.md` (+ `SKILL.md.rdf-hash`) and the plugin `skills/` tree; plugin.json
declares `skills` (no `commands`); `rdf deploy claude-code` owns per-skill
`~/.claude/skills/<name>` symlinks plus `skills/reference`, prunes stale
RDF-owned links, and removes the legacy `~/.claude/commands` symlink it created.
ADDED: AGENTS.md composer (`adapters/agents-md/adapter.sh` `amd_compose`):
project-scoped AGENTS.md from the target repo's CLAUDE.md; `rdf generate|deploy
codex|antigravity` = agent-skills + agents-md composite; `--project-root`
accepted in any position.
ADDED: `rdf init --tools claude-code|agent-skills|agents-md|codex|antigravity`.
ADDED: `rdf doctor --scope doc-truth` (14th scope): counts, test wiring,
WORKFORCE dispatch claims, CONTRIBUTING CI claims, README/RDF.md tree paths.
ADDED: `docs/platform-triage.md` ledger + `/r-ship` Setup target version
(`--version`) and preflight 1d (minor-only platform-triage gate); governance
contracts gain negation guards and structural assertions; `tests/adapter-common.bats`,
`tests/doc-truth.bats`; CI lints `tests/*.bats` and smokes `rdf init` on
macOS bash 3.2; `RDF_WORKSPACE` override for `doctor --all`.
MODIFIED: `lib/cmd/{deploy,doctor,sync,init,generate}.sh`, `state/{rdf-overhead,
context-audit}.sh`: skills layout, fail-closed consumers, bash-3.2 floor
restored (empty-array expansions), pipefail-safe detection, untracked-source
profile detection, `.agents/` in the managed exclude list.
MODIFIED: docs describe the skills layout; `CLAUDE.md` inheritance line generic;
`context-bar.md` → `docs/context-bar.md`; WORKFORCE/RDF.md/README counts and
trees corrected and now doctor-checked.
REMOVED: `adapters/codex/` (bespoke adapter; empty governance section since
2026-03), `adapters/agents-md/sections.json`, `adapters/claude-code/
command-meta-v3.json`, `command-map-v3.md`; flat `commands/` output.

## 3.6.5 (2026-08-18)

ADDED: `profiles/rfxn-workspace/`: opt-in org overlay (`detect: []`, never
auto-detected) housing `reference/cross-project.md` and
`scripts/comment-snapshot.sh` (both moved out of the generic core); overlay
pattern per ESLint shareable-configs / Renovate presets / Spec Kit precedent.
ADDED: `profiles/node/`: plain-JS governance; `_detect_profiles` gains a
node branch (package.json sole gate, suppressed when typescript matches;
counts as a language, so Dockerfile now co-activates infrastructure).
ADDED: `canonical/reference/` ships as a first-class adapter artifact:
`cc_generate_reference` (hash sidecars) / `cpl_generate_reference` /
agent-skills reference dir; `rdf deploy claude-code` symlinks
`~/.claude/reference`; doctor content-drift + sync loops cover it (sync also
gained the pre-existing missing `governance` target).
ADDED: `tests/derfxn.bats`: 13-test de-rfxn regression suite including a
canonical org-identifier allowlist guard; suite 246 → 262.
MODIFIED: `canonical/scripts/subagent-stop.sh`: hardcoded workspace fallback
replaced by `./.rdf` → `~/.rdf/agent-feed.log` (HOME-guarded, 100 KB
size-capped, mktemp-staged rotation).
MODIFIED: `lib/cmd/deploy.sh`: exits 1 when any item is skipped; usage
carries the real hooks.json jq-merge how-to (mktemp-staged) and the exit
contract; hooks.json notice is exit-neutral.
MODIFIED: `lib/cmd/init.sh`: companion files de-rfxn'd (contact via
repo-local git identity with private-vulnerability-reporting fallback,
license detected from LICENSE head, org/repo-URL from the actual remote).
MODIFIED: docs made truthful: README (`--tools`, `/r-init` fences, scripts
table), quickstart (bash 3.2+ floor, absolute Pages links), CLAUDE.md floor
wording, doc-stats counts (16 scripts / 13 profiles).
REMOVED: `profiles/core/reference/cross-project.md`,
`canonical/scripts/comment-snapshot.sh` (both relocated into the org
overlay; no rfxn content remains in what `rdf init`/adapters deliver).

## 3.6.4 (2026-08-18)

ADDED: `canonical/scripts/state-bootstrap.sh`: SessionStart hook delivering
`~/.rdf/state` helpers on plugin installs (version-stamped, no-op on checkout
installs); the full pipeline now runs on the plugin tier.
ADDED: `rdf_strip_frontmatter` + `rdf_require_agent_meta` in `lib/rdf_common.sh`:
a single frontmatter-strip implementation (sync + doctor) and a generate
preflight that fails when an agent is missing from `agent-meta.json`.
ADDED: doctor scopes `catalogs` and `state-helpers` (11 → 13 checks).
ADDED: `tests/strip.bats`, `tests/sync.bats`, `tests/bootstrap.bats` (BATS
222 → 246).
MODIFIED: state-helper delivery inverted: `rdf deploy claude-code` owns
`~/.rdf/state` as glob-driven per-file symlinks (auto-migrating byte-identical
legacy copies; stamps retired on ownership); `rdf generate` no longer writes
under `$HOME`; `rdf-overhead.sh` resolves checkout-shaped plugin roots via the
`.rdf-source` stamp.
MODIFIED: `rdf sync` agents path guarded (head-1 + empty-body); the
frontmatter-less truncation data-loss path is closed.
MODIFIED: plugin-tier wording in 9 lifecycle commands and
README/quickstart/index: hooks auto-register via `plugin.json`; degraded mode
applies only before the first post-install session restart.
REMOVED: `_generate_deploy_state_helpers` (generate-side copy delivery) and
sync's count-based `_strip_frontmatter`.

## 3.6.0 (2026-07-15)

ADDED: `agent-skills` adapter: emits the shared `.agents/skills/<cmd>/SKILL.md`
surface (Codex + Antigravity) from `adapters/agent-skills/skill-meta.json`, one
SKILL.md per lifecycle command; `rdf generate agent-skills`.
ADDED: `antigravity` composite generate target (skills + `AGENTS.md`) and an
`agent-skills` deploy target (`--project-root`, default CWD).
ADDED: Claude Code intent-trigger `description:` frontmatter on every generated
command (shared skill-meta trigger, first-sentence fallback); `rdf sync` and
`rdf doctor` strip the leading frontmatter block on the reverse flow so canonical
stays frontmatter-free.
ADDED: `docs/multi-tool-parity.md`: first-class trio (Claude Code, Codex,
Antigravity CLI) plus frozen legacy Gemini CLI feature matrix; deploy/sync
install-surface BATS coverage (`tests/deploy.bats`).
MODIFIED: `gemini-cli` recast as a frozen legacy tier: command TOML now emits
`'''`-literal prompt bodies (strict-parse escaping fix), otherwise unchanged.
MODIFIED: `README.md`, `RDF.md`, `docs/_config.yml`: trio framing.

## 3.5.0 (2026-07-15)

ADDED: task-class tiers (`full`/`quick-plan`/`bugfix`): `reference/tiers.md`,
rdf-bus tier pointer helpers, plan-schema Rule 10 `**Tier:**` marker; the
dispatcher applies `max(security_floor, min(scope_gate, tier_cap))` so tiers
only remove ceremony, never the security pass.
ADDED: `/r-spec` Phase 1.5 Clarify de-ambiguation micro-gate (skipped for
bugfix); `/r-plan` quick-plan and bugfix condensed paths.
ADDED: `state/rdf-consistency.sh`: spec↔plan↔tasks structural check wired
into `/r-build` Section 1 (`--warn-only` escape hatch; legacy plans without a
`**Tier:**` marker are downgraded to warnings).
ADDED: this file: `/r-ship` Stage 3e living-spec fold.
MODIFIED: `r-spec.md`, `r-plan.md`, `r-build.md`, `r-ship.md`,
`agents/dispatcher.md`, `state/rdf-bus.sh`, `reference/plan-schema.md`.

## 3.4.0 (baseline)

**Lifecycle verbs (4):** `/r-spec` (design), `/r-plan` (decompose), `/r-build`
(dispatch + gates), `/r-ship` (release).

**Agents (6):** `dispatcher`, `planner`, `engineer`, `qa`, `reviewer`, `uat`.

**Adapters (6):** `claude-code`, `claude-plugin`, `codex`, `gemini-cli`,
`agents-md`, `agent-skills`, each generated from tool-agnostic `canonical/`
content.

**State:** `state/rdf-bus.sh` is the session bus (active-plan pointer + tier
pointer); governance is loaded from `.rdf/governance/`.
