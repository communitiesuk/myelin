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

   - Mechanical half: the skills page's `### \`name\`` headings equal
     the packed skills, replacing the README `N. **\`name\`**` grep:

     ```sh
     diff <(grep -oE '^### `[^`]+`' site/content/docs/skills.md | sed 's/.*`\(.*\)`/\1/' | sort) \
          <(tar tzf <scratch>/myelin.tgz | grep -oE 'skills/[^/]+/' | sed 's#skills/##;s#/##' | sort -u)
     ```

     Must print nothing.
   - Regeneration: keep the `render-requirements.sh` instruction for the
     README's manifest-owned pieces, and say that once plan 0025 lands
     the step runs whatever 0025 produces (the README sections and the
     site requirements page) and updates each place it generates.
   - Read: replace the README-only read with one over `README.md` and
     `site/content/`, for every statement the manifest does not carry
     and the tree contradicts, fixed on the release branch. Name the
     model floor explicitly: compare each place it appears (today
     `README.md` and the "Model requirements" section of
     `site/content/docs/skills.md`) with each skill's `compatibility`
     frontmatter.

   Verify: `git diff` touches only section 7 (and any cross-reference to
   it in the skill); no `README.md` skills-list grep remains
   (`grep -n 'README' .claude/skills/release/SKILL.md` shows only the
   regeneration and read instructions); with a pack from
   `tessl plugin pack --output <scratch>/myelin.tgz`, the new `diff`
   prints nothing on the current tree (checked in planning: it does);
   removing a heading from a scratch copy of the skills page makes it
   print the missing skill. Commit the edit.

2. **Record the verdicts and complete the plan.** One commit deletes
   `plans/0026-release-gate-4-site-skills-page.md`. Its body says what
   the plan produced and gives each downstream's verdict against the
   revision. Trailers go in the one block with `Co-Authored-By`:
   `Completes: plans/0026-release-gate-4-site-skills-page.md`,
   `Reconciles:` for the reconciled file, and `Confirms:` for each of
   the rest.

   Reconciled by step 1:
   - `.claude/skills/release/SKILL.md` — gate 4 read the README's skills
     list and README-only prose.

   Confirmed unaffected:
   - `README.md` — the revision changes no README text. Its skills list
     is slimmed, and its generated sections regenerated, by plan 0025
     (ADR 0007, 0013); the gate now only reads it.
   - `.tessl-plugin/plugin.json` — carries version and hook, nothing
     about gate 4.
   - `tessl.json`, `.claude/hooks/refresh-myelin.sh`,
     `.claude/settings.json`, `.agents/skills/.gitignore`,
     `.claude/skills/.gitignore`, `.cursor/skills/.gitignore`,
     `.tessl/.gitignore` — dev-install and refresh machinery; none
     mentions documentation checks.
   - `docs/discovery/0004-skill-freshness-and-distribution.md` — cites
     ADR 0005 only for the marketplace restructure, which gate 4 does
     not touch.
   - `evals/plans-0/criteria.json`, `evals/plans-0/setup.sh`,
     `evals/history-0/criteria.json`, `evals/history-0/task.md`,
     `evals/history-1/criteria.json`, `evals/history-1/task.md`,
     `evals/setup-0/criteria.json`, `evals/setup-0/task.md` — their
     "ADR 0005" and `README.md` are fixture content of fictional
     repositories, not this repository's ADR or README.

   Verify before committing: `git grep -n -i 'gate 4' -- <each
   confirmed file>` prints nothing, and `git show --stat HEAD` shows
   only the plan's deletion.

## Verification

- `grep -c '^### `' site/content/docs/skills.md` equals
  `ls skills | wc -l`.
- The gate-4 `diff` from step 1 prints nothing against a fresh pack.
- `git log -1 --format=%B` carries `Completes:`, one `Reconciles:` and
  a `Confirms:` for each confirmed file above, with no unaccounted
  deferral remaining.
- A dry reading of `.claude/skills/release/SKILL.md` section 7 shows
  the three parts in order: mechanical, regenerate, read.
