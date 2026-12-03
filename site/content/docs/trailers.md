---
title: Trailers
intro: The commit trailers that record how artefacts relate, so the history can be queried.
---
Because finished artefacts leave the tree, the links between them live in
git history, as *trailers*: `Key: value` lines in the last paragraph of a
commit message. Exactly one commit records each link, and links are never
rewritten. The reasons are in `docs/adr/0004-where-does-history-live.md`.

A value is a path in the repository unless the table says otherwise. A
commit that revises, clarifies, abandons or deletes something also says
why, in sentences, in its body.

| Trailer | Carried by the commit that | Value |
| --- | --- | --- |
| `Derives-From:` | starts an artefact made from another (the first commit on its branch) | the upstream artefact; one trailer per direct upstream |
| `Origin:` | starts an artefact with nothing upstream in the repository | where it came from, in words (a conversation, a seed) or as `<owner>/<repo>@<rev>[:<path>]` |
| `Revises:` | changes what an accepted ADR decides | the ADR |
| `Clarifies:` | edits an artefact in place without changing any decision or behaviour (any edit, for a discovery note) | the artefact |
| `Consumed-By:` | removes a discovery note or source material that has been used | what it informed; one per artefact |
| `Completes:` | deletes a finished plan | the plan |
| `Abandons:` | deletes an artefact whose work or decision is dropped | the artefact |
| `Reconciles:` | updates something built from a changed decision to match it | the updated artefact |
| `Confirms:` | checks something built from a changed decision and finds it still right | the checked artefact |
| `Defers:` | puts off updating something built from a changed decision until other work lands | the artefact, and the condition that ends the wait |

The last three are *verdicts*. A branch that revises or abandons an ADR
gives one for everything still in the tree that derives from that ADR.
On a revision, anything left without a verdict is deferred automatically
until a plan derives from the revised ADR.

## Example

```text
Add the plan for releases

Co-Authored-By: …
Derives-From: docs/adr/0005-releases.md
```

The `history` skill reads these trailers to answer questions; see the
guide [Finding out why](../../guides/finding-out-why/).
