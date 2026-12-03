---
title: Finding out why
intro: Ask what was decided, what came from it, and what is still waiting, when old artefacts have left the tree.
---
myelin keeps only current intentions in the working tree. A finished plan
is deleted, a discovery note leaves once its decision is accepted, and an
ADR is revised in place. The record of everything else is the git
history, where each commit says which artefact it came from.

You can ask the agent questions about that history in plain language. It
uses the `history` skill to answer three kinds of question.

## "Have we already decided this?"

Ask, for example, *"Have we already ruled anything out about where ideas
are stored?"* The agent lists the decisions on that topic that are
already closed, each with its reason and the ADR or commit it comes
from. The agent asks this itself before drafting an ADR, so that a new
decision does not quietly reopen a settled one.

## "What came from this?"

Ask, for example, *"What was built from the releases ADR?"* The agent
follows the links in the history to list every plan, skill and change
that derives from it, directly or through others. This is what the agent
checks before changing a decision, so that nothing built on the old
version is left behind.

## "What is still waiting?"

When a decision changes, updating something built from it sometimes has
to wait for other work. The agent records each wait with the condition
that ends it. Ask *"Which deferrals are outstanding?"* and the agent
lists them, and says which are now due because their condition has been
met.

## Looking yourself

The same history is readable with plain git. These commands are a good
start:

```sh
git log --grep 'Derives-From: docs/adr/0005-releases.md'   # what derives from an ADR
git log --follow -p -- docs/adr/0005-releases.md           # how an ADR changed
git log --diff-filter=D --name-only -- plans/              # plans that were finished or dropped
```

The [trailers](../../docs/trailers/) page lists every link a commit can
record.
