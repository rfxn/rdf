---
title: One Real Change
parent: Guides
nav_order: 7
description: "One real change followed through RDF, from spec to release: what the reviewer changed before any code was committed, what it caught after, and every source."
---

# One real change, start to finish
{: .no_toc }

Every fact here links to a public file or commit, so you can check it. The change shipped
in RDF 3.8.1 on September 24, 2026 (US Central).

1. TOC
{:toc}

## The problem

RDF gives each build agent a list of files it may touch, and a Git hook refuses commits
outside that list. In RDF's own repository the hook worked. In every other project it
[never ran](https://github.com/rfxn/rdf/blob/3.8.1/docs/specs/2026-09-24-worktree-scope-guard-design.md#1-problem-statement),
and no test covered that case.

## What happened at each stage

| Stage | What happened | Source |
|-------|---------------|--------|
| Spec | Review raised 6 must-fixes. Its simpler alternative replaced the first approach | [Spec](https://github.com/rfxn/rdf/blob/3.8.1/docs/specs/2026-09-24-worktree-scope-guard-design.md) · [`8cce78d`](https://github.com/rfxn/rdf/commit/8cce78d) |
| Plan | 3 phases. Review found 2 must-fixes and 1 should-fix, all resolved | [Plan](https://github.com/rfxn/rdf/blob/3.8.1/docs/plans/2026-09-24-worktree-scope-guard-plan.md) · [`c04dd5c`](https://github.com/rfxn/rdf/commit/c04dd5c) |
| Build | One commit per phase, from patches drafted with the plan. The suite grew from 423 tests to 443 | [`4fdc8bf`](https://github.com/rfxn/rdf/commit/4fdc8bf) · [`dad7868`](https://github.com/rfxn/rdf/commit/dad7868) · [`0fc2f0f`](https://github.com/rfxn/rdf/commit/0fc2f0f) |
| Review | 0 must-fixes and 1 should-fix: allowed files with quotes or accents in their names were refused | [`f296d55`](https://github.com/rfxn/rdf/commit/f296d55) |
| Review again | A name with a line break in it could slip through. Fixed, with a test that failed first | [`e357649`](https://github.com/rfxn/rdf/commit/e357649) |
| Ship | Version 3.8.1, with CI green on Linux and macOS | [Release](https://github.com/rfxn/rdf/releases/tag/3.8.1) · [CI run](https://github.com/rfxn/rdf/actions/runs/36092742663) |

## What the design review changed

The first design set the hook separately in each worktree. A sandbox test showed
that a new worktree could inherit another's setting. The reviewer suggested something
simpler: let Git switch the hook on by branch name. The spec records the answer in one word,
[Adopted](https://github.com/rfxn/rdf/blob/3.8.1/docs/specs/2026-09-24-worktree-scope-guard-design.md#13-challenge-round-1-resolution),
and three rounds of review came before the first code commit.

Another finding asked for proof that a real agent's commit would meet the hook. That test
showed that agents running in parallel worked
[outside the guard](https://github.com/rfxn/rdf/blob/3.8.1/docs/plans/2026-09-24-worktree-scope-guard-plan.md),
from an old copy of the code. [`02580c9`](https://github.com/rfxn/rdf/commit/02580c9) fixed
it in the same release.

## What this doesn't show

- The code was drafted in a scratch copy before the plan was written, so only the spec review came first
- The first draft of the design isn't in Git. The spec describes it
- There is no pull request and no saved QA report for this change

For a review in full, see [A full review, as written](example-review.md).
