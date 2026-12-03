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

usage() { sed -n '2,/^$/p' "$_src" 2>/dev/null | sed 's/^# \{0,1\}//'; }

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

# Emit the reported opt-in item as the "Letting the agent land its own
# work" subsection: its prose, then its opt-in line verbatim in a fenced
# block, then its note. The line is printed, never checked and never set.
emit_reported() {
  local prose line note
  prose="$(jq -r '.reported[0].prose' "$MANIFEST")"
  line="$(jq -r '.reported[0].opt_in_line' "$MANIFEST")"
  note="$(jq -r '.reported[0].note' "$MANIFEST")"
  printf '### Letting the agent land its own work\n\n'
  printf '%s\n\n' "$prose"
  printf '```\n%s\n```\n\n' "$line"
  printf '%s\n' "$note"
}

main() {
  case "${1:-}" in
    -h|--help) usage; return 0 ;;
    "") ;;
    *) printf 'render-requirements: unknown argument: %s\n' "$1" >&2; return 1 ;;
  esac

  if [ ! -f "$MANIFEST" ]; then
    printf 'render-requirements: manifest not found at %s\n' "$MANIFEST" >&2
    return 1
  fi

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
