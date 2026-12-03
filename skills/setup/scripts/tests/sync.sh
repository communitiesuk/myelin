#!/usr/bin/env bash
# The repository's generated blocks are in step with the manifest and the
# install-scope fragment. Sourced by run.sh after lib.sh.
#
# Contract: from the git toplevel of the current directory, run
# render-requirements.sh --check on README.md,
# site/content/docs/requirements.md and
# site/content/guides/getting-started.md; the test fails, carrying the
# script's message, when any block is stale. It is skipped, not failed,
# unless README.md exists at that toplevel and carries a generated
# marker: the tests may run from a packaged copy of the skill, with no
# such README beside them.

_sdir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
_top="$(git rev-parse --show-toplevel 2>/dev/null || true)"

if [ -n "$_top" ] && [ -f "$_top/README.md" ] \
   && grep -q '^<!-- generated: render-requirements\.sh --part ' "$_top/README.md"; then
  t "1. README, the requirements page and Getting started are in sync"
  _out="$(cd "$_top" && bash "$_sdir/render-requirements.sh" --check \
    README.md site/content/docs/requirements.md site/content/guides/getting-started.md 2>&1)" \
    || fail "generated blocks are stale; run render-requirements.sh --sync: $_out"
else
  printf 'SKIP sync.sh: no README.md with generated markers at the git toplevel\n' >&2
fi
