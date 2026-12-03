---
title: Getting started
intro: Install myelin, check your repository is ready, and decide how much the agent may land on its own.
---
myelin is a set of skills for an AI coding agent. You install it into a
project, and the agent loads each skill when a task matches it. You do
not call the skills yourself.

## 1. Install the plugin

myelin installs with [tessl](https://tessl.io):

```sh
tessl install mhclg-aaai/myelin
```

The plugin is private to the `aaai` organisation on tessl, so it does not
appear in the public registry. Every member of the organisation can
install it.

**Install in one place only.** The agent picks a personal (global)
install over a project install of the same skill, without warning. If
you install myelin both globally and into a repository, the global copy
wins, and an out-of-date global copy keeps winning after you update the
project. Either install into each project, or install globally and keep
that copy current with `tessl install -g mhclg-aaai/myelin`.

## 2. Check the repository is ready

myelin needs:

- **git** and **Bash**, because the branching and landing steps are a
  shell script that drives git;
- the **host's command-line tool** where the repository has a remote
  (`gh` for GitHub), so the agent can open and merge pull requests;
- a **trunk it can find**: a local `dev` branch, else a local `develop`,
  else whatever `origin/HEAD` points to. If none of these exists, run
  `git remote set-head origin -a`.

You do not have to check these yourself. Whenever a session starts,
myelin checks the repository and reports anything missing. To run the
same check on demand, and have the agent offer fixes, ask it to
"check myelin's setup": that loads the `setup` skill. It changes nothing
without your consent.

The check also recommends that the host allows **merge commits only**
(no squash or rebase merges), so that landed work keeps its individual
commits and the history the other skills read from them.

## 3. Decide whether the agent may land its own work

myelin lands most work by merging its pull request. That needs your
agent's permission to run the merge command. Without it, the agent opens
the pull request and stops, and the work waits for you to merge it. This
is deliberate, not a failure.

To let the agent land work unattended, allow this command in
`.claude/settings.json` (shared with everyone who uses the repository)
or `.claude/settings.local.json` (your clone only):

```
Bash(gh pr merge *)
```

Decisions are exempt either way. A pull request that adds, revises or
abandons an architecture decision record (ADR) is always left for a
person to merge, because merging it is how a decision is accepted.

## 4. Start some work

Describe what you want in plain language. If you are still working out
what you want, say so, and the agent will start a guided conversation.
If the decision is already clear, ask it to record the decision. The
next guide, [From an idea to a change](../from-idea-to-change/), walks
through a piece of work from start to finish.

## Where the agent works

The agent never edits your own checkout. Each piece of work gets its own
branch and a working copy at `.worktrees/<branch>` inside the repository,
which git ignores. Your checkout stays on the trunk, so several sessions
can run at once without getting in each other's way. To see a change,
read its pull request, or ask the agent to open the file. The working
copy is removed when the branch merges.
