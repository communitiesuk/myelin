#!/usr/bin/env bash
# `render-requirements` — the README requirements render. Sourced by run.sh
# after lib.sh.
#
# Contract: one Markdown bullet per REQUIRED and DESIRABLE manifest item,
# carrying the item's fix command verbatim where it has one and its install
# guidance where it does not; the reported opt-in subsection with the exact
# line `Bash(gh pr merge *)`; and no git-workflow model-floor bullet. Then
# each --part, --sync on fixture files (rewrites stale blocks, leaves the
# text outside them byte-identical, idempotent) and --check (0 on a synced
# file; 1 on a stale block, unknown part, unpaired marker, missing file or
# markerless file).

# The render script and the manifest it reads, resolved from this test
# file's directory. render needs no git repo or sandbox — it only reads
# the manifest — so each test just runs it and inspects stdout.
_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RENDER="$_dir/render-requirements.sh"
RMANIFEST="$_dir/../manifest.json"

render() {
  OUT_STATUS=0
  OUT="$(bash "$RENDER" "$@" 2>"$TMP_ROOT/stderr")" || OUT_STATUS=$?
}

t "1. render succeeds and exits 0"
render
assert_eq 0 "$OUT_STATUS"

t "2. a bullet for every REQUIRED and DESIRABLE item, carrying its label"
render
assert_eq 0 "$OUT_STATUS"
while IFS= read -r label; do
  assert_contains "$OUT" "$label" "missing bullet for item labelled [$label]"
done < <(jq -r '(.required[], .desirable[]) | .label' "$RMANIFEST")

t "3. each item with a fix command renders that command verbatim"
render
assert_eq 0 "$OUT_STATUS"
while IFS= read -r cmd; do
  assert_contains "$OUT" "$cmd" "missing fix command [$cmd]"
done < <(jq -r '(.required[], .desirable[]) | select(.fix_command) | .fix_command' "$RMANIFEST")

t "4. the host-CLI item (guidance, no command) renders its install guidance"
render
assert_eq 0 "$OUT_STATUS"
assert_contains "$OUT" "install the host CLI, e.g. https://cli.github.com"

t "5. the reported subsection prints the exact opt-in line verbatim"
render
assert_eq 0 "$OUT_STATUS"
assert_contains "$OUT" "Bash(gh pr merge *)"
assert_contains "$OUT" "Letting the agent land its own work"

t "6. no git-workflow model-floor bullet is emitted"
render
assert_eq 0 "$OUT_STATUS"
assert_not_contains "$OUT" "model floor"
assert_not_contains "$OUT" "capable enough model"

# --- Parts, --sync and --check -------------------------------------------
# Fixture files are built under $TMP_ROOT. OPEN_<part> and CLOSE are the
# exact marker lines the script reads.
RFRAG="$_dir/../install-scope.md"
open_marker() { printf '<!-- generated: render-requirements.sh --part %s; do not hand-edit -->' "$1"; }
CLOSE='<!-- end generated -->'

# A fixture with a hand-written heading, a stale required block, prose
# between, a stale opt-in block and a trailing line.
stale_fixture() {
  {
    printf '# Title\n\nHand-written intro.\n\n'
    open_marker required; printf '\nold required text\n%s\n\n' "$CLOSE"
    printf 'Middle prose — with unicode.\n\n'
    open_marker opt-in; printf '\nold opt-in\nsecond old line\n%s\n' "$CLOSE"
    printf '\nTrailing line.\n'
  } > "$1"
}

