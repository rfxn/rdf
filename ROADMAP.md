# RDF Roadmap

Where RDF is headed. Horizons are ordered by dependency, not by date:
each one has to hold before the next matters. Suggestions and PRs
against any of this are welcome (see [CONTRIBUTING.md](CONTRIBUTING.md)).

## Next: platform alignment follow-ons

From the platform-alignment spike's Go/No-Go summary
([design](docs/specs/2026-09-02-platform-alignment-spike-design.md) §8), not
carried in this release:

- [ ] **D1: Workflow-backed `/r-build` behind a flag.** Gated spike: fix the
      `tiers.md` bugfix/`min()` contradiction, define a plan `Status:` form,
      add a `deploy.sh` workflows dir, a `/r-build --workflow` arg (BATS
      covered), an A/B run on one real plan, and an indicator-list contract.
      The prototype (`docs/specs/support/rdf-build-workflow.prototype.js`)
      stays unwired until this lands.
- [ ] **D2: trigger-eval suite on `claude plugin eval`.** GA since
      v2.1.269 (3.8 re-triage), so no local harness: an `evals/*/case.yaml`
      suite (37 positive + ~10 negative cases), a `/r-ship` 1e line, and an
      optional CI job (see `docs/platform-triage.md`).
- [ ] **Context economy spec B.** Subagent onboarding diet (`omitClaudeMd`
      where the dispatch payload carries everything, measured with
      `rdf tokens`) and stage-bounded sessions, from the
      [research brief](docs/specs/2026-09-23-context-economy-model-routing-research.md).

## Later: ecosystem

- [ ] Deep-dive writeups from the spec archive (`docs/specs/`, design
      documents from real releases)
- [ ] Community profile packs (language/domain governance beyond the
      built-in profiles; see `profiles/registry.json`)
- [ ] Additional adapter targets as new AI runtimes stabilize

## Shipped in 3.9.6: sessions that outlive the connection, profiles and modes in the plugin

- [x] `rdf c -t`, `rdf x -t` and `--tmux=NAME`: Claude Code or Codex in a named tmux session that
      survives a dropped connection; `rdf attach` returns to it
- [x] Claude login expiry in every account list, with warnings in the last three days
- [x] Profiles in the plugin: `/rdf:r-init` applies them through `rdf profile apply`
- [x] Modes reach the agents: `rdf mode` writes the rules to `.rdf/governance/mode.md`, and a mode's
      minimum checks hold at any scope or tier
- [x] README, docs home and figures rebuilt, in light and dark, with long command forms on every page

## Shipped in 3.9.5: sessions on every account see each other, docs site

Claude Code sessions already message each other with `ListAgents` and `SendMessage`, but each one
finds peers only in its own account's registry. A live probe showed delivery and replies work across
accounts once the registry is visible, so RDF shares it instead of building a message bus.

- [x] `rdf account` shares `sessions/` across accounts; `link` merges an account's own registry and
      leaves it untouched on any conflict; `link` no longer creates logged-out Codex homes
- [x] `rdf peers`: read-only view of every live session on the machine (account, permission mode,
      branch, title, last prompt and reply, recent files, RDF progress), with `--here` and `--json`
- [x] Docs site restructure: guides, reference and project sections, SEO, quickstart `/r-init` step,
      README as a landing page

## Shipped in 3.9.4: claims-check agent, combined token report, launchers

Promotes claims checking from the `/r-verify-claim` skill (one falsifiable claim) to a first-class
agent that checks whole texts before they are posted; a full test run, a sentinel review and Codex
reviews of the agent and of the sentinel fix diff before tagging.

- [x] `rdf-claims` agent (opus · high): pins the state and hashes the text, derives each answer from
      the primary record before comparing, closed-set verdicts with replacement text and an ordered
      report verdict; treats the checked text as data; Edit is disallowed and its prompt limits writes to
      its report, evidence and scratch
- [x] Seven governance contracts for the claims checker; the frozen-fixture emitter test no longer
      breaks when an agent is added
- [x] `rdf tokens` combined Claude Code and Codex report, row cache, parallel extraction and
      `--all` / `--by` views
- [x] `rdf run`, `rdf c`, `rdf x`, `rdf review` and `rdf use`, with `--yolo`, `--root` and
      `--sandbox` launch modes and per-account Codex homes

## Shipped in 3.9.3: sourced pricing, Codex usage and environment assessment

Joint release from two concurrent sessions; spec → build → QA + sentinel, then a Codex
(gpt-6-astra) review of the fix diff before tagging.

- [x] `rdf tokens` price table copied from the Anthropic and OpenAI pricing pages, dated and
      sourced; `--pricing` prints it with its age and links
- [x] `rdf tokens --codex`: Codex CLI spend per model and tier, review vs write, effort, and the
      account's plan quota peak per reset window
- [x] `/r-env` environment assessment with exact fixes; `/r-start` brief; `rdf doctor` env scope
- [x] BATS 507 → 541

## Shipped in 3.9.2: read discipline and cache rebuilds

Transcript-driven token-spend review → build → QA + sentinel release gates.

