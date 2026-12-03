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

<!-- generated: render-requirements.sh --part install-scope; do not hand-edit -->
**A stale global install silently wins.** Claude Code resolves same-named skills by a fixed precedence — personal (`~/.claude/skills`) outranks project (`.claude/skills`) — and a tessl install uses the same bare name (`tessl__<skill>`) in every scope. So a global install silently outranks a project install of the same skill, with no error: if you install myelin both globally and into a repository, the global copy wins, and a stale global copy keeps winning even after you update the repository's copy. A stale install left under an earlier workspace name, such as `communitiesuk/`, lingers and keeps shadowing until it is removed — removing the current install does not touch it, and an uninstall can leave the `~/.claude/skills/tessl__*` symlinks behind, dangling.

Until myelin distributes as a namespaced plugin, keep out of this trap: install in one scope, keep a global install current (`tessl install -g mhclg-aaai/myelin`), and remove any myelin install under an earlier workspace name.
<!-- end generated -->

## 2. Check the repository is ready

myelin needs `git`, Bash, the host's command-line tool (`gh` for GitHub)
where the repository has a remote, and a trunk it can find. The
[requirements](../../docs/requirements/) page lists each one and how to
fix it, and what myelin recommends of the host.

You do not have to check these yourself. Whenever a session starts,
myelin checks the repository and reports anything missing. To run the
same check on demand, and have the agent offer fixes, ask it to
"check myelin's setup": that loads the `setup` skill. It changes nothing
without your consent.

## 3. Decide whether the agent may land its own work

myelin lands most work by merging its pull request, which needs your
agent's permission to run the merge command. Without it, the work waits
for you to merge it. The [requirements](../../docs/requirements/#letting-the-agent-land-its-own-work)
page gives the line to allow and where to put it.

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
