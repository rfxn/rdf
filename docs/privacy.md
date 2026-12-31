---
title: Privacy Policy
nav_exclude: true
permalink: /privacy
description: "RDF is a local development tool with no telemetry, analytics or account system. What it reads, where your data lives and the few third-party requests it makes."
---

# Privacy Policy

*Effective 2026-07-14*

RDF (rfxn Development Framework) is a local development tool. It is
designed to collect nothing.

## What RDF collects

**Nothing.** RDF has no telemetry, no analytics, no account system, and
makes no network calls to R-fx Networks. The only third-party requests are
the version and pricing lookups `/rdf:r-env` makes when you run it online
(below). There is no data to sell, share, or breach on our side, because
none leaves your machine.

`rdf tokens` (and the per-session summary `/rdf:r-save` records) sends nothing
anywhere. It works only with files on your machine:

- **Reads** the Claude Code transcripts under `~/.claude/projects/` (or
  `$CLAUDE_CONFIG_DIR/projects/` when that is set) and the Codex rollouts under
  `~/.codex/sessions/` and `~/.codex/archived_sessions/`.
- **Writes** its summary to your local `.rdf/work-output/session-log.jsonl`.
- **Caches** rows under `~/.rdf/cache/tokens/`, readable only by you, to make
  later runs fast. The cache holds per-turn usage metadata (token counts, message
  and session ids, model, effort, speed and region, agent type, timestamps,
  working directories and file paths, and for Codex the response and
  parent-thread ids, service tier and sandbox kind) and Codex plan quota samples,
  never message content. It is safe to delete, and `--no-cache` skips it.

`rdf peers` and the login expiry checks are local too. `rdf peers` reads the session
registry, transcripts and the account ids in `.claude.json`. The expiry checks open
`.credentials.json` for the date and whether a login exists, and never print, store or
send a token.

`/rdf:r-env` (the environment assessment) is the one exception, and only when you
run it without `--offline`. It then:

- Asks the public npm registry for the current Claude Code and Codex version
  numbers (a plain GET with no identifiers).
- Runs `claude doctor`, which can fetch your organization's managed settings.
- Downloads the Anthropic and OpenAI pricing pages when you pass `--pricing`, or
  when the embedded price table is over 45 days old or a promotional price in it
  has ended.

`/rdf:r-start` and `rdf doctor` run it offline.

## Where your data lives

All state RDF creates stays local to your machine:

- `~/.rdf/`: session logs, insights, lessons-learned, account names and the token cache
- `.rdf/` inside your projects: governance files, work output, memory
- `~/.claude/` (or equivalent): deployed adapter content

These files are yours. Deleting them removes everything RDF knows.

## Third-party AI runtimes

RDF is governance content executed *by* an AI runtime you choose (Claude
Code, Codex, Antigravity CLI, and Gemini CLI as a legacy tier). Your
prompts, code, and RDF's governance text
are processed by that runtime under its own privacy policy. For Claude
Code, see [Anthropic's privacy policy](https://www.anthropic.com/legal/privacy).
RDF does not add any data flow beyond what your chosen runtime already
does.

## Optional integrations

Some commands can talk to services **you** configure with **your**
credentials (e.g., GitHub via the `gh` CLI for issues and releases).
Those interactions are between you and that service, under its policy.
RDF never proxies, stores, or observes them remotely.

## Changes

Changes to this policy are made by commit to
[the RDF repository](https://github.com/rfxn/rdf); the git history is
the changelog.

## Contact

Questions: **proj@rfxn.com** · Security reports: see
[SECURITY.md](https://github.com/rfxn/rdf/blob/main/SECURITY.md)
