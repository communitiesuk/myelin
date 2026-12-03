---
title: The skills
intro: What each of myelin's eight skills does, and when the agent loads it.
---
The agent loads a skill when a task matches the skill's trigger, which is
written in the skill's description. Four skills are the stages of a piece
of work, from left to right. Four cut across them.

## The stages

### `facilitated-discovery`

A guided conversation that helps a person work out what they want before
they commit to a decision. It ends either by handing over to `adr` and
`plans`, or with a discovery note in `docs/discovery/` that records the
thinking so far.

**Loads when** someone wants to think something through but has not yet
decided. **Skipped when** the decision is already clear.

### `adr`

Writes an architecture decision record: what was decided and why, as
lasting reference. The title is the question the ADR answers. Each draft
is reviewed by a separate agent, in rounds, before a person is asked to
accept it; a person accepts it by merging its pull request.

**Loads when** a decision, specification or design record is being
started, before any planning.

### `plans`

Turns an accepted ADR into an ordered list of steps in `plans/`, each
with how it will be checked. Every plan derives from an ADR. Plans are
reviewed the same way ADRs are.

**Loads when** a decision is about to be carried out.

### `test-first-workflow`

The required way to write or change code: docstrings first, then failing
tests, then the code. The tests are the contract.

**Loads when** a task writes or modifies executable code. **Skipped for**
configuration, documentation and reading.

## Across the stages

### `skill-forge`

The required way to write a new skill: its description and trigger
first, then a failing evaluation scenario, then the skill's body. The
evaluation scenario is the contract.

**Loads when** a task adds a new skill. **Skipped for** edits to an
existing skill.

### `git-workflow`

Where work happens and how it lands. Every artefact gets its own branch
and working copy, and lands through a pull request as a merge commit, so
its commits and their links survive. See [Git workflow](../git-workflow/).

**Loads** before the first edit of any file in a git repository.

### `history`

Answers questions from git history, since finished and replaced
artefacts leave the tree: which options on a topic are already closed,
what derives from a given artefact, and which deferred updates are due.
See the guide [Finding out why](../../guides/finding-out-why/).

**Loads** before drafting or reviewing an ADR, or planning a change to
one.

### `setup`

Checks a repository against myelin's requirements and, with consent,
fixes what it can. The same check runs, without fixing anything, at the
start of every session.

**Loads when** asked to check or fix myelin's setup.

## Model requirements

Some skills may state a *model floor*: the least capable model they are
known to run reliably on. A skill states any floor in its frontmatter.
`git-workflow` states none; it was measured to work on a small model.
