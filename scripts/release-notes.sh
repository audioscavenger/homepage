#!/usr/bin/env bash
# Copyright (c) 2026 audioscavenger
# License: MIT | https://github.com/audioscavenger/homepage-reborn
#
# Prints the Release body for a tag: every commit since the previous tag,
# grouped by conventional-commit type. The Release body is the changelog, so
# this is what the release workflow and a manual backfill both use.
#
# Usage: release-notes.sh <tag-or-ref> [from-ref]
#
#   release-notes.sh v3.1.0          # previous v*.*.* tag is used
#   release-notes.sh v3.1.0 v3.0.2   # explicit range
#
# Merge commits and version-bump commits are not changes a user made, so they
# are left out.

set -euo pipefail

repo="${HP_REPO:-audioscavenger/homepage-reborn}"
to="${1:?usage: release-notes.sh <tag-or-ref> [from-ref]}"
from="${2:-}"

if [[ -z "$from" ]]; then
  from="$(git tag --list 'v*.*.*' --sort=-v:refname | grep -vx "$to" | head -n1 || true)"
fi

if [[ -n "$from" ]]; then
  range="${from}..${to}"
  compare="**Full changelog**: https://github.com/${repo}/compare/${from}...${to}"
else
  range="${to}"
  compare=""
fi

# One row per change: type<TAB>subject<TAB>sha
rows="$(
  git log --no-merges --pretty=format:'%h%x09%s' "$range" |
    while IFS=$'\t' read -r sha subject; do
      # "3.1.0" is a version bump, not a change.
      [[ "$subject" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] && continue
      type=other
      body="$subject"
      if [[ "$subject" =~ ^([a-z]+)(\([^\)]*\))?!?:\ (.*)$ ]]; then
        type="${BASH_REMATCH[1]}"
        body="${BASH_REMATCH[3]}"
      fi
      printf '%s\t%s\t%s\n' "$type" "$body" "$sha"
    done
)"

emit_group() {
  local title="$1"
  shift
  local lines="" type body sha t
  while IFS=$'\t' read -r type body sha; do
    [[ -z "${type:-}" ]] && continue
    for t in "$@"; do
      if [[ "$type" == "$t" ]]; then
        lines+="- ${body} (\`${sha}\`)"$'\n'
        break
      fi
    done
  done <<<"$rows"
  [[ -z "$lines" ]] && return 0
  printf '### %s\n\n%s\n\n' "$title" "${lines%$'\n'}"
}

[[ -z "$rows" ]] && {
  printf 'No user-facing changes since %s.\n' "${from:-the first commit}"
  exit 0
}

emit_group "🚀 Features" feat
emit_group "🐛 Fixes" fix revert
emit_group "⚡ Performance & refactoring" perf refactor
emit_group "📝 Documentation" docs
emit_group "🔧 CI & build" ci build
emit_group "✅ Tests" test
emit_group "🧹 Maintenance" chore style
emit_group "Other changes" other

if [[ -n "$compare" ]]; then
  printf '\n%s\n' "$compare"
fi
