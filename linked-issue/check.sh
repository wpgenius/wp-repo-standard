#!/usr/bin/env bash
# Fails when a pull request closes no issue. Run by action.yml, which sets
# GH_TOKEN, PR, AUTHOR, BODY and REQUIRED.
set -euo pipefail
if [ "$REQUIRED" = "false" ]; then
  echo "REQUIRE_LINKED_ISSUE is false: no issue needed."
  exit 0
fi
if [ "$AUTHOR" = "dependabot[bot]" ]; then
  echo "Dependabot PR: no issue needed."
  exit 0
fi
issues=$(gh api graphql -F owner="${GITHUB_REPOSITORY%/*}" -F name="${GITHUB_REPOSITORY#*/}" -F pr="$PR" -f query='
  query($owner: String!, $name: String!, $pr: Int!) {
    repository(owner: $owner, name: $name) {
      pullRequest(number: $pr) {
        closingIssuesReferences(first: 50) { nodes { number title } }
      }
    }
  }' --jq '.data.repository.pullRequest.closingIssuesReferences.nodes[] | "#\(.number) \(.title)"')
# GitHub links issues only for PRs into the default branch, so also
# read "Closes #N" / "Fixes #N" / "Resolves #N" from the description.
refs=$(printf '%s\n' "${BODY:-}" \
  | grep -oiE '(^|[^[:alnum:]_])(close[sd]?|fix(e[sd])?|resolve[sd]?):?[[:space:]]+#[0-9]+' \
  | grep -oE '[0-9]+$' | sort -un || true)
for num in $refs; do
  case $'\n'"$issues"$'\n' in *$'\n'"#$num "*) continue ;; esac
  # Only open or closed issues of this repo count, not pull requests. When the
  # number doesn't exist, gh prints the error to stdout: drop that output.
  line=$(gh api "repos/$GITHUB_REPOSITORY/issues/$num" \
    --jq 'if .pull_request then empty else "#\(.number) \(.title)" end' 2>/dev/null) || line=''
  if [ -n "$line" ]; then
    issues=$(printf '%s\n%s' "$issues" "$line" | sed '/^$/d')
  fi
done
if [ -z "$issues" ]; then
  echo "::error::This pull request does not close any issue. Create an issue for the change and add 'Closes #<number>' to the PR description (one line per issue)."
  exit 1
fi
echo "Closes:"
echo "$issues"
