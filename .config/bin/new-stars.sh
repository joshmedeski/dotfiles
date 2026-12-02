#!/usr/bin/env bash

# Append newly starred GitHub repos to the "New GitHub Stars" note in the
# second brain, grouped by the date they were starred.
#
# The note IS the state, two ways:
#   1. Dedupe is by the [owner/repo] slug already present in the file. A repo
#      whose line you delete WILL come back on the next run, so triage by
#      checking the line off ("- [x] ...") or moving it to a Processed section
#      -- don't delete it.
#   2. The note's earliest "## YYYY-MM-DD" heading is the floor date. Stars
#      older than that are never pulled, so the backlog you deliberately left
#      out of the note stays out of it.
#
# Usage: new-stars.sh
#   STARS_NOTE=/some/other.md new-stars.sh   # override target (for testing)
#   STARS_SINCE=2026-01-01 new-stars.sh      # floor for a brand-new note

set -euo pipefail

NOTE="${STARS_NOTE:-$HOME/c/second-brain/Resources/New GitHub Stars.md}"

if ! command -v gh >/dev/null 2>&1; then
  echo "new-stars: gh not installed" >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "new-stars: gh not authenticated (run: gh auth login)" >&2
  exit 1
fi

TMPDIR_STARS=$(mktemp -d)
trap 'rm -rf "$TMPDIR_STARS"' EXIT
SEEN="$TMPDIR_STARS/seen.txt"
NEW="$TMPDIR_STARS/new.md"

# Seed the note if it doesn't exist yet
if [ ! -f "$NOTE" ]; then
  mkdir -p "$(dirname "$NOTE")"
  printf -- '---\nareas:\n  - "[[Open Source]]"\n  - "[[Programming]]"\n---\n' >"$NOTE"
fi

# Earliest date already in the note is the floor -- anything older was
# deliberately excluded when the note was seeded and must not be backfilled.
FLOOR=$(grep -m1 '^## ' "$NOTE" | sed 's/^## //' || true)
FLOOR="${FLOOR:-${STARS_SINCE:-1970-01-01}}"

# Repos already captured -- pull owner/repo out of "- [owner/repo](url): desc".
# The sentinel keeps the file non-empty so awk's NR==FNR pass can't misfire on
# the first line of the stars stream.
echo "__none__" >"$SEEN"
{ grep -oE '^- \[[^]]+\]' "$NOTE" || true; } | sed -E 's/^- \[//; s/\]$//' | sort -u >>"$SEEN"

# The Accept header is required -- without it the API omits starred_at entirely.
gh api --paginate /user/starred \
  -H "Accept: application/vnd.github.star+json" \
  --jq '.[] | [(.starred_at[0:10]), .repo.full_name, .repo.html_url, (.repo.description // "No description")] | @tsv' \
  | sort \
  | awk -F'\t' -v floor="$FLOOR" '$1 >= floor' \
  | awk -F'\t' 'NR==FNR{seen[$0]=1; next} !seen[$2]' "$SEEN" - \
  | awk -F'\t' '{
      d=$4; gsub(/^[[:space:]]+/,"",d);
      if(length(d)>110){ d=substr(d,1,110); sub(/[[:space:]][^[:space:]]*$/,"",d); d=d"…" }
      if($1!=prev){ printf "\n## %s\n", $1; prev=$1 }
      printf "- [%s](%s): %s\n", $2, $3, d
    }' >"$NEW"

COUNT=$(grep -c '^- \[' "$NEW" || true)

if [ "$COUNT" -eq 0 ]; then
  echo "ℹ️ 🌟 no new GitHub stars"
  exit 0
fi

# If the note already ends in today's group, don't open a duplicate heading
LAST_HEADING=$(grep '^## ' "$NOTE" | tail -1 || true)
FIRST_HEADING=$(grep -m1 '^## ' "$NEW" || true)
if [ -n "$LAST_HEADING" ] && [ "$LAST_HEADING" = "$FIRST_HEADING" ]; then
  # drop the leading blank line + duplicate heading
  tail -n +3 "$NEW" >"$NEW.trimmed" && mv "$NEW.trimmed" "$NEW"
fi

cat "$NEW" >>"$NOTE"
echo "✅ 🌟 logged $COUNT new GitHub star(s) to Obsidian"
