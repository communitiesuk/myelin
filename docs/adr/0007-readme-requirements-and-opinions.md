---
title: What must the README tell a new user before they rely on myelin?
date: 2026-09-28
---

# What must the README tell a new user before they rely on myelin?

> **Directive for the implementer**: when implementing this ADR, invoke the `plans` skill to produce the corresponding plan artifact. Do not begin implementation without a plan.

## Context

The first external users arrived at a divisional away day in the week
of 2026-09-28. The README had grown past a skills outline but still
left a new user to discover myelin's operating contract by hitting it.

The gap is not the skill descriptions. It is that the things a user
*must* have set up, and the things myelin is *opinionated* about, are
implicit in the ADRs and in `git-workflow`'s frontmatter, and a user
does not read those before running the plugin. The incident that
prompted this: a `git-workflow land` merged cleanly only because
`gh pr merge` was allowed in this repo's `.claude/settings.local.json`.
A new user has neither `gh` installed nor that permission, so the skill
correctly stops at `land` and reports rather than merging — but nothing
tells them beforehand that this is a prerequisite, and one of them is a
*decision they must make*, not a fact myelin can assert for them.

The project site (PR #227) now carries guides and docs adapted from
the README, so the two hold hand-written copies of the same material
that can drift. Only the manifest-generated sections cannot. The site's
Getting started guide holds a hand-written requirements passage, and
the site's Coming next tab already overlaps the README's Roadmap.

Runtime verification of these assumptions is ADR 0013's decision. This
ADR answers only what the README and site state, in prose.

## Decision

The site is the source of truth for anything about using myelin. The
README is minimal, to cut duplication while keeping friction low for a
user who has seen only the README. It states myelin's operating
contract in prose, up front, as sections a reader meets before running
anything. The requirements and opinions are declared in a
machine-readable manifest, their single source of truth, and the
README sections and a site requirements page are both generated from it
(`render-requirements.sh`) — save the model floor, which `git-workflow`
owns and the release-time README read still services (see
Consequences). Runtime verification is ADR 0013's job.

### What the README keeps

- A short description of what myelin is, the install command and a
  link to the site.
- The generated requirements, `gh pr merge` permission and opinions
  sections, below.
- The install-scope warning (below).
- The notes for people working on myelin itself (not moved to a
  `CONTRIBUTING.md`).
- A one-line Status caveat ("Early stage, expect change").

Everything else leaves the README for the site: Skills, Using myelin,
Working in a worktree, and the Roadmap (the site's Coming next and the
seed issues cover it).

### The install-scope warning is generated into both places

A stale global install silently outranks a project install of the same
skill. The warning appears in the README and on the site, because we do
not know where a user will see it and a link may not be enough. It is
generated from one source into both, never hand-written twice. That
source is a shared fragment, not the manifest, so the manifest keeps
only checkable requirements and not advice.

### The site's requirements page

`render-requirements.sh` also generates a requirements page on the
site from the same manifest, and Getting started links to it instead of
carrying its own hand-written passage.

### Requirements — stated plainly, as an explicit section

- **`git` and Bash.**
- **The host CLI (`gh` for GitHub) wherever a repo has a remote.** The
  pull-request path needs it; without it `git-workflow` pushes and
  stops.
- **`origin/HEAD` set (or a local `dev`/`develop`).** The fork point is
  derived from these; a repo where none resolves is "not set up" and
  the workflow stops. State the one-command fix,
  `git remote set-head origin -a`.
- **The model floor `git-workflow` declares** — with the term itself
  explained in plain language, not left as jargon a new reader must
  already know: the least-capable model a skill is known to run
  reliably on, below which its behaviour degrades. State whatever the
  skill's `compatibility` frontmatter currently lands on rather than
  let a weak-model user conclude the skill is broken. As of
  2026-09-28 that is *no floor* (measured on deepseek-v4.1-flash); the
  README follows the frontmatter if it moves.

### The `gh pr merge` permission is stated as a deliberate choice, with the opt-in

This is the one item that is a *user decision*, not a fact, so it is
called out distinctly from the requirements list. The README explains
that, absent a harness permission for the merge command, the auto-mode
classifier refuses the merge and the artefact waits as an open PR —
that this is deliberate — and gives the exact opt-in line
(`Bash(gh pr merge *)` in `.claude/settings.json` for a repo, or
`.claude/settings.local.json` per clone).

### Opinions — surfaced, not buried in the ADRs

An explicit section states what myelin is opinionated about, so a user
meets it before it surprises them:

- Branch before *any* edit, markdown decision artefacts included.
- One branch per artefact; an artefact is what one skill produces in
  one invocation.
- The fork point is derived (`dev` → `develop` → `origin/HEAD`), never
  configured.
- Merge commits only: no squash, no rebase, no fast-forward; myelin
  recommends disabling the squash/rebase buttons at the repo level.
- PR by default where a remote exists; decision branches are landed
  by a human (ADR 0003), everything else the agent lands itself.
- Every artefact branch gets its own worktree; `.worktrees/` is
  gitignored.
- Seeds live in a *user-owned* store, located by an optional one-line
  pointer in `AGENTS.md`/`CLAUDE.md`; agents *read* it and never write
  a human's private one (ADR 0006). This convention was deferred from
  plan 0006 to be documented here.

## Alternatives considered

- **Verify at runtime instead of stating in prose** — a `SessionStart`
  hook or a `myelin doctor` command that checks the requirements and
  fails loudly. Not rejected on its merits; deferred — now decided in
  ADR 0013. It is
  harness-shaped and wanted its own discovery. Prose shipped first.
- **Leave requirements and opinions implicit in the ADRs and
  frontmatter, linking out from the README.** The status quo. Rejected:
  it is exactly what produced the `gh pr merge` surprise. A user does
  not read `git-workflow`'s frontmatter or ADR 0003 before running the
  plugin, and "surface, don't bury" is the whole point of this item.
- **The README as the main copy, or both copies kept by hand** — and,
  earlier, the README carrying enough usage to drive the workflow end to
  end (a "Usage beyond install" section). Reversed: the site now holds
  that material, and two hand-written copies drift, which `site-update`
  catches only when a branch changes behaviour.
- **Leave the site's requirements hand-written**, relying on
  `site-update` to catch drift. Rejected: the page is generated from the
  manifest.
- **Only a link to the install-scope warning in the README**, or a short
  hand-written warning there with the full text on the site. Rejected: a
  link may not be seen, and one generated source avoids a second copy.
- **List the permission alongside the factual requirements.** Rejected:
  it is a decision the user must make, not a box to tick, and flattening
  it into the requirements list loses that it is deliberate and how to
  opt in.

## Consequences

- The requirements and opinions the manifest carries are regenerated
  at release from that manifest — their single source of truth
  (ADR 0013) — not hand-maintained prose. The model floor, owned by
  `git-workflow`'s frontmatter, stays outside the manifest and remains
  a coupling point serviced by the `release` skill's README read
  (ADR 0005) — an agent read fired every release that fixes any
  statement the tree contradicts on the release branch.
- The README no longer lists the skills, so ADR 0005's gate 4 (the
  README names exactly the skills in the package) needs its own
  revision. The generated sections now also feed the site, so the
  release regeneration covers both.
