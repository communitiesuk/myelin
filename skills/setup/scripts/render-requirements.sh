#!/usr/bin/env bash
# render-requirements — emit the manifest-owned Markdown for the README
# Requirements section, render it in named parts, and keep the generated
# blocks of Markdown files in step with it.
#
# It reads skills/setup/manifest.json and the shared install-scope
# fragment skills/setup/install-scope.md (both resolved relative to this
# script's own directory, so it runs correctly when invoked as
# ${TESSL_PLUGIN_DIR}/skills/setup/scripts/render-requirements.sh). With
# no arguments, and with --part, it prints Markdown and writes nothing;
# --check reads files and writes nothing; only --sync writes, and only
# the files it is given.
#
# Usage:
#   bash render-requirements.sh                print the whole Requirements
#                                              section to stdout
#   bash render-requirements.sh --part NAME    print one part to stdout
#   bash render-requirements.sh --sync FILE... rewrite each file's
#                                              generated blocks in place
#   bash render-requirements.sh --check FILE...
#                                              report stale blocks; change
#                                              nothing
#   bash render-requirements.sh --help
#
# Behaviour
#   Each REQUIRED and DESIRABLE manifest item becomes one Markdown bullet:
#   its label in bold, then its prose, then its fix — the item's
#   fix_command where it carries one (rendered verbatim in backticks),
#   otherwise its fix_guidance. The reported item is rendered as the
#   "Letting the agent land its own work" subsection, printing its opt-in
#   line verbatim (`Bash(gh pr merge *)`) in a fenced block and its note.
#   With no arguments the output is the whole section: a "## Requirements"
#   heading, the required bullets, the desirable bullets and that
#   subsection.
#
#   Parts (--part NAME), each printed with no heading:
#     required       the "Before you run myelin in a repository, it
#                    needs:" line, a blank line, then the REQUIRED bullets
#     desirable      the DESIRABLE bullets
#     opt-in         the reported item's prose, its opt-in line in a
#                    fenced block, and its note
#     install-scope  the shared install-scope fragment, verbatim; it is
#                    advice, not a requirement, so the manifest does not
#                    hold it (ADR 0007)
#
#   Generated blocks. In a Markdown file a block opens with the line
#     <!-- generated: render-requirements.sh --part NAME; do not hand-edit -->
#   and closes with the line
#     <!-- end generated -->
#   Everything between the two lines is the part's output and nothing
#   else. A file may hold any number of blocks; blocks do not nest.
#
#   --sync FILE... replaces what lies between each pair of markers with
#   the named part's output, leaving every byte outside the blocks
#   untouched; running it twice changes nothing the second time. A file
#   with a problem (see --check) is reported and left unwritten.
#
#   --check FILE... changes nothing. It exits 1, naming the file and the
#   part, when any block's content differs from the part's output, and
#   naming the file when a block names an unknown part, a marker is
#   unpaired (an opener with no closer, a closer with no opener, or an
#   opener inside a block), the file is missing, or the file has no
#   markers. Every file is checked before it exits.
#
#   The git-workflow model floor is NOT rendered: it is owned by that
#   skill's compatibility frontmatter and serviced by the release-time
#   README read (ADR 0013, ADR 0005 gate 4), not by the manifest. This
#   script emits only what the manifest and the fragment own.
#
# Exit codes
#   0  on success; for --check, every block in every file is current
#   1  the manifest or fragment could not be found, an argument or part
#      name is unknown, a --sync or --check FILE list is empty, or a
#      --sync or --check FILE failed as described above
#
# Depends on jq.

set -u

_src="${BASH_SOURCE[0]}"
_dir="${_src%/*}"
[ "$_dir" = "$_src" ] && _dir="."
MANIFEST="$_dir/../manifest.json"
FRAGMENT="$_dir/../install-scope.md"
OPEN_PREFIX='<!-- generated: render-requirements.sh --part '
OPEN_SUFFIX='; do not hand-edit -->'
CLOSE_MARKER='<!-- end generated -->'

usage() { sed -n '2,/^$/p' "$_src" 2>/dev/null | sed 's/^# \{0,1\}//'; }
err() { printf 'render-requirements: %s\n' "$*" >&2; }

# Emit the items of manifest group $1 (required|desirable) as Markdown
# bullets: label in bold, then prose, then the fix — the fix_command in
# backticks where the item carries one, otherwise the fix_guidance.
emit_bullets() {
  jq -r --arg g "$1" '
    .[$g][] |
    "- **" + .label + ".** " + .prose +
    ( if (.fix_command // "") != "" then " Fix: `" + .fix_command + "`."
      elif (.fix_guidance // "") != "" then " To set it up: " + .fix_guidance + "."
      else "" end )
  ' "$MANIFEST"
}

# Emit the reported opt-in item's body: its prose, then its opt-in line
# verbatim in a fenced block, then its note. The line is printed, never
# checked and never set.
emit_opt_in() {
  local prose line note
  prose="$(jq -r '.reported[0].prose' "$MANIFEST")"
  line="$(jq -r '.reported[0].opt_in_line' "$MANIFEST")"
  note="$(jq -r '.reported[0].note' "$MANIFEST")"
  printf '%s\n\n' "$prose"
  printf '```\n%s\n```\n\n' "$line"
  printf '%s\n' "$note"
}

# Emit the reported item as the "Letting the agent land its own work"
# subsection: a heading above the opt-in body.
emit_reported() {
  printf '### Letting the agent land its own work\n\n'
  emit_opt_in
}

# True when $1 names a known part.
known_part() {
  case "$1" in required|desirable|opt-in|install-scope) return 0 ;; *) return 1 ;; esac
}

