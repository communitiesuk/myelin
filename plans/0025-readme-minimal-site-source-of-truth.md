---
title: Make the README minimal and the site the source of truth
status: in-progress
adr: 0007
date: 2026-12-03
deferred_reason: null
---

# Make the README minimal and the site the source of truth

Implements `docs/adr/0007-readme-requirements-and-opinions.md`. Related: plan 0026 (ADR 0005's gate 4); this plan edits one sentence of `.claude/skills/release/SKILL.md` (Step 5).

## Steps

### Step 1. Teach `render-requirements.sh` to render parts, sync and check

> **Directive for the implementer**: this step will write or modify executable code. Load the `test-first-workflow` skill before writing the code (docstrings → failing tests → code).

Files: `skills/setup/scripts/render-requirements.sh`, `skills/setup/scripts/tests/render.sh`, new `skills/setup/install-scope.md`.

1. Write `skills/setup/install-scope.md`: the install-scope warning as body text with no heading, neutral to README and site and correct for any user (from the README's current "Install scope" section, without its `docs/discovery/` path or "below"; the old-workspace-name clause names no handle: "an earlier workspace name, such as `communitiesuk/`", with no myelin-dev-only exception). It is the shared fragment; the manifest does not hold it (ADR 0007).
2. Before editing, save the script's no-argument output to scratch. Docstring first: extend the script's header for `--part NAME` (`required` = the "Before you run myelin..." line plus the REQUIRED bullets; `desirable` = the DESIRABLE bullets; `opt-in` = the reported prose, fenced line and note, no heading; `install-scope` = the fragment), `--sync FILE...` and `--check FILE...`. With no arguments the output is unchanged.
3. A file's generated block opens with `<!-- generated: render-requirements.sh --part NAME; do not hand-edit -->` and closes with `<!-- end generated -->`. `--sync` replaces what lies between each pair with the part's output. `--check` changes nothing and exits 1, naming file and part, when any block differs, a part is unknown, a marker is unpaired, the target is missing or it has no markers.
4. Failing tests first, in `tests/render.sh`, on fixture files under `$TMP_ROOT`: each part's output; `--sync` rewrites a stale block and leaves text outside blocks byte-identical; `--sync` is idempotent; `--check` exits 0 on a synced file and 1 on a stale one, an unknown part, an unpaired marker, a missing file and a markerless file. Existing tests 1-6 stay green, including that no model floor is emitted.
5. Implement until `bash skills/setup/scripts/tests/run.sh` prints `N tests, 0 failed`.
6. Commit, the plan's first implementation commit: it also sets `status: in-progress` in this file, with the trailer `Derives-From: plans/0025-readme-minimal-site-source-of-truth.md` in the last paragraph with `Co-Authored-By`.

### Step 2. Add the site's requirements page and trim Getting started

Files: new `site/content/docs/requirements.md` (reference, beside `docs/skills.md`); `site/content/guides/getting-started.md`.

1. Create `requirements.md` with frontmatter (`title: Requirements`, an `intro:`), then marked blocks for `required`, `desirable` and `opt-in`, each under a hand-written heading, then a hand-written "The model floor" section: the term in plain language (the least-capable model a skill is known to run reliably on, below which its behaviour degrades) and the floor as `skills/git-workflow/SKILL.md`'s `compatibility` frontmatter now states it (none; measured on deepseek-v4.1-flash). Fill the blocks with `render-requirements.sh --sync`.
2. In `getting-started.md`, replace step 1's install-scope paragraph with an `install-scope` block (the warning stays in the install step), and the hand-written requirements list in step 2, the merge-commits paragraph that follows it and the `gh pr merge` passage in step 3 with a short link to `../../docs/requirements/`. Keep the sentence that decisions (ADR pull requests) are always left for a person to merge, and step 2's note that the session-start check and the `setup` skill verify these. Keep step 3's heading.
3. `--sync` and `--check` both the new page and Getting started; `--check` exits 0.
4. Commit.

### Step 3. Cut the README to what ADR 0007 keeps

File: `README.md`.

1. Check each section leaving has a home on the site: Skills (`docs/skills.md`), Using myelin (`guides/from-idea-to-change.md`), Working in a worktree (Getting started's "Where the agent works"), Roadmap (Coming next, which lists the project's open issues; run `gh issue list --label seed` and confirm each roadmap direction has a `seed` issue; for each that has none, file one, one `gh issue create` per call with the body in a visible file, and name it in the commit body; each new seed's body carries a `## Site summary`, so Coming next shows more than a bare title). Add to the site only what is missing, and only if the ADR's "keeps" list cannot hold it.
2. Rewrite the README as: the description; `## Installing` (the install command, kept with its line on the private plugin, and a link to the site, https://communitiesuk.github.io/myelin/); a short `### Install scope` heading above the `install-scope` block; `## Requirements` (the `required` block, the hand-written model-floor passage matching the site page's, and the `setup` hook sentence); the `opt-in` block under `### Letting the agent land its own work` (under `## Requirements`) with the decisions-exempt sentence; `## Opinions` (the hand-written bullets and the `desirable` block, unchanged otherwise); `## How this repo records its own work` whole, including "Working on myelin itself", unchanged except that "the artefacts above" may change; `## Status` as one line ("Early stage, expect change."). Delete Skills, Using myelin, Working in a worktree and Roadmap.
3. Replace the old `<!-- Generated from ... -->` markers with the Step 1 markers, then run `--sync`.
4. `render-requirements.sh --check README.md` exits 0; `grep '^## ' README.md` prints exactly Installing, Requirements, Opinions, How this repo records its own work, Status; `grep -n '^### Working in a worktree' README.md` prints nothing; the links to the site (https://communitiesuk.github.io/myelin/) and the `docs/` paths exist.
5. Commit, with the trailer `Reconciles: README.md` (ADR 0012) in the last paragraph with `Co-Authored-By`.

### Step 4. Guard against drift in the test suite

> **Directive for the implementer**: this step will write or modify executable code. Load the `test-first-workflow` skill before writing the code (docstrings → failing tests → code).

File: new `skills/setup/scripts/tests/sync.sh`.

1. A test that locates the files from the git toplevel of the current directory and runs `render-requirements.sh --check` on `README.md`, `site/content/docs/requirements.md` and `site/content/guides/getting-started.md`, failing with the script's message if any block is stale. Skip, not fail, unless `README.md` exists there and carries a generated marker (the tests may run from a packaged copy). Write it failing first by hand-editing a block, then restore it.
2. `bash skills/setup/scripts/tests/run.sh` passes. Commit.

### Step 5. Build the site and align the rest of it

1. Build with `gh` authenticated (`SITE_OFFLINE=1` does not stop the issues lookup): `bash "$SKILL_DIR/core/build.sh" . <scratch>/out` using the `site-setup` skill, and confirm `<scratch>/out/public/docs/requirements/` exists and Getting started links to it. Markers must not render as visible text.
2. Load `site-update`: bring `docs/skills.md`, `docs/git-workflow.md` and the guides in line with this change, editing only what it contradicts. Reduce the "Model requirements" section of `docs/skills.md` to a link to the requirements page, so the site states the floor once. In release gate 4 of `.claude/skills/release/SKILL.md` (section 7), change the sentence naming where the floor appears "today" from `README.md` and that section to `README.md` and `site/content/docs/requirements.md`.
3. Load `site-writing`: write the per-PR entry under `site/content/changes/`, which the site check requires, plus the weekly summary under `site/content/summaries/` if the check reports one due.
4. Commit.

### Step 6. Complete the plan

Delete this file in the final commit on the implementation branch. Body: what the plan produced (the part, sync and check modes; the shared install-scope fragment; the site requirements page; the minimal README). Trailer: `Completes: plans/0025-readme-minimal-site-source-of-truth.md`.

## Verification

- `bash skills/setup/scripts/tests/run.sh` reports `0 failed`.
- `bash skills/setup/scripts/render-requirements.sh --check README.md site/content/docs/requirements.md site/content/guides/getting-started.md` exits 0.
- `bash skills/setup/scripts/render-requirements.sh` with no arguments prints output identical to the scratch copy saved in Step 1 (`diff` shows nothing).
- The site builds (with `gh` authenticated); `/docs/requirements/` renders the requirements, opt-in line `Bash(gh pr merge *)` and model floor, and Getting started links to it.
- `grep '^## ' README.md` shows only: Installing, Requirements, Opinions, How this repo records its own work, Status.
- `grep -rn majerr` over the `install-scope` fragment, `README.md` and `site/content/guides/getting-started.md` prints nothing.
- The README step's commit carries `Reconciles: README.md`.
