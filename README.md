<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.svg">
    <img alt="Run your coding agent like an engineering team, by your project's rules, from first idea to release. Someone builds and someone else pushes back: spec, plan, build and ship" src="assets/banner-dark.svg" width="830">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/rfxn/rdf/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/rfxn/rdf/ci.yml?branch=main&style=flat-square&label=CI" alt="CI"></a>
  <a href="CHANGELOG"><img src="https://img.shields.io/github/v/release/rfxn/rdf?style=flat-square&label=version&color=0e7490" alt="Version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL_v2-0e7490?style=flat-square" alt="License: GPL v2"></a>
  <a href="#6-tool-integration"><img src="https://img.shields.io/badge/adapters-5-52525b?style=flat-square" alt="5 adapters"></a>
  <a href="https://rfxn.github.io/rdf/profiles-modes.html"><img src="https://img.shields.io/badge/profiles-13-52525b?style=flat-square" alt="13 profiles"></a>
</p>

**RDF gives Claude Code a planner, an engineer, QA and a reviewer who pushes back, on the design
as well as the code.** They work by your project's rules, from first idea to release.

```bash
claude plugin marketplace add rfxn/rdf && claude plugin install rdf@rdf
```

Start Claude Code in your project and run `/rdf:r-init`. For Codex, Antigravity CLI or `rdf` in
your own terminal, [install from source](#quick-start).

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/agents-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/agents-light.svg">
    <img alt="The seven RDF agents. The planner designs and the reviewer argues with the design. The dispatcher runs the plan and the engineer builds test-first. QA, the reviewer, a user tester and a claims checker check the result" src="assets/agents-dark.svg" width="830">
  </picture>
</p>

## What's New

| New | Try it |
|-----|--------|
| Profiles in the plugin | `/rdf:r-init` detects your stack |
| Modes your agents follow | `/rdf:r-mode security` |
| Sessions that outlive the connection | `rdf run claude --tmux`, then `rdf attach` |
| A warning before a login expires | `rdf account list` (Linux) |

[Changelog](CHANGELOG)

## Contents

[Quick Start](#quick-start) · [Introduction](#1-introduction) · [Installation](#2-installation) ·
[Configuration](#3-configuration) · [Usage](#4-usage) · [Sessions](#5-sessions-and-accounts) ·
[Tools](#6-tool-integration) · [Troubleshooting](#troubleshooting) · **[Full docs](https://rfxn.github.io/rdf/)**

## Quick Start

From source, you need `git`, `bash` 3.2+ and `jq`:

```bash
git clone https://github.com/rfxn/rdf.git ~/rdf && cd ~/rdf
bin/rdf generate claude-code && bin/rdf deploy claude-code
bin/rdf init ~/projects/my-app    # detects your stack, writes CLAUDE.md and .rdf/
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/terminal-demo-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/terminal-demo-light.svg">
    <img alt="rdf init detects a Python project and writes CLAUDE.md and .rdf, then rdf doctor confirms each piece is in place" src="assets/terminal-demo-dark.svg" width="830">
  </picture>
</p>

Open your project in Claude Code and run `/rdf:r-init`, then pick a start from [Usage](#4-usage).
Installed from source? Leave out the `rdf:` prefix.

## 1. Introduction

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/pipeline-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/pipeline-light.svg">
    <img alt="The RDF pipeline: spec, plan, build and ship. Each build phase passes gates set by what it touches, and failed work goes back to be fixed" src="assets/pipeline-dark.svg" width="830">
  </picture>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/architecture-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/architecture-light.svg">
    <img alt="How it fits together. You ask with a command, seven agents do the work, your rules go in from CLAUDE.md and .rdf/governance, and a record comes out: specs, plans, commits and a changelog" src="assets/architecture-dark.svg" width="830">
  </picture>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/change-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/change-light.svg">
    <img alt="One real change in numbers. Spec: 6 must-fixes raised, first approach replaced. Plan: 2 must-fixes resolved. Build: 20 more tests. Review: 2 problems fixed. Ship: 3.8.1 with CI green" src="assets/change-dark.svg" width="830">
  </picture>
</p>

[Follow that change](https://rfxn.github.io/rdf/real-change.html) · [Read a full review](https://rfxn.github.io/rdf/example-review.html) · [Architecture](https://rfxn.github.io/rdf/architecture.html)

## 2. Installation

| Route | How |
|-------|-----|
| Claude Code plugin | The one line at the top. Commands start with `/rdf:` |
| From source | [Quick Start](#quick-start). Adds `rdf` to your terminal |
| Codex, Antigravity CLI and others | [Tool Integration](#6-tool-integration) |
| Upgrade | `git pull`, then generate and deploy again |
| Hooks and `PATH` | [Quickstart](https://rfxn.github.io/rdf/quickstart.html) |
| Context cost | The default deploy adds ~0.1K always-loaded tokens, [before `CLAUDE.md` and skills](https://rfxn.github.io/rdf/token-usage.html#what-rdf-adds-to-every-session) |
| Remove | [FAQ](https://rfxn.github.io/rdf/faq.html#update-and-uninstall) |

## 3. Configuration

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/profiles-modes-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/profiles-modes-light.svg">
    <img alt="Your stack sets the profile, your focus sets the mode, and what the change touches sets the checks. In each mode the same planner starts from a different question" src="assets/profiles-modes-dark.svg" width="830">
  </picture>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/rules-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/rules-light.svg">
    <img alt="The most specific rule wins: core rules, then your stack profile, then the workspace CLAUDE.md, then the project CLAUDE.md" src="assets/rules-dark.svg" width="830">
  </picture>
</p>

| To change | Do this |
|-----------|---------|
| Your focus | `/rdf:r-mode security` |
| Your stack | `rdf init <path> --type rust,infrastructure` |
| Project rules | Edit `CLAUDE.md` |
| What RDF learned | Edit `.rdf/governance/`, or run `/rdf:r-refresh` |

[Profiles and modes](https://rfxn.github.io/rdf/profiles-modes.html) · [Configuration reference](https://rfxn.github.io/rdf/configuration.html)

## 4. Usage

| You have | Run | You get |
|----------|-----|---------|
| An idea | `/rdf:r-spec` | A design that a reviewer has tried to break |
| A spec | `/rdf:r-plan` | Small phases, each with its files and tests |
| A bug | `/rdf:r-plan --bugfix` | A plan that starts with a failing test |
| A plan | `/rdf:r-build` | Tested commits, one phase at a time |
| A finished branch | `/rdf:r-ship` | Checks, a changelog and a pull request |
| Any diff | `/rdf:r-review` | A second opinion that tries to prove you wrong |
| A new day | `/rdf:r-start` | Where you left off, and what is next |
| The end of one | `/rdf:r-save` | Your progress saved for next time |

All [38 commands](https://rfxn.github.io/rdf/commands.html) ·
[CLI reference](https://rfxn.github.io/rdf/cli.html) ·
[How gates are chosen](https://rfxn.github.io/rdf/pipeline.html)

<details>
<summary><strong>Exit codes</strong></summary>

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Failure, including a FAIL from `rdf doctor` |
| 2 | Invalid usage of a launch, `attach`, `peers` or `tokens` command, or an unknown account |

`rdf migrate` has [its own set](https://rfxn.github.io/rdf/cli.html#exit-codes).
</details>

## 5. Sessions and Accounts

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/sessions-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/sessions-light.svg">
    <img alt="The network drops and your terminal ends, but the session keeps working until rdf attach brings you back" src="assets/sessions-dark.svg" width="830">
  </picture>
</p>

| When you want to | Run |
|------------------|-----|
| Launch Claude Code or Codex | `rdf run claude` or `rdf run codex` |
| Survive a dropped connection | `rdf run claude --tmux`, then `rdf attach` |
| Use another account | `rdf run claude @personal`, or `rdf use personal` for this shell |
| See what is running | `rdf attach list` and `rdf peers` |

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/terminal-sessions-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/terminal-sessions-light.svg">
    <img alt="rdf attach list and rdf peers show each session's tool, account, login time left, state and title" src="assets/terminal-sessions-dark.svg" width="830">
  </picture>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/accounts-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/accounts-light.svg">
    <img alt="Two logins, one set of projects. Accounts named work and personal keep their own login and usage limits, and share projects, memory, resume history, settings, agents and commands" src="assets/accounts-dark.svg" width="830">
  </picture>
</p>

[Accounts and launchers](https://rfxn.github.io/rdf/accounts.html)

## 6. Tool Integration

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/tools-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/tools-light.svg">
    <img alt="Written once, for every tool. RDF generates its agents, commands, profiles, modes and scripts for Claude Code, its plugin, Codex, Antigravity CLI, AGENTS.md tools and Gemini CLI" src="assets/tools-dark.svg" width="830">
  </picture>
</p>

| Tool | Commands | Setup |
|------|----------|-------|
| Claude Code | All 38 | `rdf deploy claude-code`, or the plugin |
| Codex CLI | 11 lifecycle | `rdf init <path> --tools codex` |
| Antigravity CLI | 11 lifecycle | `rdf init <path> --tools antigravity` |
| `AGENTS.md` tools | Instructions only | `rdf init <path> --tools agents-md` |
| Gemini CLI | Frozen legacy tier | `rdf generate --deploy gemini-cli` |

[What each tool supports](https://rfxn.github.io/rdf/multi-tool-parity.html).

## 7. Production Use

We build three security tools with RDF. They run on ~350,000 servers:

| Tool | Its job | What a bug would do |
|------|---------|---------------------|
| [APF](https://github.com/rfxn/advanced-policy-firewall) | Firewall | Lock admins out of their own servers |
| [LMD](https://github.com/rfxn/linux-malware-detect) | Malware scanner | Quarantine legitimate files |
| [BFD](https://github.com/rfxn/brute-force-detection) | Login guard | Miss real attacks |

[The numbers](https://rfxn.github.io/rdf/production.html)

## Troubleshooting

| You see | Do this |
|---------|---------|
| `/rdf:r-start` shows no governance | Run `/rdf:r-init` in the project |
| A blank status line | Install `jq` and merge the [hooks](https://rfxn.github.io/rdf/quickstart.html#option-a-from-source) |
| `rdf doctor` warns about your README | Optional: those are [RDF's README suggestions](https://rfxn.github.io/rdf/faq.html#rdf-doctor-warns-about-my-readme) |
| Your SSH connection dropped | `rdf attach`, if you launched with `--tmux` |

More in the [FAQ](https://rfxn.github.io/rdf/faq.html).

## Support

[Discussions](https://github.com/rfxn/rdf/discussions) ·
[Issues](https://github.com/rfxn/rdf/issues/new/choose) · [Contributing](CONTRIBUTING.md) ·
[Security](SECURITY.md) · [Roadmap](ROADMAP.md) · [Status line](docs/context-bar.md)

## License

[GNU General Public License v2.0](LICENSE).

**7 agents · 38 commands · 16 scripts · 13 profiles · 5 adapters · 7 modes**

(C) 2026 R-fx Networks &lt;proj@rfxn.com&gt;
