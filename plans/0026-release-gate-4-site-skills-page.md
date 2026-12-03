---
title: Release gate 4 checks the site's skills page
status: draft
adr: 0005
date: 2026-12-03
deferred_reason: null
---

# Release gate 4 checks the site's skills page

Implements `docs/adr/0005-releases.md`, as revised so gate 4 checks the
project site's skills page, and reads everything in the README and on
the site that the manifest does not carry, the model floor included.
Related: plan 0025 (from ADR 0007) slims the README and makes
`render-requirements.sh` generate the README sections and a site
requirements page. This plan owns only the release skill's gate 4.

## Steps

1. **Rewrite gate 4 in `.claude/skills/release/SKILL.md` (section 7).**
   Edit the body only; the description is unchanged. Section 7 becomes:

   - Mechanical half: the skills page's ``### `name` `` headings equal
     the packed skills, replacing the README ``N. **`name`**`` grep:

     ```sh
     diff <(grep -oE '^### `[^`]+`' site/content/docs/skills.md | sed 's/.*`\(.*\)`/\1/' | sort) \
          <(tar tzf <scratch>/myelin.tgz | grep -oE 'skills/[^/]+/' | sed 's#skills/##;s#/##' | sort -u)
     ```

     Must print nothing.
   - Regeneration: run `render-requirements.sh` and update every place
     in the README or on the site its output covers, replacing only the
     marked generated pieces and keeping their markers.
   - Read: replace the README-only read with one over `README.md` and
     `site/content/`, for every statement the manifest does not carry
     and the tree contradicts, fixed on the release branch. Name the
     model floor explicitly: compare each place it appears (today
     `README.md` and the "Model requirements" section of
     `site/content/docs/skills.md`) with each skill's `compatibility`
     frontmatter. A dated entry (`changes/`, `summaries/`) is judged as
     of its date.

   Verify: `git diff` touches only section 7 (and any cross-reference to
   it in the skill); `grep -nF '^[0-9]+\. \*\*' .claude/skills/release/SKILL.md`
   (the old README skills-list regex) prints nothing; with a pack from
   `tessl plugin pack --output <scratch>/myelin.tgz`, the new `diff`
   prints nothing; removing a heading from a scratch copy of the skills
   page (substituting its path in the `diff`) makes it print the missing
   skill. Commit the edit.

2. **Complete the plan.** One commit deletes
   `plans/0026-release-gate-4-site-skills-page.md`. Its body says what
   the plan produced. Trailers go in the one block with
   `Co-Authored-By`: `Completes: plans/0026-release-gate-4-site-skills-page.md`
   and `Reconciles: .claude/skills/release/SKILL.md` (gate 4 read the
   README's skills list and README-only prose).

   Verify before committing: `git diff --cached --stat` shows only
   the plan's deletion.

## Verification

- The gate-4 `diff` from step 1 prints nothing against a fresh pack.
- `git log -1 --format=%B` carries `Completes:` and one `Reconciles:`.
- A dry reading of `.claude/skills/release/SKILL.md` section 7 shows
  the three parts in order: mechanical, regenerate, read.