- Prose does not enforce. A user can still ignore it and hit the wall
  the `gh pr merge` incident describes; closing that is the init-check
  decision's job, and its absence is felt until it lands. This ADR
  narrows the surprise to a user who skipped the README, not one who
  read it.
- The seed convention from ADR 0006 is documented in the opinions
  section, discharging plan 0006's dropped README step.

## References

- `docs/adr/0003-git-workflow.md` — the source of most of the contract:
  the derived fork point, branch-before-edit, one-branch-per-artefact,
  merge-commits-only, the PR-by-default path, the human-lands-decisions
  rule, and the stop at `land` that the `gh pr merge` permission opts
  out of.
- `docs/adr/0004-where-does-history-live.md` — the tree-is-current and
  trailer conventions the README already states and that the opinions
  section keeps consistent with.
- `docs/adr/0005-releases.md` — gate 4, the documentation gate that
  reads the README, and the model-floor / release-gate pin the
  requirements section reflects.
- `docs/adr/0006-where-do-captured-ideas-live.md` — the user-owned seed
  store and read-not-write rule the opinions section documents, deferred
  here from plan 0006.
- `skills/git-workflow/SKILL.md` — the `compatibility` frontmatter that
  is the source of record for the model floor the README restates.
- `docs/adr/0013-requirements-declared-and-verified.md` — the runtime
  verification of these same requirements, and the machine-readable
  manifest that is now their single source of truth, from which these
  README sections are regenerated.
