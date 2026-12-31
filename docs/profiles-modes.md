---
title: Profiles and Modes
parent: Guides
nav_order: 2
description: "What the code is, what you are doing and what you touch: how RDF's 13 profiles, 7 modes and automatic checks shape each agent's work."
---

# Profiles and modes
{: .no_toc }

A **profile** says what the code is. A **mode** says what you are doing right now. RDF
then looks at what each change touches and picks the **checks**. You pick the mode, and can
ask for a [lighter process](pipeline.md#pick-a-tier) on a small change.

1. TOC
{:toc}

![Your stack sets the profile, your focus sets the mode, and what the change touches sets the checks](assets/profiles-modes.svg)

## How they combine

Take one change: a fix to the login code of a Python service.

| What sets it | Value | What it brings |
|--------------|-------|----------------|
| Profile, from the project | `python` | Python conventions, and a watch for unsafe deserialization and SSRF |
| Mode, from you | `debugging` | A test must reproduce the bug before a fix is accepted |
| Checks, from the change | Credentials | Self-report, QA and a full review with a security pass |

Switch to `/rdf:r-mode security` and the profile and the files stay the same, but the planner
now starts from how someone would attack the login.

## Profiles

Profiles seed governance for a stack. `rdf init` detects them from project
structure, `/rdf:r-init` does the same in the plugin, and they stay with the project. Several stack automatically on
multi-domain repositories:

```bash
# detect the stack and set the project up
rdf init ~/projects/app
# choose the profiles yourself
rdf init ~/projects/app --type rust,infrastructure
# add only the rules and reference docs
rdf profile apply ~/projects/app
# see what is available
rdf profile list
```

| Profile | Covers | Security focus | Refs |
|---------|--------|----------------|------|
| **core** | Commit protocol, verification, AI agent discipline (always active) | Secrets, input validation, injection defense | 4 |
| **shell** | Quoting, portability, error handling, process management | Command injection, TOCTOU races, SUID confusion | 3 |
| **python** | Typing, packaging, fixtures, async patterns | Deserialization, SSRF, import hijacking | 3 |
| **frontend** | Components, a11y (WCAG 2.1 AA), CSS, performance | XSS, CSRF, CSP, auth token storage | 4 |
| **database** | Schema design, migration safety, query discipline | SQL injection, least privilege, RLS | 4 |
| **go** | Error handling, concurrency, interfaces, modules | Race conditions, TLS config, deserialization | 3 |
| **rust** | Ownership, error handling, unsafe discipline, cargo | Unsafe without invariants, yanked crates | 3 |
| **typescript** | Strict mode, async discipline, Node.js backend | Prototype pollution, dependency confusion | 3 |
| **node** | Module-system discipline, async patterns, npm hygiene | Governance template only | 0 |
| **perl** | strict/warnings, three-arg open, regex security, taint mode | Regex DoS, taint bypass, injection via open() | 3 |
| **php** | strict_types, PSR, parameterized queries, Laravel and Symfony | SQL injection, deserialization, SSRF, CSRF | 3 |
| **infrastructure** | Terraform, Kubernetes, Ansible, secrets, CI/CD | State file exposure, secret sprawl, RBAC drift | 3 |
| **rfxn-workspace** | R-fx Networks org overlay, opt-in only and never auto-detected | Shared-library release workflow, consumer verification | 1 |

*Refs* counts the reference docs copied into `.rdf/governance/reference/`.
Detection signals live in [`profiles/detection-rules.md`](https://github.com/rfxn/rdf/blob/main/profiles/detection-rules.md).

## Modes

A mode lasts until you switch. `/rdf:r-mode <name>`, or `rdf mode <name>` in a terminal,
writes its rules to `.rdf/governance/mode.md`, where the agents that design, build and
review read them:

| Mode | Use it for |
|------|-----------|
| `development` | The default TDD workflow: features, bug fixes, refactoring |
| `security` | Threat modeling, vulnerability analysis, hardening |
| `performance` | Profiling, optimization, bottleneck analysis |
| `migration` | Upgrades, platform moves, data transforms |
| `refactoring` | Large restructuring and code movement, preserving behavior |
| `debugging` | Hypothesis-driven bug hunts, incident response, root cause analysis |
| `documentation` | Read-then-write work: README rewrites, API docs, man pages, guides |

Short aliases work too: `dev`, `refactor`, `debug` and `docs`.
Installed from source? Leave out the `rdf:` prefix.

### What each mode changes

| Mode | The planner starts by asking | The work can't pass without |
|------|------------------------------|-----------------------------|
| `development` | What should this do, and what is best practice? | The checks that fit what you touched |
| `security` | How would someone attack this? | QA and a review on every phase. Security findings block |
| `debugging` | What are the likely causes, ranked by evidence? | A test that reproduces the bug, before the fix |
| `refactoring` | What calls this, and what does it call? | Proof that behavior didn't change, and no old name left behind |
| `performance` | What is slow, and how do we know? | Before and after measurements, with no measured path over 5% slower |
| `migration` | What breaks, and how do we roll back? | All four checks, with the rollback tested too |
| `documentation` | What is missing or out of date? | Each statement checked against the source, and a user test |

Each mode is one file you can read:
[`modes/`](https://github.com/rfxn/rdf/tree/main/modes).

A mode only adds. In `security` mode, for example, QA and the reviewer run on every
phase and security findings block. No mode removes a check.

## Which rules win

The most specific rule wins:

```text
project CLAUDE.md  >  workspace CLAUDE.md  >  profile defaults  >  core defaults
```

A project rule overrides a profile default, and a workspace rule overrides core.
See [Configuration](configuration.md) for the files involved.
