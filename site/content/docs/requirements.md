---
title: Requirements
intro: What a repository needs before myelin runs in it, what myelin recommends, the one permission you decide on, and the model floor.
---
The requirements below are generated from the manifest the session-start
check reads, so this page and the check cannot disagree. You do not have
to check them yourself: whenever a session starts, myelin checks the
repository and reports anything missing, and the `setup` skill runs the
same check on demand and offers to fix what it can.

## What myelin needs

<!-- generated: render-requirements.sh --part required; do not hand-edit -->
Before you run myelin in a repository, it needs:

- **git present.** git must be on PATH. The workflow's mechanics are a shell script that drives git directly. To set it up: install git, e.g. https://git-scm.com/downloads.
- **Bash present.** Bash must be available. The workflow's mechanics are a shell script. To set it up: install Bash via your system package manager.
- **host CLI present (where a remote exists).** A host CLI is needed wherever the repository has a remote (gh for GitHub). git-workflow lands work by opening and merging a pull request; without the host CLI the PR path is unavailable — the workflow pushes the branch and stops. To set it up: install the host CLI, e.g. https://cli.github.com.
- **resolvable trunk (where a remote exists).** git-workflow derives the branch it forks from — a local dev, a local develop, or whatever refs/remotes/origin/HEAD names — and never reads it from configuration. A repository where none of these resolves is treated as not set up, and the workflow stops rather than guess. Fix: `git remote set-head origin -a`.
<!-- end generated -->

## What myelin recommends

<!-- generated: render-requirements.sh --part desirable; do not hand-edit -->
- **host configured for merge commits only.** The host should be configured for merge commits only — no squash, no rebase, no fast-forward — so landed work preserves its commit structure. Fix: `gh api -X PATCH repos/{owner}/{repo} -F allow_squash_merge=false -F allow_rebase_merge=false`.
<!-- end generated -->

## Letting the agent land its own work

<!-- generated: render-requirements.sh --part opt-in; do not hand-edit -->
git-workflow lands most artefacts by merging their pull request, which needs a harness permission for the merge command. Without it the agent opens the pull request and stops, leaving the artefact waiting as an open PR — deliberate, not a failure. To let the agent land unattended, allow the merge command. This is a user decision: reported, never checked pass/fail and never set.

```
Bash(gh pr merge *)
```

Add the opt-in line to .claude/settings.json (checked in, for a repository that wants it) or .claude/settings.local.json (per clone).
<!-- end generated -->

Decisions are exempt either way: an ADR, and any branch that revises or
abandons one, is always left for a person to merge, because merging it is
how a decision is accepted.

## The model floor

A skill's *model floor* is the least-capable model it is known to run
reliably on. Below the floor its behaviour degrades, and it can look
broken when it is not. A skill states any floor in its frontmatter, and
no script can check it, so it is not in the manifest.

`git-workflow` states no floor: it was measured to work reliably on a
small model, deepseek-v4.1-flash. There is no floor to meet today, but
check a skill's frontmatter rather than assume.
