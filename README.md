# myelin

A plugin of skills that front-load the human thinking effort at the earliest stages of a piece of work, and progressively automate the stages further to the right. Each stage produces an artefact more explicit than the one before it, so that work further right needs less judgement and can run on a cheaper model.

## Installing

```sh
tessl install mhclg-aaai/myelin
```

The plugin is private to the `aaai` organisation on tessl: it does not appear in the public registry, and every member of the organisation can install it.

How to use myelin, what each skill does and how its workflow runs are on the project site: https://communitiesuk.github.io/myelin/

### Install scope

<!-- generated: render-requirements.sh --part install-scope; do not hand-edit -->
**A stale global install silently wins.** Claude Code resolves same-named skills by a fixed precedence — personal (`~/.claude/skills`) outranks project (`.claude/skills`) — and a tessl install uses the same bare name (`tessl__<skill>`) in every scope. So a global install silently outranks a project install of the same skill, with no error: if you install myelin both globally and into a repository, the global copy wins, and a stale global copy keeps winning even after you update the repository's copy. A stale install left under an earlier workspace name, such as `communitiesuk/`, lingers and keeps shadowing until it is removed — removing the current install does not touch it, and an uninstall can leave the `~/.claude/skills/tessl__*` symlinks behind, dangling.

Until myelin distributes as a namespaced plugin, keep out of this trap: install in one scope, keep a global install current (`tessl install -g mhclg-aaai/myelin`), and remove any myelin install under an earlier workspace name.
<!-- end generated -->

## Requirements

<!-- generated: render-requirements.sh --part required; do not hand-edit -->
Before you run myelin in a repository, it needs:

- **git present.** git must be on PATH. The workflow's mechanics are a shell script that drives git directly. To set it up: install git, e.g. https://git-scm.com/downloads.
- **Bash present.** Bash must be available. The workflow's mechanics are a shell script. To set it up: install Bash via your system package manager.
- **host CLI present (where a remote exists).** A host CLI is needed wherever the repository has a remote (gh for GitHub). git-workflow lands work by opening and merging a pull request; without the host CLI the PR path is unavailable — the workflow pushes the branch and stops. To set it up: install the host CLI, e.g. https://cli.github.com.
- **resolvable trunk (where a remote exists).** git-workflow derives the branch it forks from — a local dev, a local develop, or whatever refs/remotes/origin/HEAD names — and never reads it from configuration. A repository where none of these resolves is treated as not set up, and the workflow stops rather than guess. Fix: `git remote set-head origin -a`.
<!-- end generated -->

One more requirement isn't in the manifest, because no script can check it:

- **A capable enough model, where a skill declares a floor.** A *model floor* is the least-capable model a skill is known to run reliably on; below it the skill's behaviour degrades and it can look broken when it is not. myelin's skills state any floor in their frontmatter. `git-workflow` states none: it was measured to work reliably on a small model, deepseek-v4.1-flash. There is no floor to meet today, but check a skill's frontmatter rather than assume.

You don't have to check the four manifest requirements yourself. Whenever a session starts, myelin checks the repository against them and reports anything missing. The `setup` skill runs the same check when you ask for it, and offers to fix what it can.

### Letting the agent land its own work

<!-- generated: render-requirements.sh --part opt-in; do not hand-edit -->
git-workflow lands most artefacts by merging their pull request, which needs a harness permission for the merge command. Without it the agent opens the pull request and stops, leaving the artefact waiting as an open PR — deliberate, not a failure. To let the agent land unattended, allow the merge command. This is a user decision: reported, never checked pass/fail and never set.

```
Bash(gh pr merge *)
```

Add the opt-in line to .claude/settings.json (checked in, for a repository that wants it) or .claude/settings.local.json (per clone).
<!-- end generated -->

Decision artefacts are exempt by design: an ADR, and any branch that revises or abandons one, is always left for a human to merge regardless of this permission.

## Opinions

myelin is opinionated about how work is done, so that the later, cheaper stages can run with less judgement. The commitments worth knowing up front:

- **Branch before any edit** — including markdown decision artefacts. Nothing is written on the trunk.
- **One branch per artefact**, where an artefact is what one skill produces in one invocation.
- **The fork point is derived, never configured** — `dev`, then `develop`, then `origin/HEAD`.
<!-- generated: render-requirements.sh --part desirable; do not hand-edit -->
- **host configured for merge commits only.** The host should be configured for merge commits only — no squash, no rebase, no fast-forward — so landed work preserves its commit structure. Fix: `gh api -X PATCH repos/{owner}/{repo} -F allow_squash_merge=false -F allow_rebase_merge=false`.
<!-- end generated -->
- **Pull request by default where a remote exists.** The agent lands its own work; an ADR, and any branch that revises or abandons one, is left for a human to merge.
- **A worktree for every artefact branch.** Each branch gets its own gitignored worktree at `.worktrees/<branch>`; your own checkout stays on the trunk and is not worked in, so parallel sessions never fight over it.
- **Seeds live in a store you own** — an org file, a `seeds.md`, issues tagged on your host, or several at once — found through an optional one-line pointer in `AGENTS.md`/`CLAUDE.md`. Agents read that store to start a conversation; they never write into your private one.

These are decisions with reasons behind them; the reasoning lives in `docs/adr/`.

## How this repo records its own work

myelin is developed using myelin, so the artefacts its skills produce are also how this repo is built.

- `docs/adr/` — architectural decisions about the plugin itself.
- `docs/discovery/` — discovery notes still waiting on a decision.
- `plans/` — implementation plans, present only while their work is intended.

**`dev` is the trunk and `main` holds only releases.** Every artefact branch forks from `dev` and lands there by pull request. A release fast-forwards `main` to a commit on `dev`, tags it `v<version>`, and publishes that version to the registry; the release notes are derived from the merges since the previous tag and live on the tag and the host's release page, not in the tree. See `docs/adr/0005-releases.md`.

**Developing myelin's own skills — avoid loading a stale copy of yourself.** A tessl install is a snapshot of the *published* version, not a view of this tree, and personal scope outranks project scope — so an agent working in this repo will load a stale global install instead of your edits, with no error. (This repo has no in-repo install by default, so resolution falls straight back to the personal scope.) Before developing a skill here: ensure **no global myelin install exists** (so nothing shadows the repo), then install from the local checkout with `tessl install --watch-local`, which reinstalls as you edit. With no personal copy to outrank it, the local one is what the agent loads. See `docs/discovery/0004-skill-freshness-and-distribution.md`.

**The working tree holds the current intention and nothing else.** There are no superseded ADRs, no archive folder and no completed plans: an ADR is revised in place, and a plan is deleted when its work is done. Git history is the record, and commits carry trailers (`Derives-From`, `Revises`, `Clarifies`, `Origin`, `Completes`, `Abandons`, `Consumed-By`, and the verdicts a revision or abandonment of an ADR records against each downstream: `Reconciles`, `Confirms`, `Defers`) so the relationships between artefacts stay recoverable. So an empty `plans/` means no work is in flight, not that nothing has happened — the `history` skill, `git log --follow -p` and `git log --grep` are the retrieval path. See `docs/adr/0004-where-does-history-live.md`.

### Working on myelin itself

This repository loads its own skills from `dev`, so agents working on
myelin use what has been merged, not the last release:

- `tessl.json` installs them from GitHub (`communitiesuk/myelin`, the
  default branch) in managed mode, so the installed copy is gitignored.
- A Claude Code `SessionStart` hook runs
  `.claude/hooks/refresh-myelin.sh`, which reinstalls the latest `dev`
  and leaves the tree clean. Run it by hand to refresh mid-session; a
  skill picks up the change the next time it is invoked, so refresh
  between tasks.
- Don't also install `mhclg-aaai/myelin` here or globally: both use
  the same `tessl__<skill>` names and collide.
- Don't use `tessl install file:.` in this repository: it copies the
  whole repository, ignored files included, and fails on a second
  install.

## Status

Early stage, expect change.