# The text of FILE with every block's content removed, markers kept.
outside() { awk -v c="$CLOSE" '
  /^<!-- generated: render-requirements\.sh --part / { print; inb=1; next }
  $0 == c { inb=0 }
  !inb { print }' "$1"; }

# The content of the Nth block (1-based) of FILE.
block() { awk -v n="$2" -v c="$CLOSE" '
  /^<!-- generated: render-requirements\.sh --part / { k++; inb=(k==n); next }
  $0 == c { inb=0; next }
  inb { print }' "$1"; }

t "7. --part required prints the needs line then exactly the REQUIRED bullets"
render --part required
assert_eq 0 "$OUT_STATUS"
assert_eq "Before you run myelin in a repository, it needs:" "$(printf '%s\n' "$OUT" | head -1)"
assert_eq "" "$(printf '%s\n' "$OUT" | sed -n 2p)"
assert_eq "$(jq '.required | length' "$RMANIFEST")" "$(printf '%s\n' "$OUT" | grep -c '^- \*\*')"
assert_not_contains "$OUT" "## Requirements"
while IFS= read -r label; do
  assert_contains "$OUT" "**$label.**"
done < <(jq -r '.required[].label' "$RMANIFEST")
while IFS= read -r label; do
  assert_not_contains "$OUT" "**$label.**" "desirable item [$label] leaked into required"
done < <(jq -r '.desirable[].label' "$RMANIFEST")

t "8. --part desirable prints exactly the DESIRABLE bullets and nothing else"
render --part desirable
assert_eq 0 "$OUT_STATUS"
assert_eq "$(jq '.desirable | length' "$RMANIFEST")" "$(printf '%s\n' "$OUT" | wc -l | tr -d ' ')"
while IFS= read -r label; do
  assert_contains "$OUT" "**$label.**"
done < <(jq -r '.desirable[].label' "$RMANIFEST")
assert_not_contains "$OUT" "it needs:"

t "9. --part opt-in prints prose, fenced line and note, with no heading"
render --part opt-in
assert_eq 0 "$OUT_STATUS"
assert_eq "$(jq -r '.reported[0].prose' "$RMANIFEST")" "$(printf '%s\n' "$OUT" | head -1)"
assert_contains "$OUT" '```'"
Bash(gh pr merge *)
"'```'
assert_eq "$(jq -r '.reported[0].note' "$RMANIFEST")" "$(printf '%s\n' "$OUT" | tail -1)"
assert_not_contains "$OUT" "###"
assert_not_contains "$OUT" "Letting the agent land its own work"

t "10. --part install-scope prints the shared fragment verbatim"
render --part install-scope
assert_eq 0 "$OUT_STATUS"
assert_eq "$(cat "$RFRAG")" "$OUT"
assert_not_contains "$OUT" "majerr"
assert_not_contains "$OUT" "docs/discovery/"

t "11. --part with an unknown name exits 1 naming it"
render --part nonsense
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "nonsense"

t "12. no arguments still prints the whole section, model floor excluded"
render
assert_eq 0 "$OUT_STATUS"
assert_eq "## Requirements" "$(printf '%s\n' "$OUT" | head -1)"
assert_contains "$OUT" "### Letting the agent land its own work"
assert_not_contains "$OUT" "install-scope"

t "13. --sync rewrites stale blocks and leaves text outside them byte-identical"
f="$TMP_ROOT/sync.md"; stale_fixture "$f"
before_outside="$(outside "$f"; printf x)"
render --sync "$f"
assert_eq 0 "$OUT_STATUS"
assert_eq "$(bash "$RENDER" --part required)" "$(block "$f" 1)"
assert_eq "$(bash "$RENDER" --part opt-in)" "$(block "$f" 2)"
assert_eq "$before_outside" "$(outside "$f"; printf x)"
assert_not_contains "$(cat "$f")" "old required text"
cmp -s <(tail -c 15 "$f") <(printf 'Trailing line.\n') || fail "file tail changed"

t "14. --sync is idempotent"
f="$TMP_ROOT/idem.md"; stale_fixture "$f"
render --sync "$f"
cp "$f" "$TMP_ROOT/idem.first"
render --sync "$f"
assert_eq 0 "$OUT_STATUS"
cmp -s "$f" "$TMP_ROOT/idem.first" || fail "second --sync changed the file"

t "15. --check exits 0 on a synced file and changes nothing"
f="$TMP_ROOT/ok.md"; stale_fixture "$f"
bash "$RENDER" --sync "$f" >/dev/null 2>&1
cp "$f" "$TMP_ROOT/ok.copy"
render --check "$f"
assert_eq 0 "$OUT_STATUS"
cmp -s "$f" "$TMP_ROOT/ok.copy" || fail "--check changed a synced file"

t "16. --check exits 1 on a stale block, naming file and part, and changes nothing"
f="$TMP_ROOT/stale.md"; stale_fixture "$f"
cp "$f" "$TMP_ROOT/stale.copy"
render --check "$f"
assert_eq 1 "$OUT_STATUS"
err="$(cat "$TMP_ROOT/stderr")"
assert_contains "$err" "$f"
assert_contains "$err" "required"
assert_contains "$err" "opt-in"
cmp -s "$f" "$TMP_ROOT/stale.copy" || fail "--check changed a stale file"

t "17. --check exits 1 on an unknown part, naming file and part"
f="$TMP_ROOT/unknown.md"
{ printf 'x\n'; open_marker bogus; printf '\nstuff\n%s\n' "$CLOSE"; } > "$f"
render --check "$f"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$f"
assert_contains "$(cat "$TMP_ROOT/stderr")" "bogus"

t "18. --check exits 1 on an opener with no closer"
f="$TMP_ROOT/unpaired1.md"
{ printf 'x\n'; open_marker required; printf '\nstuff\n'; } > "$f"
render --check "$f"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$f"

t "19. --check exits 1 on a closer with no opener"
f="$TMP_ROOT/unpaired2.md"
printf 'x\n%s\n' "$CLOSE" > "$f"
render --check "$f"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$f"

t "20. --check exits 1 on an opener inside a block"
f="$TMP_ROOT/nested.md"
{ open_marker required; printf '\n'; open_marker desirable; printf '\n%s\n' "$CLOSE"; } > "$f"
render --check "$f"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$f"
assert_not_contains "$(cat "$TMP_ROOT/stderr")" "unknown argument"

t "21. --check exits 1 on a missing file, naming it"
render --check "$TMP_ROOT/does-not-exist.md"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "does-not-exist.md"

t "22. --check exits 1 on a file with no markers, naming it"
f="$TMP_ROOT/plain.md"; printf '# Nothing generated here\n' > "$f"
render --check "$f"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$f"

t "23. --check reports every bad file, not just the first"
good="$TMP_ROOT/g.md"; stale_fixture "$good"; bash "$RENDER" --sync "$good" >/dev/null 2>&1
bad1="$TMP_ROOT/b1.md"; stale_fixture "$bad1"
bad2="$TMP_ROOT/b2.md"; printf 'none\n' > "$bad2"
render --check "$bad1" "$good" "$bad2"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$bad1"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$bad2"

t "24. --sync refuses a broken file, leaving it unwritten"
f="$TMP_ROOT/broken.md"
{ printf 'x\n'; open_marker required; printf '\nstuff\n'; } > "$f"
cp "$f" "$TMP_ROOT/broken.copy"
render --sync "$f"
assert_eq 1 "$OUT_STATUS"
assert_contains "$(cat "$TMP_ROOT/stderr")" "$f"
assert_not_contains "$(cat "$TMP_ROOT/stderr")" "unknown argument"
cmp -s "$f" "$TMP_ROOT/broken.copy" || fail "--sync wrote a broken file"

t "25. --sync and --check with no files exit 1"
render --sync
assert_eq 1 "$OUT_STATUS"
assert_not_contains "$(cat "$TMP_ROOT/stderr")" "unknown argument"
render --check
assert_eq 1 "$OUT_STATUS"
assert_not_contains "$(cat "$TMP_ROOT/stderr")" "unknown argument"