# Emit part $1 (a known part name) to stdout, with no heading.
emit_part() {
  case "$1" in
    required)
      printf 'Before you run myelin in a repository, it needs:\n\n'
      emit_bullets required ;;
    desirable) emit_bullets desirable ;;
    opt-in) emit_opt_in ;;
    install-scope) printf '%s\n' "$(cat "$FRAGMENT")" ;;
  esac
}

# Render FILE ($1) with every generated block replaced by its part's
# output, writing the result to $2. Each block whose current content
# differs from the part is named on stderr as stale when $3 is "check".
# Returns 0 when the file is well formed and (for check) current, 1 on
# a stale block (check only), 2 when the file is missing, has no
# markers, names an unknown part or has an unpaired marker. Messages
# name the file and, where there is one, the part.
render_file() {
  local file="$1" out="$2" mode="$3"
  local line name="" inblock=0 n=0 lineno=0 status=0 current="" expected

  if [ ! -f "$file" ]; then err "$file: file not found"; return 2; fi
  : > "$out"
  while IFS= read -r line || [ -n "$line" ]; do
    lineno=$((lineno + 1))
    case "$line" in
      "$OPEN_PREFIX"*"$OPEN_SUFFIX")
        if [ "$inblock" -eq 1 ]; then
          err "$file: line $lineno: opener inside the '$name' block (unpaired marker)"
          return 2
        fi
        name="${line#"$OPEN_PREFIX"}"; name="${name%"$OPEN_SUFFIX"}"
        if ! known_part "$name"; then
          err "$file: line $lineno: unknown part '$name'"
          return 2
        fi
        inblock=1; n=$((n + 1)); current=""
        printf '%s\n' "$line" >> "$out"
        ;;
      "$CLOSE_MARKER")
        if [ "$inblock" -eq 0 ]; then
          err "$file: line $lineno: closing marker with no opener (unpaired marker)"
          return 2
        fi
        expected="$(emit_part "$name")"$'\n'
        if [ "$current" != "$expected" ]; then
          [ "$mode" = check ] && { err "$file: block '$name' is stale"; status=1; }
        fi
        printf '%s' "$expected" >> "$out"
        printf '%s\n' "$line" >> "$out"
        inblock=0
        ;;
      *)
        if [ "$inblock" -eq 1 ]; then
          current="$current$line"$'\n'
        else
          printf '%s\n' "$line" >> "$out"
        fi
        ;;
    esac
  done < "$file"

  if [ "$inblock" -eq 1 ]; then
    err "$file: the '$name' block has no closing marker (unpaired marker)"
    return 2
  fi
  if [ "$n" -eq 0 ]; then err "$file: no generated markers"; return 2; fi

  # Keep a missing final newline missing, so text outside the blocks is
  # byte-identical.
  if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then
    local tmp="$out.nl"
    head -c "$(($(wc -c < "$out") - 1))" "$out" > "$tmp" && mv "$tmp" "$out"
  fi
  return "$status"
}

# Sync or check (mode $1) each FILE in the remaining arguments. Every
# file is processed; returns 1 when any failed.
run_files() {
  local mode="$1"; shift
  if [ "$#" -eq 0 ]; then err "--$mode needs at least one FILE"; return 1; fi
  local f rc failed=0 tmp
  tmp="$(mktemp)"
  for f in "$@"; do
    rc=0
    render_file "$f" "$tmp" "$mode" || rc=$?
    if [ "$rc" -ne 0 ]; then failed=1; continue; fi
    if [ "$mode" = sync ] && ! cmp -s "$tmp" "$f"; then
      cat "$tmp" > "$f"
    fi
  done
  rm -f "$tmp" "$tmp.nl"
  return "$failed"
}

main() {
  local mode=whole part=""
  case "${1:-}" in
    -h|--help) usage; return 0 ;;
    "") ;;
    --part)
      mode=part; part="${2:-}"
      if ! known_part "$part"; then err "unknown part: '$part' (one of required, desirable, opt-in, install-scope)"; return 1; fi
      if [ "$#" -gt 2 ]; then err "unexpected argument after --part $part: $3"; return 1; fi
      ;;
    --sync|--check) mode="${1#--}" ;;
    *) err "unknown argument: $1"; return 1 ;;
  esac

  if [ ! -f "$MANIFEST" ]; then
    err "manifest not found at $MANIFEST"
    return 1
  fi
  if [ ! -f "$FRAGMENT" ] && [ "$mode" != whole ]; then
    err "install-scope fragment not found at $FRAGMENT"
    return 1
  fi

  case "$mode" in
    part) emit_part "$part"; return 0 ;;
    sync|check) shift; run_files "$mode" "$@"; return ;;
  esac

  printf '## Requirements\n\n'
  printf 'Before you run myelin in a repository, it needs:\n\n'
  emit_bullets required

  printf '\nAnd it works best when:\n\n'
  emit_bullets desirable

  printf '\n'
  emit_reported
  return 0
}

main "$@"
