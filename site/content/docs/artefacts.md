---
title: Artefacts and their lifecycle
intro: Where each kind of artefact lives, how it is named, and how it enters and leaves the tree.
---
The working tree holds the current intention and nothing else. There is
no archive folder, no superseded ADR and no finished plan. When an
artefact is done with, it leaves the tree, and git history keeps the
record (see [Trailers](../trailers/)).

## Discovery notes

- **Location:** `docs/discovery/NNNN-<slug>.md`.
- **Numbering:** one more than the highest number ever added under
  `docs/discovery/`, taken from git history, because notes leave the
  tree and counting the folder would repeat numbers.
- **Enters** from a conversation that did not reach a decision, a seed
  developed with a person present, source material, or an experiment.
- **Leaves** when the ADRs it informed are accepted, by a commit that
  names what it informed. A note that informs nothing is abandoned.

Source material brought in for discovery lives in
`docs/discovery/sources/` and leaves in the same way, once the last note
drawing on it is done.

## ADRs

- **Location:** `docs/adr/NNNN-<slug>.md`, numbered by counting the
  folder, since ADRs stay in the tree.
- **Frontmatter:** `title` (the question the ADR answers) and `date`.
  There is no status field.
- **Proposed** while it is on its own branch and pull request.
  **Accepted** once it is on the trunk, which happens only when a person
  merges it.
- **Changed** in place, on a branch that revises it. That branch is also
  merged by a person.
- **Reversed** by deleting it, on a branch that a person merges.

## Plans

- **Location:** `plans/NNNN-<slug>.md`. Every plan derives from an ADR.
- **Status:** `draft`, `in-progress`, or `deferred` with a
  `deferred_reason`. The status changes in the same commit as the work
  that makes it true.
- **Finished** by deleting the file in the last commit of the last step.
  Completion is not a status.
- **Abandoned** by deleting the file, with a commit saying why.

## Seeds

A seed is an idea not yet developed enough for discovery. Seeds live in a
store the project owns, named in a one-line pointer in `AGENTS.md` or
`CLAUDE.md`. myelin itself keeps its shared seeds as GitHub issues tagged
`seed`. Agents read a project's seeds to start a conversation, and never
write into a person's private store.

## The pointer to the next skill

Every ADR and plan carries a short directive near the top naming the
skill the next agent should use: an ADR points to `plans`, and each plan
step points to `test-first-workflow` or `skill-forge`. This keeps the
work moving correctly when a new agent picks it up.
