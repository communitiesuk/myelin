---
title: Git workflow
intro: How the agent branches, where it works, and how each kind of work lands.
---
The `git-workflow` skill governs where work happens and how it lands. Its
mechanics are a shell script that ships with the skill; the agent runs it
at two moments and makes only the judgements a model has to make. The
reasons are in `docs/adr/0003-git-workflow.md`.

## Rules

- **Branch before any edit**, including Markdown artefacts. Nothing is
  written directly on the trunk.
- **One branch per artefact.** An artefact is what one skill produces in
  one invocation: one discovery note, one ADR, one plan, one code change
  or one skill. Work no skill governs still gets its own branch.
- **Bookkeeping rides along.** A change that is true only because of
  other work (an updated index, say) goes on that work's branch. A change
  that would be needed anyway is work, and gets a branch of its own.
- **The trunk is found, not configured:** a local `dev`, else a local
  `develop`, else the branch `origin/HEAD` names. If none exists, the
  workflow stops rather than guess.
- **Branch names come from the artefact:** `adr-0003-git-workflow` for
  `docs/adr/0003-git-workflow.md`, `plan-…`, `discovery-…`, `skill-…`,
  `code-…`, or `chore-<slug>` for work no skill governs.

## The two moments

**Before the first edit**, the agent runs `begin` with the artefact's
path. It brings the local trunk up to date, creates the branch and a
working copy at `.worktrees/<branch>`, and the agent works only there.

**When the artefact is complete**, the agent runs `land` from that
working copy. Where the repository has a remote, `land` pushes the
branch and opens a pull request. If the trunk requires status checks, it
waits for them. Then:

| Outcome | What happens |
| --- | --- |
| Most work | merged as a merge commit with two parents, and the working copy removed |
| An ADR, or a branch that revises or abandons one | left open for a person to merge: merging is accepting |
| The agent lacks permission to merge | left open for a person to merge |
| A small in-place correction that changes no decision | sent straight to the trunk |

Where there is no remote, `land` merges locally instead.

## Why merge commits

Squash and rebase merges rewrite or flatten a branch's commits. myelin
records how artefacts relate in the commits themselves, so it needs them
to reach the trunk unchanged. The `setup` skill checks that the host
allows merge commits only, and offers to set it.
