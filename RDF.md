# RDF: rfxn Development Framework

## Overview

Canonical-first convention governance with governance-driven universal agents,
unified CLI, GitHub-native project management (phase-level tracking with
initiative/release/phase hierarchy and two-horizon roadmap), and tool-specific
adapter generation. RDF is the single source of truth for all agent definitions,
commands, scripts, and governance deployed into Claude Code, Codex,
Antigravity CLI, or AGENTS.md environments (+ Gemini CLI legacy).

**Docs:** [rfxn.github.io/rdf](https://rfxn.github.io/rdf/)
**Version:** see [`VERSION`](VERSION) · [releases](https://github.com/rfxn/rdf/releases)
**License:** GNU GPL v2

---

## Architecture

### Core Principles

- **Canonical-first, adapter-delivered:** All convention content, agent prompts,
  and governance docs live as tool-agnostic markdown in `canonical/`. Tool-specific
  adapters generate deployment artifacts from canonical sources. Development happens
  in `canonical/`; deployed copies are generated output, not editable originals.
- **RDF is authoritative:** The repo is the source of truth. `~/.claude/`
  (`agents/`, `skills/<name>/SKILL.md` per command, `scripts/`, `reference/`)
  and other tool-specific directories are deployment targets populated by
  `rdf generate`. Emergency edits to deployed copies are pulled back via
  `rdf sync`.
- **Governance-driven agent behavior:** Seven universal agents (planner, dispatcher,
  engineer, qa, uat, reviewer, claims) replace the prior 12+ domain-specific agents. Agent
  behavior is shaped by governance files initialized per-project via `/r-init`, not
  by baking domain knowledge into agent prompts. Profiles provide governance seed
  templates, not agent/command bundles.
- **Unified CLI:** Single `rdf` dispatcher with lazy-sourced subcommand modules
  (`rdf generate`, `rdf deploy`, `rdf profile`, `rdf init`, `rdf doctor`,
  `rdf state`, `rdf tokens`, `rdf refresh`, `rdf sync`, `rdf github`,
  `rdf migrate`, `rdf run`, `rdf attach`, `rdf review`, `rdf account`, `rdf peers`,
  `rdf shell`).
- **Not a runtime:** Claude Code / Codex / Antigravity CLI IS the runtime
  (Gemini CLI legacy). RDF is the governance layer that tells the runtime how to behave.
- **Plugin is an adapter, not the architecture:** Claude Code plugin structure
  is one delivery mechanism. The canonical source works regardless of tool.
- **GitHub-native project management:** GitHub Issues + Projects v2 is the durable
  work tracking layer using phase-level tracking (v2 issue model). The issue
  hierarchy is: initiative (planning horizon) -> release (committed version) ->
  phase (execution unit) -> task comments (progress trail).
- **Concurrent-session safety (3.1.0+):** Multiple Claude Code sessions on the
  same repository do not corrupt each other. Every session has an
  `RDF_SESSION_ID` (the Claude Code session id, else a minted UUIDv7;
  inherited by all subagents; resume into a second concurrent terminal
  with `claude --resume --fork-session`); pipeline progress and phase handoff files
  (`phase-N-result`, `vpe-progress`, `build-progress`, `sentinel-N`, etc.) are
  suffixed with that ID. A pre-commit hook active on every `rdf/phase-*` branch
  (one `includeIf "onbranch:"` include; the project's own hooks still run)
  physically rejects out-of-scope commits; the dispatcher's post-merge
  `git diff-tree` is the defense-in-depth backstop. Plan authors may declare
  `**Tests-may-touch:**` glob lists (plan schema Rule 8) to pre-authorize
  trivial test-infra drift. Helpers live in `state/rdf-bus.sh`. Design:
  `docs/specs/2026-04-25-concurrent-sessions-design.md`.
- **Memory & context thrift (3.4+):** Zero-effort auto-learning and a measured
  per-session token budget. Claude-side hooks across three events carry it:
  PreCompact (a prompt hook + the `precompact-snapshot.sh` command),
  SessionStart (the `matcher:"compact"` context-restore entry plus a matcher-less
  read-only `session-start-inject.sh` lessons ID-index injection), and SessionEnd
  (`session-end-capture.sh`, an inline git snapshot appended to the session
  journal).
  `cc_generate_rules()` emits context-scoped governance into `output/rules/`
  (core unscoped so it survives compaction; language rules `paths:`-scoped and
  dormant until a matching file is read), deployed opt-in via
  `rdf deploy --rules claude-code` or the minimal `rdf generate --lite --deploy claude-code` (condensed governance,
  lifecycle commands only, hooks skipped). Deterministic state helpers
  `state/rdf-lessons.sh` (lessons index + consolidation scan) and
  `state/rdf-overhead.sh` (per-session token overhead) own the delta; native
  auto-memory owns conversational memory and MEMORY.md loading. Design:
  `docs/specs/2026-07-15-memory-context-design.md`.

### Naming Convention

**v3 convention:** Universal agents use role-only names with `rdf-` prefix.

| Agent | CC Name | Model | Role |
|-------|---------|-------|------|
| planner | rdf-planner | fable · high | Research, specs, implementation plans; runs inline in `/r-spec` and `/r-plan`; direct dispatch also available |
| dispatcher | rdf-dispatcher | opus · high | Plan execution orchestrator |
| engineer | rdf-engineer, rdf-engineer-focused | opus · xhigh / medium | Universal implementation (focused variant for docs/focused phases) |
| qa | rdf-qa | opus · medium | Verification gate |
| uat | rdf-uat | opus · medium | User acceptance testing |
| reviewer | rdf-reviewer, rdf-reviewer-challenge | opus · xhigh / high | Adversarial review (sentinel / challenge variant) |
| claims | rdf-claims | opus · high | Fresh-context claims check of text before it is posted (direct dispatch) |

**Slash commands:** `/r-{name}` (lifecycle) or `/r-util-{name}` (utility)

---

## Directory Structure

```
rdf/                                 # Repository root
|-- bin/
|   +-- rdf                          # Thin wrapper dispatcher
|
|-- lib/
|   |-- rdf_common.sh                # Shared init, version, config, cleanup
|   |-- adapter_common.sh            # Shared adapter helpers
|   |-- tmux.conf                    # tmux settings for rdf c -t sessions
|   +-- cmd/                         # Subcommand handlers (sourced, not executed)
|       |-- deploy.sh                # rdf deploy <claude-code|gemini-cli|codex|antigravity|agent-skills|agents-md>
|       |-- generate.sh              # rdf generate <claude-code|claude-plugin|codex|agent-skills|antigravity|agents-md|gemini-cli|all> [--rules|--lite]
|       |-- profile.sh               # rdf profile <list|install|remove|status>
|       |-- init.sh                  # rdf init <path> [--type] [--tools] [--batch] [--github]
|       |-- doctor.sh                # rdf doctor [path] [--all] [--scope]
|       |-- migrate.sh               # rdf migrate (version migration helpers)
|       |-- state.sh                 # rdf state [path] -> JSON to stdout
|       |-- tokens.sh                # rdf tokens -> local token usage report
|       |-- refresh.sh               # rdf refresh [path] [--scope memory|plan|github|all]
|       |-- sync.sh                  # rdf sync -> pull ~/.claude/ back to canonical
|       |-- run.sh                   # rdf run, rdf c, rdf x, rdf review -> launch a tool for an account
|       |-- tmux.sh                  # rdf run --tmux, rdf attach -> sessions that survive a dropped connection
|       |-- account.sh               # rdf account <add|list|link|remove|default|primary|dir>
|       |-- peers.sh                 # rdf peers [list|<name>] [--here] [--json] -> live sessions on every account
|       |-- shell.sh                 # rdf shell init -> rdf function (rdf use) and tab completion
|       +-- github.sh                # rdf github <setup|sync-labels|ecosystem-init|ecosystem-add|ecosystem-sync>
|
|-- canonical/                       # Tool-agnostic framework content
|   |-- agents/                      # 7 universal agents (pure markdown)
|   |   |-- planner.md               # Research, specs, plans
|   |   |-- dispatcher.md            # Plan execution orchestrator
|   |   |-- engineer.md              # Universal implementation
|   |   |-- qa.md                    # Verification gate
|   |   |-- uat.md                   # User acceptance testing
|   |   |-- reviewer.md              # Adversarial review (challenge + sentinel)
|   |   +-- claims.md                # Claims check of text before posting
|   |
|   |-- commands/                    # 38 commands under /r- namespace
|   |   |-- r-init.md                # Governance initialization
|   |   |-- r-start.md               # Session initialization
|   |   |-- r-plan.md                # Planning workflow
|   |   |-- r-mode.md                # Mode switching
|   |   |-- r-status.md              # Project health dashboard
|   |   |-- r-env.md                 # Environment assessment
|   |   |-- r-refresh.md             # Governance refresh
|   |   |-- r-sync.md                # Canonical source sync
|   |   |-- r-audit.md               # Full codebase audit
|   |   |-- r-ship.md                # Release workflow
|   |   |-- r-build.md               # Plan phase execution
|   |   |-- r-vpe.md                 # Optional pipeline orchestrator
|   |   |-- r-save.md                # Session state sync
|   |   |-- r-tasks.md               # Task list status
|   |   |-- r-spec.md                # Specification authoring
|   |   |-- r-verify.md              # QA verification
|   |   |-- r-test.md                # UAT acceptance
|   |   |-- r-review.md              # Adversarial review
|   |   |-- r-review-answer.md       # Route review findings: fix, rebut, defer
|   |   |-- r-verify-claim.md        # Check one falsifiable claim
|   |   |-- r-audit-slop.md          # Dead code and orphan helpers
|   |   |-- r-context-audit.md       # Context weight audit
|   |   |-- r-util-code-map.md       # 16 r-util-* utility commands
|   |   +-- templates/               # Governance template docs
|   |
|   |-- scripts/                     # Hook scripts (bash, tool-agnostic)
|   +-- reference/                   # Framework-level docs
|
|-- profiles/                        # 13 registered profiles (registry.json) + lite
|   |-- registry.json                # Machine-readable profile catalog
|   |-- registry.md                  # Human-readable profile catalog
|   |-- detection-rules.md           # Auto-detection signals per profile
|   |-- core/                        # Core profile
|   |   +-- governance-template.md   # Governance seed for /r-init
|   |-- shell/                       # Bash/shell projects
|   |-- python/                      # Python projects
|   |-- frontend/                    # Web/frontend
|   |-- database/                    # Database projects
|   |-- go/                          # Go projects
|   |-- rust/                        # Rust projects
|   |-- typescript/                  # TypeScript projects
|   |-- perl/                        # Perl projects
|   |-- php/                         # PHP projects
|   |-- infrastructure/              # Infrastructure
|   |-- node/                        # Node.js (plain JavaScript) projects
|   |-- rfxn-workspace/              # R-fx Networks org overlay (opt-in only)
|   +-- lite/                        # rdf-lite deploy source, NOT a registered profile
|
|-- modes/
|   |-- development/                 # Standard development (default)
|   |-- migration/                   # Cross-version migration
|   |-- refactoring/                 # Behavior preservation
|   |-- debugging/                   # Hypothesis-driven troubleshooting
|   |-- documentation/               # Read-then-write accuracy review
|   |-- performance-audit/           # Performance analysis
|   +-- security-assessment/         # Security review
|
|-- adapters/                        # 5 adapters (Codex/Antigravity = composite, no own directory)
|   |-- claude-code/
|   |   |-- adapter.sh               # CC-specific generation logic
|   |   |-- agent-meta.json          # YAML frontmatter values per agent
|   |   |-- hooks/
|   |   |   +-- hooks.json           # CC hook event mapping
|   |   +-- output/                  # GENERATED by 'rdf generate claude-code' -> skills/<n>/SKILL.md, agents/, scripts/, reference/
|   |-- claude-plugin/
|   |   |-- adapter.sh               # Plugin generation: /r-X -> /rdf:r-X rewrite, plugin-root hooks
|   |   +-- output/                  # GENERATED + COMMITTED (plugin installs clone the repo)
|   |-- gemini-cli/
|   |-- agent-skills/                # Shared .agents/skills/<n>/SKILL.md (Codex + Antigravity)
|   +-- agents-md/
|
|-- state/
|   |-- rdf-state.sh                 # Project state -> JSON (<1s, no LLM)
|   |-- rdf-tokens.sh                # Local token usage report from Claude Code transcripts and Codex rollouts
|   |-- rdf-env.sh                   # Environment assessment (/r-env, /r-start brief, doctor env)
|   |-- rdf-bus.sh                   # Session identity + scoped filename helpers (3.1.0)
|   |-- rdf-lessons.sh               # Lessons ID-index + consolidation scan (3.4)
|   |-- rdf-overhead.sh              # Per-session token overhead -> JSON (3.4)
|   |-- rdf-consistency.sh           # /r-build consistency gate
|   |-- context-audit.sh             # Context weight audit -> JSON
|   |-- rotate-work-output.sh        # Age/size-based work-output rotation
|   +-- git-hooks/
|       +-- pre-commit               # Worktree boundary enforcement (3.1.0)
|
|-- CLAUDE.md                        # RDF project's own instructions
|-- VERSION                          # framework version string
|-- CHANGELOG
|-- CHANGELOG.RELEASE
|-- RDF.md                           # Architecture doc (this file)
|-- WORKFORCE.md                     # Agent workforce + pipelines
+-- README.md                        # Public-facing docs
```

---

## Scope

**In scope:**

- Canonical agent/command/script storage with tool-agnostic content
- 7 universal agents with governance-driven behavior
- 38 commands under `/r-` namespace (22 lifecycle + 16 utility)
- Unified CLI (`rdf generate`, `rdf deploy`, `rdf profile`, `rdf init`, `rdf doctor`,
  `rdf state`, `rdf tokens`, `rdf refresh`, `rdf sync`, `rdf github`, `rdf migrate`,
  `rdf run`, `rdf attach`, `rdf review`, `rdf account`, `rdf peers`, `rdf shell`)
- Tool-specific adapters (Claude Code, Claude Plugin, Agent Skills, Gemini CLI, AGENTS.md; Codex and Antigravity CLI served by the Agent Skills + AGENTS.md composite)
- Governance initialization via `/r-init` with profile-based templates
- GitHub Issues + Projects v2 integration
- Health checking (`rdf doctor`) with drift detection
- Deterministic state helper (`rdf state`)
- Emergency reverse sync (`rdf sync`)

**Out of scope (deferred):**

- Additional discipline profiles beyond the current 13 (`profiles/registry.json`)
- SQLite state store (evaluate if flat files become unwieldy at 30+ projects)

---

## Risk Assessment

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| Governance template gap for new domain | Medium | Medium | Profile system seeds templates; engineer reads project CLAUDE.md |
| Adapter adds complexity without value | Low | Medium | Proven by the pre-RDF v2 pipeline (2025, ~6 months production use) |
| CLI scope creep delays delivery | Medium | Medium | Lazy-sourced modules; each subcommand is independent |
| GitHub integration couples to API changes | Low | Medium | All operations use `gh` CLI; adapter isolated from API versioning |
| Cross-reference breakage during rename | Low | High | Automated stale-name grep in rdf doctor |

---

## Success Metrics

- All active projects pass `rdf doctor --all` with OK status
- `rdf generate claude-code` produces 9 agents (7 canonical + 2 routing variants) + 38 skills
- `rdf state` returns accurate JSON for any project in <1 second
- Zero convention drift between canonical source and deployed copies
- Zero stale v2 references in active code
- Framework adds <5 minutes overhead per session