- [x] Read discipline: locate first, read whole under 400 lines, map or a 200-250 line window
      above, in `reference/read-discipline.md` and the planner, engineer, qa and reviewer
      agents, which now list `LSP` so code intelligence plugins reach them
- [x] `rdf tokens` reports cache rebuilds: idle gaps past the cache TTL that rewrite a large
      context, with their cost
- [x] `rdf doctor` reports the effective subagent prompt cache TTL and where it comes from
- [x] Mutation checks run only the targeted tests per mutant; Pages build fixed; BATS 485 → 507

## Shipped in 3.9.1: default and primary accounts

Quick-plan → build → adversarial sentinel review (findings fixed with
regressions) → bash 3.2 / 4.1 container runs.
[plan](docs/plans/2026-10-23-account-primary-quickplan.md).

- [x] `rdf account default <name>` sets the account launchers use when no
      `@name` or `cuse` picks one
- [x] `rdf account primary <name>` moves which login `~/.claude` holds; it
      refuses while Claude Code runs and undoes every move on failure
- [x] bash 3.2 (macOS): `set -e` killed `/r-context-audit` on BSD `find`; the
      handled `command` failures now run in a subshell, with a macOS CI smoke
- [x] Docs: quickstart covers launchers and accounts; em dashes swept from
      docs, changelog and release names; BATS 478 → 485

## Shipped in 3.9.0: multi-account launchers

Quick-plan → build → challenge review → QA + sentinel with two fix waves.
[plan](docs/plans/2026-10-22-claude-accounts-quickplan.md).

- [x] `rdf account` runs extra Claude Code accounts in their own
      `~/.claude-<name>` config dirs that share projects, auto memory,
      `--resume` history and config with `~/.claude` through symlinks
- [x] `rdf shell init` emits the `claude`/`c`/`cs`/`ch`/`cuse` launchers with
      `@account` and sticky per-shell account switching; they survive Claude
      Code's Bash-tool shell snapshot and fail closed on any resolution error
- [x] Platform triage 3.9 against Claude Code 2.1.308; BATS 455 → 478

## Shipped in 3.8.1: phase scope guard

Spec → plan → build → sentinel for the scope guard, then two adversarial review
rounds over `/r-build`'s parallel-worktree path.
[design](docs/specs/2026-09-24-worktree-scope-guard-design.md) ·
[plan](docs/plans/2026-09-24-worktree-scope-guard-plan.md).

- [x] The phase scope guard works in every project, not just RDF's own
      checkout: `rdf_phase_hook_install` turns it on for `rdf/phase-*`
      branches and chains the project's own hooks
- [x] `/r-build` parallel-worktree dispatch runs end to end: each phase
      works and commits in its own worktree, merges linearly, and keeps its
      result files; setup refuses unsafe states up front
- [x] CI lints the pre-commit hook and smokes the guard on macOS bash 3.2;
      BATS 423 → 455

## Shipped in 3.8.0: context economy (spec A)

Spec → plan → build → sentinel in one unattended pass.
[design](docs/specs/2026-09-23-model-effort-routing-token-telemetry-design.md) ·
[plan](docs/plans/2026-09-23-model-effort-routing-token-report-plan.md).

- [x] Role-based model + effort routing from `agent-meta.json`, with effort
      variants (`rdf-engineer-focused`, `rdf-reviewer-challenge`)
- [x] `rdf tokens`: measured per-session cost from local transcripts; shown
      by `/r-save` and `/r-start`
- [x] `rdf doctor --scope harness` catches the Opus 5.5 `medium` default and
      effort flattening (14 → 15 scopes)
- [x] Session-scoped state keyed on `CLAUDE_CODE_SESSION_ID`; BATS 364 → 423

## Shipped in 3.6.4: core-seam reliability

Top-5 item 1, executed spec → plan → build → sentinel in one pass.
[design](docs/specs/2026-08-18-core-seam-reliability-design.md) ·
[plan](docs/plans/2026-08-18-core-seam-reliability-plan.md).

- [x] `rdf sync` truncation data-loss path closed; one shared
      frontmatter-strip for sync + doctor
- [x] Generation hard-fails when an agent is missing from `agent-meta.json`
- [x] State-helper delivery inverted: deploy-owned per-file symlinks
      (drift-impossible on checkouts), `rdf generate` never writes to `$HOME`
- [x] Plugin SessionStart bootstrap: full pipeline on plugin installs
- [x] Doctor `catalogs` + `state-helpers` scopes (11 → 13 checks); BATS
      222 → 246

## Shipped in 3.6.0: "Reach" (Wave 2)

Built on a primary-source Skills-schema probe + fresh re-plan of Phases 8-11
(as gated). Antigravity CLI locked in as a first-class citizen alongside
Claude Code and Codex; gemini-cli demoted to a frozen legacy tier for
enterprise Gemini CLI users. Spec + plan:
[design](docs/specs/2026-07-15-scale-reach-design.md) ·
[plan](docs/plans/2026-07-15-scale-reach-plan.md).

- [x] agent-skills adapter: shared `.agents/skills/<cmd>/SKILL.md` surface
      (Codex + Antigravity), `rdf generate agent-skills` + `antigravity`
      composite, workspace deploy symlink
