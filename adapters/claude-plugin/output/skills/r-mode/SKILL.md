---
name: r-mode
description: >
  Switch the operational mode: what you are doing in this project until you
---

Switch the operational mode: what you are doing in this project until you
switch again.

## Usage

/rdf:r-mode [name]          Switch to the named mode
/rdf:r-mode                 Show current mode and available modes

## Available Modes

| Mode | Description | When to Use |
|------|-------------|-------------|
| `development` | *Default TDD workflow* | Standard feature work, bug fixes, refactoring |
| `security` | *Security assessment* | Threat modeling, vuln analysis, hardening |
| `performance` | *Performance audit* | Profiling, optimization, bottleneck analysis |
| `migration` | *Version/platform/data migration* | Upgrades, platform moves, data transforms |
| `refactoring` | *Behavior preservation* | Large restructuring, code movement, API changes |
| `debugging` | *Hypothesis-driven* | Bug hunts, incident response, root cause analysis |
| `documentation` | *Read-then-write* | README rewrites, API docs, man pages, guides |

**Aliases:** `security` -> `security-assessment`, `performance` -> `performance-audit`, `dev` -> `development`, `refactor` -> `refactoring`, `debug` -> `debugging`, `docs` -> `documentation`

## Behavior

With a mode name, run:

```bash
rdf mode <name>
```

It writes the mode's rules to `.rdf/governance/mode.md` and its name to the
`Mode:` line of `.rdf/governance/index.md`. `development` removes `mode.md`.
The plugin puts `rdf` on the PATH for you. In a source install, use the
checkout's `bin/rdf` if `rdf` isn't found. If it reports no governance, tell
the user to run `/rdf:r-init` first.

Then read `.rdf/governance/mode.md`, follow it for the rest of this session,
and confirm the switch as a blockquote callout:

```
> **Mode switched**
> `development` -> `security`
>
> - **Methodology:** threat-model-first assessment
> - **Gate overrides:** QA and review on every phase; security findings are *blocking*
> - **Reviewer focus:** input validation, auth boundaries, secret handling
```

   The callout includes:
   - **Before/after** shown as inline code with arrow
   - **Methodology** -- 1-line overview of the mode's approach
   - **Gate overrides** -- what changes from default (italic for emphasis)
   - **Reviewer focus** -- which review passes are elevated

When invoked without arguments, run `rdf mode`, display the result with a bold
label and inline code value, then show the Available Modes table (see above):

```
**Current mode:** `development` *(default)*
```

## How the Mode Reaches Agents

Every governed agent reads `.rdf/governance/mode.md` when it exists. It adds to
the project's governance files and never edits them.

**Agents affected:**

| Agent | Mode Effect |
|-------|-------------|
| **Spec** (`/rdf:r-spec`) | *Research methodology and brainstorming focus change* |
| **Planner** | *Decomposition strategy and phase risk assessment change* |
| **Dispatcher** | *Quality gate overrides applied* |
| **Reviewer** | *Pass weighting and blocking thresholds change* |
| **QA** | *Additional verification requirements per mode* |
| **UAT** | *Scenario scope adjusted per mode* |
| **Engineer** | *Reads mode context for approach guidance* |

## Examples

```
/rdf:r-mode security        # Switch to security assessment mode
/rdf:r-mode performance     # Switch to performance audit mode
/rdf:r-mode migration       # Switch to migration planning mode
/rdf:r-mode dev             # Switch back to default development mode
/rdf:r-mode                 # Show current mode and available modes
```

## Constraints

- A mode lasts until you switch: it stays set in the project across sessions
- A mode changes only `mode.md` and the index `Mode:` line, never another
  governance file
- A mode adds checks or raises a finding's severity. It never removes a check
- Mode cannot be set to a name that `rdf mode list` doesn't show
