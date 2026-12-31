---
title: Agents
parent: Reference
nav_order: 4
description: "RDF's seven universal agents and two effort variants: roles, models, tool access and how work is routed between them."
---

# Agents
{: .no_toc }

In Claude Code, RDF splits the work between seven agents. Some design and build, others
push back, and the ones that touch your code read your project's rules first. Codex and Antigravity CLI get the
[core commands](multi-tool-parity.md) without separate agents.

1. TOC
{:toc}

![The seven RDF agents: who designs, who builds and who checks](assets/agents.svg)

## Who does what, and when

| Stage | Agent | What it hands over | Edits your code |
|-------|-------|--------------------|-----------------|
| Design | **Planner** | A spec, then a plan in small phases | No, it writes specs and plans |
| Design | **Reviewer**, challenge | Findings on the spec and the plan, before you approve them | No edit tools |
| Build | **Dispatcher** | Finished phases. Builds small ones itself, sends bigger ones to an engineer, then runs the checks | Yes, on small phases |
| Build | **Engineer** | A failing test, the code that passes it, and the evidence | Yes |
| Check | **QA** | Results of your project's lint, tests and rules | No edit tools |
| Check | **Reviewer**, sentinel | Findings on the change, each with steps and evidence | No edit tools |
| Check | **User tester** | What happened when it used the change like a customer | No edit tools |
| Check | **Claims checker** | A verdict on each claim in a text you're about to post | Told not to; it writes only its report |

When a check fails, the finding goes back to be fixed, up to three times. After that
the dispatcher stops and brings it to you.

`/rdf:r-spec` and `/rdf:r-plan` run the planner in your own session, so you can talk to it. The
others start fresh, with only what their job needs.

## Call one yourself

| When you want | Run |
|---------------|-----|
| Holes poked in a spec or a plan | `/rdf:r-review --challenge <file>` |
| Finished work attacked | `/rdf:r-review --sentinel` |
| Your project's checks run on a diff | `/rdf:r-verify` |
| Someone to use it like a customer | `/rdf:r-test` |
| Text checked before you post it | Ask Claude to use the `rdf-claims` agent |

Installed from source? Leave out the `rdf:` prefix.

[A full review, as written](example-review.md) shows what comes back.

## The same agent, on your project

An agent's prompt says how to do its job. Your governance files add your project's rules, so
QA on a bash firewall and QA on a Python pipeline run different checks. A
[mode](profiles-modes.md#modes) then changes the focus: in `security`, the planner starts
from attacks and the reviewer's security findings block.

## Roster

| Agent | Model · effort | Role | Access |
|-------|----------------|------|--------|
| `rdf-planner` | fable · high | Design specs and implementation plans. `/rdf:r-spec` and `/rdf:r-plan` run this protocol inline; direct dispatch also works | Read and write |
| `rdf-dispatcher` | opus · high | Orchestrate plan phases and TDD cycles | Read and write |
| `rdf-engineer` | opus · xhigh | Implement through the governance protocol | Read and write |
| `rdf-engineer-focused` | opus · medium | Variant for `scope:docs` and `scope:focused` phases. Failures escalate to `rdf-engineer` | Read and write |
| `rdf-qa` | opus · medium | Verification gate | Read and execute |
| `rdf-reviewer` | opus · xhigh | Adversarial sentinel review | Read and execute |
| `rdf-reviewer-challenge` | opus · high | Variant for pre-implementation challenge review | Read and execute |
| `rdf-uat` | opus · medium | User acceptance from an end-user persona | Read and execute |
| `rdf-claims` | opus · high | Fresh-context check of text before it is posted: PR bodies, commit messages, changelogs, issue and chat drafts (direct dispatch) | Read and execute; Edit disallowed, and its prompt limits writes to its report, evidence and scratch |

## Why agents stay narrow

Agents are context buffers, not general-purpose helpers. A QA agent loaded with only
the diff, the test results and the verification protocol catches issues that an agent
carrying the whole session would miss.

## Routing

Routing lives in [`adapters/claude-code/agent-meta.json`](https://github.com/rfxn/rdf/blob/main/adapters/claude-code/agent-meta.json),
which sets `model`, `effort` and `variants`. Variants generate from the base agent's
canonical body. The Agent tool cannot pass effort per call, so each effort level is its
own agent.

| To change | Do this |
|-----------|---------|
| Effort for one session | Use `/effort`, which saves a level per model |
| Effort for every agent | Set `CLAUDE_CODE_EFFORT_LEVEL` |
| The planner's model | Set its `"model"` in `agent-meta.json` and regenerate |

Spec and plan sessions are tuned for `claude --model fable --effort high`, and builds
for `claude --model opus`. No Fable access? Set the planner's `"model"` to `"opus"` and
run `rdf generate claude-code`.

`/rdf:r-util-claudemd-review` deliberately fans out to Sonnet for bulk transcript reading.

## More detail

[WORKFORCE.md](https://github.com/rfxn/rdf/blob/main/WORKFORCE.md) has the organization
chart, per-agent notes and common workflows.