- [x] Claude Code intent-trigger `description:` frontmatter on generated
      commands (canonical stays frontmatter-free, contract-tested)
- [x] gemini-cli TOML-escaping fix (`'''` literal strings; 15/37 command
      files previously failed strict parsing) + `{{args}}` lossy NOTE
- [x] Deploy/sync BATS coverage (audit M6) + doctor/sync frontmatter-strip
      guards + [multi-tool parity matrix](docs/multi-tool-parity.md)

## The 2026-08 quality pass

From a full product-quality pass (architecture, docs, assumptions, measured
usage, industry landscape; every item below verified against source before
it earned a slot):

1. [x] **Core-seam reliability**: shipped in 3.6.4 (see above)
2. [x] **Make "drop it on any repo" true**: shipped in 3.6.5. rfxn content
       extracted to the opt-in `rfxn-workspace` profile (hooks, `/r-init`
       output, commands, reference docs all generic + grep-guarded),
       `reference/` ships in CC-family outputs and `~/.claude/reference`,
       deploy exits 1 on skips with a real hooks-merge how-to, node profile
       detection, doc truth sweep (bash 3.2+ floor, links, `--tools`)
3. ~~**Right-size the command surface to measured usage**~~: dropped
       2026-09-24
4. [x] **Consolidate adapters on evidence**: shipped in 3.7.0. Shared
       adapter library, skills-native cc/plugin output, codex
       via composite, project-scoped AGENTS.md, `--tools` real, dead
       catalogs removed
5. [ ] **(partial)** **Platform-alignment gate + eval hardening**: first
       case ruled (Agent Teams → keep dispatcher; `docs/platform-triage.md`
       ledger + `/r-ship` 1d gate); contract hardening landed (negation
       guards + structural assertions, D3). Trigger/activation evals and
       OWASP posture remain; see *Next: platform alignment follow-ons* above

## Delivered: 3.4 "Memory & Context"

- [x] Context-scoped governance loading (3.2 T3): scoped `.claude/rules/`,
      core left unscoped so it survives compaction
- [x] Zero-effort auto-memory: SessionEnd journal capture + a lessons ID-index
      injected read-only at session start
- [x] Published per-session context cost with the `rdf-overhead.sh` harness
      (default ~0.1K / `--rules` ~2.1K / `rdf-lite` ~0.7K always-loaded tokens)
- [x] `rdf-lite` minimal deploy variant

## Delivered: 3.5.0 "Scale"

- [x] Scale-adaptive ceremony: task-class tiers (full / quick-plan / bugfix)
      with a security floor; tiers only remove ceremony, never the security
      pass
- [x] `/r-spec` Phase 1.5 Clarify de-ambiguation micro-gate
- [x] `/r-build` consistency micro-gate (`rdf-consistency.sh`,
      spec↔plan↔tasks)
- [x] Living current-state spec (`docs/specs/CURRENT.md`) folded at `/r-ship`

## Deferred (tracked, not scheduled)

- Wave 3 coordination re-triage → a later minor (message bus recommended against,
  obsoleted by native background agents; only phantom collect-spool cleanup
  survives, since the read-only peer view shipped as `rdf peers` in 3.9.5)
- Debt cleanup follow-ups beyond the executed 3.2 T5 cuts (shipped in 3.3.1)

## Shipped: the public surface

- [x] LICENSE file, dynamic badges, accurate command inventory
- [x] Community health files: security policy, code of conduct, issue templates
- [x] User-agnostic paths throughout docs and CLI output (`~/.claude`, not
      hardcoded home directories)
- [x] Custom social-preview image and project homepage

## Shipped: the five-minute on-ramp

Make "drop it on any repo" true for someone with zero rfxn context:

- [x] Quickstart: clone → generate → deploy → `/r-init` on your own repo,
      with a worked example on a generic project
- [x] Recorded demo (real session, not mockups) at the top of the README
- [x] First-run hardening: everything works from a fresh clone under any
      user account, with no rfxn workspace assumptions (3.6.5 extracted the
      rfxn content; 3.7.0 fixed the fresh-clone failures found 2026-09-02:
      hooks how-to on an empty HOME, doctor self-warnings, derfxn suite
      wired into CI, context-audit off-workspace, stack-aware CONTRIBUTING,
      bash 3.2 floor restored for rdf init/doctor)

## Shipped: first-class Claude Code plugin

Full plugin-marketplace citizenship:

- [x] Installable via `/plugin marketplace add rfxn/rdf` +
      `/plugin install rdf@rdf` (repo as its own marketplace)
- [x] Design pass on command namespacing (`/r-start` vs `/rdf:r-start`)
      and dual install modes (symlink deploy vs plugin install)
- [x] `claude plugin validate --strict` in CI
- [x] Plugin-tier state parity: SessionStart bootstrap delivers the
      `~/.rdf/state` helpers, so the full pipeline runs on plugin installs
      (3.6.4)
- [x] Submission to the community plugin marketplace

---

*This file tracks direction, not promises. The changelog records what
actually shipped.*
