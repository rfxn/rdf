<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.svg">
    <img alt="RDF: your project's rules on every agent task. A docs edit passes one check, a one-file change two, a credential change three" src="assets/banner-dark.svg" width="830">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/rfxn/rdf/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/rfxn/rdf/ci.yml?branch=main&style=flat-square&label=CI" alt="CI"></a>
  <a href="CHANGELOG"><img src="https://img.shields.io/github/v/release/rfxn/rdf?style=flat-square&label=version&color=15803d" alt="Version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL_v2-15803d?style=flat-square" alt="License: GPL v2"></a>
  <a href="#6-tool-integration"><img src="https://img.shields.io/badge/adapters-5-51607a?style=flat-square" alt="5 adapters"></a>
  <a href="https://rfxn.github.io/rdf/profiles-modes.html"><img src="https://img.shields.io/badge/profiles-13-51607a?style=flat-square" alt="13 profiles"></a>
</p>

**RDF makes Claude Code, Codex and Antigravity CLI follow your project's rules on every task.**
It learns your repo, writes the rules down, and takes each change from spec to release with
checks sized to the risk.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/pipeline-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/pipeline-light.svg">
    <img alt="The RDF pipeline: spec, plan, build and ship. Each build phase passes gates set by what it touches, and failed work goes back to be fixed" src="assets/pipeline-dark.svg" width="830">
  </picture>
</p>

> (C) 2026 R-fx Networks &lt;proj@rfxn.com&gt; / GNU GPL v2

## What's New

- **Sessions outlive the connection:** `rdf c -t` runs Claude Code in tmux, and `rdf attach` brings you back
- **Logins warn before they expire:** account lists show the time left (Linux)
- **Sessions find each other:** `rdf peers` shows each live session, on any account

Full history: [CHANGELOG](CHANGELOG).

## Contents

[Quick Start](#quick-start) · [Introduction](#1-introduction) · [Installation](#2-installation) ·
[Configuration](#3-configuration) · [Usage](#4-usage) · [Sessions](#5-sessions-and-accounts) ·
[Tools](#6-tool-integration) · [Troubleshooting](#troubleshooting) · **[Full docs](https://rfxn.github.io/rdf/)**

## Quick Start

You need `git`, `bash` 3.2+, `jq` and an AI coding tool.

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

Then open your project in Claude Code:

```text
/r-init      read the code and write its rules
/r-start     see version, plan progress and warnings
/r-spec      describe a change; each command names the next
```

## 1. Introduction

| You get | Because |
|---------|---------|
| Rules that stick | Agents read them before they work |
| Mistakes caught early | A reviewer challenges the spec and the plan first |
| Proof, not promises | Gates show test output and commit hashes |
| Visible spend | `rdf tokens` reads transcripts on your machine and sends nothing |
| A small footprint | The default deploy adds ~0.1K always-loaded tokens, [before `CLAUDE.md` and skills](https://rfxn.github.io/rdf/token-usage.html#what-rdf-adds-to-every-session) |

## 2. Installation

| Route | How |
|-------|-----|
| From source | [Quick Start](#quick-start), above |
| Claude Code plugin | `/plugin marketplace add rfxn/rdf`, then `/plugin install rdf@rdf`. Commands become `/rdf:r-*` |
| Codex, Antigravity CLI and others | [Tool Integration](#6-tool-integration) |
| Upgrade | `git pull`, then generate and deploy again |

The [Quickstart](https://rfxn.github.io/rdf/quickstart.html) covers hooks and `PATH`, and the
[FAQ](https://rfxn.github.io/rdf/faq.html#update-and-uninstall) covers removal.

## 3. Configuration

`rdf init` and `/r-init` cover most projects. Your rules are plain files:

| To change | Edit |
|-----------|------|
| Project rules | `CLAUDE.md` |
| Generated governance | `.rdf/governance/`, or run `/r-refresh` |
| Detected stack | `rdf init <path> --type rust,infrastructure` |

The most specific rule wins. See the
[configuration reference](https://rfxn.github.io/rdf/configuration.html).

## 4. Usage

| When you want to | Run |
|------------------|-----|
| Pick up where you left off | `/r-start` |
| Design a change | `/r-spec` |
| Split it into phases | `/r-plan`, or `/r-plan --bugfix` for a small fix |
| Build it through the gates | `/r-build` |
| Release it | `/r-ship` |
| Check any diff | `/r-verify` or `/r-review` |
| Stop for the day | `/r-save` |
| Check project health | `rdf doctor` |
| See what sessions cost | `rdf tokens` |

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
| Launch Claude Code or Codex | `rdf c` or `rdf x` |
| Survive a dropped connection | `rdf c -t`, then `rdf attach` |
| Use another account | `rdf c @personal`, or `rdf use personal` for this shell |
| See what is running | `rdf attach list` and `rdf peers` |

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/terminal-sessions-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/terminal-sessions-light.svg">
    <img alt="rdf attach list and rdf peers show each session's tool, account, login time left, state and title" src="assets/terminal-sessions-dark.svg" width="830">
  </picture>
</p>

Accounts share projects, memory and `--resume` history. See
[launchers and accounts](https://rfxn.github.io/rdf/accounts.html).

## 6. Tool Integration

| Tool | Commands | Setup |
|------|----------|-------|
| Claude Code | All 38 | `rdf deploy claude-code`, or the plugin |
| Codex CLI | 11 lifecycle | `rdf init <path> --tools codex` |
| Antigravity CLI | 11 lifecycle | `rdf init <path> --tools antigravity` |
| `AGENTS.md` tools | Instructions only | `rdf init <path> --tools agents-md` |
| Gemini CLI | Frozen legacy tier | `rdf generate --deploy gemini-cli` |

[What each tool supports](https://rfxn.github.io/rdf/multi-tool-parity.html).

## 7. Production Use

RDF governs [APF](https://github.com/rfxn/advanced-policy-firewall),
[LMD](https://github.com/rfxn/linux-malware-detect) and
[BFD](https://github.com/rfxn/brute-force-detection), security tools on ~350,000 servers.
[The numbers](https://rfxn.github.io/rdf/production.html).

## Troubleshooting

| You see | Do this |
|---------|---------|
| `/r-start` shows no governance | Run `/r-init` in the project |
| A blank status line | Install `jq` and merge the [hooks](https://rfxn.github.io/rdf/quickstart.html#option-a-from-source-recommended) |
| `rdf doctor` warns about your README | Optional: those are [RDF's README suggestions](https://rfxn.github.io/rdf/faq.html#rdf-doctor-warns-about-my-readme) |
| Your SSH connection dropped | `rdf attach`, if you launched with `-t` |

More in the [FAQ](https://rfxn.github.io/rdf/faq.html).

## Support

[Discussions](https://github.com/rfxn/rdf/discussions) ·
[Issues](https://github.com/rfxn/rdf/issues/new/choose) · [Contributing](CONTRIBUTING.md) ·
[Security](SECURITY.md) · [Roadmap](ROADMAP.md) · [Status line](docs/context-bar.md)

## License

[GNU General Public License v2.0](LICENSE).

**7 agents · 38 commands · 16 scripts · 13 profiles · 5 adapters · 7 modes**
