---
title: Slash Commands
parent: Reference
nav_order: 1
description: "Every RDF slash command: session lifecycle, the spec-to-ship pipeline, review and audit, and utilities for Claude Code."
---

# Slash commands
{: .no_toc }

RDF ships 38 commands: 22 lifecycle and 16 utility. Run them inside your agent
session. Installed from source? Leave out the `rdf:` prefix.

*Dispatches* names the [agents](agents.md) a command hands work to.

1. TOC
{:toc}

## Session

| Command | Purpose |
|---------|---------|
| `/rdf:r-init` | Scan the project and generate its governance in `.rdf/governance/` |
| `/rdf:r-start` | Load project context and show a health dashboard |
| `/rdf:r-save` | End a session: sync plan progress, memory and the session log |
| `/rdf:r-status` | Show the project health dashboard without changing anything |
| `/rdf:r-tasks` | Show task list progress for long-running commands |
| `/rdf:r-mode` | Say what you are doing: switch the [mode](profiles-modes.md#modes) until you switch again |
| `/rdf:r-env` | Assess this host and print exact fixes ([details](configuration.md#check-your-environment)) |
| `/rdf:r-refresh` | Re-derive governance from the codebase after it drifts |
| `/rdf:r-sync` | Pull emergency edits from the deployed location back to canonical |
| `/rdf:r-context-audit` | Measure context overhead, with a score and drift detection |

## Pipeline

| Command | Dispatches | Purpose |
|---------|-----------|---------|
| `/rdf:r-spec` | reviewer | Design: discover, brainstorm, write a spec, challenge review |
| `/rdf:r-plan` | reviewer | Plan: decompose a spec into phases, challenge review |
| `/rdf:r-build [N\|--parallel]` | dispatcher, qa | Execute plan phases with TDD and quality gates |
| `/rdf:r-ship` | qa, reviewer | Release: preflight, verify, prep, publish, report |
| `/rdf:r-vpe` | none | Run the whole pipeline from one outcome-oriented request |

## Review and audit

| Command | Dispatches | Purpose |
|---------|-----------|---------|
| `/rdf:r-verify` | qa | QA verification against a diff or scope |
| `/rdf:r-test` | uat | User acceptance testing from an end-user persona |
| `/rdf:r-review` | reviewer | Adversarial review in challenge or sentinel mode |
| `/rdf:r-review-answer` | none | Route review findings to fix, rebut or defer, with an audit trail |
| `/rdf:r-verify-claim` | none | Verify one falsifiable claim about the codebase (5 claim classes) |
| `/rdf:r-audit` | reviewer, qa | Full codebase audit across all domains |
| `/rdf:r-audit-slop` | engineer, reviewer | Find AI slop: dead code, orphan helpers, no-op functions |

## Utilities

| Command | Purpose |
|---------|---------|
| `/rdf:r-util-mem-compact` | Archive stale `MEMORY.md` entries |
| `/rdf:r-util-mem-audit` | Fact-check `MEMORY.md` against live state |
| `/rdf:r-util-claudemd-review` | Find `CLAUDE.md` improvements and prose drift from recent conversations |
| `/rdf:r-util-chg-gen` | Generate changelog entries from a diff or commit range |
| `/rdf:r-util-chg-dedup` | Deduplicate changelog entries |
| `/rdf:r-util-rel-squash` | Plan and execute a release branch squash |
| `/rdf:r-util-doc-gen` | Generate publication-ready documentation |
| `/rdf:r-util-ci-gen` | Generate a GitHub Actions CI workflow |
| `/rdf:r-util-lib-sync` | Detect drift in shared libraries across projects |
| `/rdf:r-util-lib-release` | Run a shared library release |
| `/rdf:r-util-proj-cross` | Analyze convention drift across projects |
| `/rdf:r-util-code-scan` | Find bugs by pattern class |
| `/rdf:r-util-code-map` | Print a structural map of a large source file |
| `/rdf:r-util-code-modernize` | Assess modernization maturity and plan remediation |
| `/rdf:r-util-test-dedup` | Find duplicate and overlapping tests |
| `/rdf:r-util-test-scope` | Recommend which tests to run for a diff |
