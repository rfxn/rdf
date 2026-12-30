# Contributing to RDF

Thanks for your interest in RDF (rfxn Development Framework). Contributions
(bug fixes, portability hardening, new adapters, documentation) are welcome.
This guide covers the one thing that trips up first-time contributors: RDF has
a **canonical → generated** architecture, so *where* you edit matters.

## Where to make changes

RDF is tool-agnostic. Agent and command content is authored once as pure
markdown and deployed to each harness (Claude Code, Codex, Antigravity CLI, …) by a
generator. Each canonical command becomes one `skills/<name>/SKILL.md` file
per adapter (Claude Code, Claude plugin, Agent Skills). There are two kinds
of source:

| You want to change… | Edit here | Then run |
|---------------------|-----------|----------|
| An agent, command, or reference doc | `canonical/` (markdown, no tool frontmatter) | `bin/rdf generate claude-code` |
| Framework tooling (CLI, libs, state helpers) | `bin/`, `lib/`, `state/` directly | n/a |
| Tests | `tests/*.bats` | `make -C tests test` |
| Docs | `README.md`, `docs/*.md` | `bin/rdf doctor` |

**Never edit generated output** (`~/.claude/skills/`, `~/.claude/agents/`,
`adapters/*/output/`). It is overwritten on every `rdf generate`. If you
change anything under `canonical/`, run `bin/rdf generate claude-code` in
the same change so the deployed tree and your source stay in sync;
`bin/rdf doctor` must report zero FAIL before you open a PR.

## Shell standards

RDF ships shell that must run on a wide OS matrix, so portability is a
first-class concern (see PR #1 for a model portability fix):

- Shebang `#!/usr/bin/env bash`; `set -euo pipefail` in every script
- Target bash 3.2 (macOS system bash) and 4.1 (CentOS 6); avoid `${var,,}`,
  `mapfile -d`, `declare -n`, `declare -A` for global state, `readlink -f`
- Use `command <coreutil>` (e.g. `command cp`, `command rm`) for PATH-portable
  resolution across pre- and post-usr-merge distros, never bare or hardcoded
  `/usr/bin/` paths
- Under `set -e`, bash 3.2 exits on a failing `command <x>` even inside `if`,
  `||` or `&&`; when you handle that failure, run it in a subshell:
  `( command mv "$a" "$b" ) || …`. `$(command …)` and pipelines are already safe
- Double-quote all variables in command context; `command -v` for discovery
- Any `2>/dev/null` or `|| true` needs an inline comment on the same line
  explaining why the error is safe to ignore

## Testing

```bash
make -C tests test        # full BATS suite
bash -n <changed.sh>      # syntax
shellcheck <changed.sh>   # lint
bin/rdf doctor            # zero FAIL required
```

Every behavior change needs a regression test. Portability changes should add a
case that exercises the non-GNU / older-bash path (see `tests/portability.bats`).

## Documentation

The README is the landing page, so put detail on a site page. A test holds it under
650 words, with no paragraph over 40 words and no bullet over 30. Another holds it to
`level-3` of the [documentation standard](reference/documentation-standard.md).
`docs/` builds the [docs site](https://rfxn.github.io/rdf/) with Jekyll and the
just-the-docs theme:

- Give every page `title`, `description` and a `parent` or `nav_order` in its front
  matter. The `description` becomes its search snippet
- Link between pages with relative `.md` paths, which work on GitHub and on the site
- Add new commands to `docs/commands.md`; `rdf doctor` fails until you do
- Edit figures in `assets/src/`, then run `bash assets/src/build.sh`. It writes the light
  and dark files in `assets/` and the copies the site uses. The `.txt` files are captured
  terminal output: run the command again instead of editing them
- After changing `social-preview.svg`, open it in a browser at 1280×640, save it as
  `assets/social-preview.png` and `docs/assets/social-preview.png`, and upload it by hand
  in the repository settings

## Commit and PR process

1. Fork `rfxn/rdf`, branch from `main` (`fix/<slug>` or `feat/<slug>`).
2. Commit style: free-form descriptive subject, body lines tagged `[New]`,
   `[Change]`, `[Fix]`, `[Remove]`. No AI-assistant attribution lines.
3. Update `CHANGELOG` and `CHANGELOG.RELEASE` for any code-changing commit.
4. Open a PR against `rfxn/rdf:main`. CI (`.github/workflows/ci.yml`) runs:
   - Lint (ubuntu): `bash -n`, `shellcheck -S error --exclude=SC1090,SC1091` over the sources and `tests/*.bats`
   - Doctor (ubuntu): `rdf generate claude-code`, `rdf doctor --scope content-drift`
   - Plugin (ubuntu): `rdf generate claude-plugin`, `claude plugin validate . --json` (strict except the expected root CLAUDE.md warning), `claude plugin validate adapters/claude-plugin/output/skills --strict`
   - Tests (ubuntu + macOS, incl. a bash 3.2 smoke on macOS): `make -C tests test`

Questions or larger proposals: open an issue first so we can align on approach.

## License

By contributing you agree that your contributions are licensed under the
GNU GPL v2, consistent with the rest of the project.
