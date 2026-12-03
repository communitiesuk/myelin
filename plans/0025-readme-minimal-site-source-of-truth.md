---
title: Make the README minimal and the site the source of truth
status: draft
adr: 0007
date: 2026-12-03
deferred_reason: null
---

# Make the README minimal and the site the source of truth

Implements `docs/adr/0007-readme-requirements-and-opinions.md`. Related: plan 0026 (ADR 0005's gate 4) owns `.claude/skills/release/SKILL.md`; this plan does not touch it.

**Dependency on plan 0026.** Once Step 3 lands, the README has no skills list, so release gate 4's current `diff` of it against the package fails, and its by-hand regeneration of README pieces no longer matches. Do not cut a release between this plan's landing and plan 0026's. Plan 0026's gate should call `render-requirements.sh --sync` (Step 1) on the README and the site pages.

## Steps

### Step 1. Teach `render-requirements.sh` to render parts, sync and check

> **Directive for the implementer**: this step will write or modify executable code. Load the `test-first-workflow` skill before writing the code (docstrings → failing tests → code).

Files: `skills/setup/scripts/render-requirements.sh`, `skills/setup/scripts/tests/render.sh`, new `skills/setup/install-scope.md`.

1. Write `skills/setup/install-scope.md`: the install-scope warning as body text with no heading, neutral to README and site (from the README's current "Install scope" section, without its `docs/discovery/` path or "below"). It is the shared fragment; the manifest does not hold it (ADR 0007).
2. Docstring first: extend the script's header for `--part NAME` (`required` = the "Before you run myelin..." line plus the REQUIRED bullets; `desirable` = the DESIRABLE bullets; `opt-in` = the reported prose, fenced line and note, no heading; `install-scope` = the fragment), `--sync FILE...` and `--check FILE...`. With no arguments the output is unchanged.
3. A file's generated block opens with `<!-- generated: render-requirements.sh --part NAME; do not hand-edit -->` and closes with `<!-- end generated -->`. `--sync` replaces what lies between each pair with the part's output. `--check` changes nothing and exits 1, naming file and part, when any block differs, a part is unknown or a marker is unpaired.
4. Failing tests first, in `tests/render.sh`, on fixture files under `$TMP_ROOT`: each part's output; `--sync` rewrites a stale block and leaves text outside blocks byte-identical; `--sync` is idempotent; `--check` exits 0 on a synced file and 1 on a stale one, an unknown part and an unpaired marker. Existing tests 1-6 stay green, including that no model floor is emitted.
5. Implement until `bash skills/setup/scripts/tests/run.sh` prints `N tests, 0 failed`.
6. Commit.

### Step 2. Add the site's requirements page and trim Getting started

Files: new `site/content/guides/requirements.md`; `site/content/guides/getting-started.md`.

1. Create `requirements.md` with frontmatter (`title: Requirements`, an `intro:`), then marked blocks for `required`, `desirable` and `opt-in`, each under a hand-written heading, then a hand-written "The model floor" section: the term in plain language (the least-capable model a skill is known to run reliably on, below which its behaviour degrades) and the floor as `skills/git-workflow/SKILL.md`'s `compatibility` frontmatter now states it (none; measured on deepseek-v4.1-flash). Fill the blocks with `render-requirements.sh --sync`.
2. In `getting-started.md`, replace step 1's install-scope paragraph with an `install-scope` block, and the hand-written requirements list in step 2 and the `gh pr merge` passage in step 3 with a short link to `../requirements/`. Keep the sentence that decisions (ADR pull requests) are always left for a person to merge, and step 2's note that the session-start check and the `setup` skill verify these. Keep step 3's heading.
3. `--sync` and `--check` both the new page and Getting started; `--check` exits 0.
4. Commit.

### Step 3. Cut the README to what ADR 0007 keeps

File: `README.md`.

1. Check each section leaving has a home on the site: Skills (`docs/skills.md`), Using myelin (`guides/from-idea-to-change.md`), Working in a worktree (Getting started's "Where the agent works"), Roadmap (Coming next, which reads the `seed` issues; run `gh issue list --label seed` and confirm each roadmap direction has one, listing any that has none in the commit body, without filing it here). Add to the site only what is missing, and only if the ADR's "keeps" list cannot hold it.
2. Rewrite the README as: the description; `## Installing` (the install command, one line on the private plugin, and a link to the site); the install-scope block under its heading; `## Requirements` (the `required` block, the hand-written model-floor passage matching the site page's, and the `setup` hook sentence); the `opt-in` block under "Letting the agent land its own work" with the decisions-exempt sentence; `## Opinions` (the hand-written bullets and the `desirable` block, unchanged otherwise); `## How this repo records its own work` whole and unchanged, including "Working on myelin itself"; `## Status` as one line ("Early stage, expect change."). Delete Skills, Using myelin, Working in a worktree and Roadmap.
3. Replace the old `<!-- Generated from ... -->` markers with the Step 1 markers, then run `--sync`.
4. `render-requirements.sh --check README.md` exits 0; `grep -nE '^## (Skills|Using myelin|Roadmap)|^### Working in a worktree' README.md` prints nothing; the README's links resolve.
5. Commit.

### Step 4. Guard against drift in the test suite

> **Directive for the implementer**: this step will write or modify executable code. Load the `test-first-workflow` skill before writing the code (docstrings → failing tests → code).

File: new `skills/setup/scripts/tests/sync.sh`.

1. A test that runs `render-requirements.sh --check` on the repository's `README.md`, `site/content/guides/requirements.md` and `site/content/guides/getting-started.md`, and fails with the script's message if any block is stale. Skip, not fail, when those files are absent (the tests may run from a packaged copy). Write it failing first by hand-editing a block, then restore it.
2. `bash skills/setup/scripts/tests/run.sh` passes. Commit.

### Step 5. Build the site and align the rest of it

1. Build: `SITE_OFFLINE=1 bash "$SKILL_DIR/core/build.sh" . <scratch>/out` using the `site-setup` skill, and confirm `public/guides/requirements/` exists and Getting started links to it. Markers must not render as visible text.
2. Load `site-update`: bring `docs/skills.md`, `docs/git-workflow.md` and the guides in line with this change, editing only what it contradicts.
3. Load `site-writing`: write the per-PR entry under `site/content/changes/`, which the site check requires.
4. Commit.

### Step 6. Account for ADR 0007's deferrals (ADR 0012)

Plan 0025 derives from ADR 0007, so its landing discharges the five deferrals naming it. One commit, empty if Steps 1-5 left no edit to the confirmed paths, records the verdicts:

- `Reconciles: README.md` (Step 3 reconciles it).
- `Confirms: skills/git-workflow/SKILL.md` (it names a README only to forbid deriving the trunk from one; its `compatibility` frontmatter is the model floor's source and is unchanged).
- `Confirms: skills/git-workflow/references/RULES.md` (the same prohibition only).
- `Confirms: skills/git-workflow/scripts/git-workflow.sh` (it reads no README).
- `Confirms: skills/plans/SKILL.md` (it states nothing about the README or requirements).

Before writing it, re-run `grep -n -i readme` on those four files; if one now needs an edit, edit it in this plan's branch and record `Reconciles:` for it instead. The body says in sentences which are reconciled and which are unaffected, and ends with the trailers in the last paragraph with `Co-Authored-By`.

### Step 7. Complete the plan

Delete this file in the final commit on the implementation branch. Body: what the plan produced (the part, sync and check modes; the shared install-scope fragment; the site requirements page; the minimal README). Trailer: `Completes: plans/0025-readme-minimal-site-source-of-truth.md`.

## Verification

- `bash skills/setup/scripts/tests/run.sh` reports `0 failed`.
- `bash skills/setup/scripts/render-requirements.sh --check README.md site/content/guides/requirements.md site/content/guides/getting-started.md` exits 0.
- `bash skills/setup/scripts/render-requirements.sh` with no arguments still prints the Requirements section it printed before.
- The site builds offline; `/guides/requirements/` renders the requirements, opt-in line `Bash(gh pr merge *)` and model floor, and Getting started links to it.
- `grep -c '^## ' README.md` shows only: Installing, Requirements, Opinions, How this repo records its own work, Status.
- `git log -1 --format=%B <step 6 commit>` carries one `Reconciles` and four `Confirms` trailers.

## Progress notes
