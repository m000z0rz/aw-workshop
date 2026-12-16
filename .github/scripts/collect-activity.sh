#!/usr/bin/env bash
# Collects the last 24 hours of repository activity into a single JSON file
# so the agent only has to interpret it. Requires GH_TOKEN and GITHUB_REPOSITORY.
set -euo pipefail

OUT="${1:-/tmp/gh-aw/activity.json}"
REPO="${GITHUB_REPOSITORY:?}"
SINCE="$(date -u -d '24 hours ago' +%Y-%m-%dT%H:%M:%SZ)"
DAY="${SINCE%%T*}"
mkdir -p "$(dirname "$OUT")"

commits="$(gh api "repos/$REPO/commits?since=$SINCE&per_page=100" --paginate \
  --jq '[.[] | {sha: .sha[0:7], author: (.author.login // .commit.author.name), message: (.commit.message | split("\n")[0]), url: .html_url}]' \
  | jq -s 'add // []')"

prs="$(gh pr list --repo "$REPO" --state all --search "updated:>=$SINCE" --limit 100 \
  --json number,title,state,isDraft,author,createdAt,mergedAt,closedAt,reviewDecision,url \
  --jq '[.[] | .author = .author.login]')"

open_prs="$(gh pr list --repo "$REPO" --state open --limit 100 \
  --json number,title,isDraft,author,createdAt,reviewDecision,url \
  --jq '[.[] | .author = .author.login]')"

issues="$(gh issue list --repo "$REPO" --state all --search "updated:>=$SINCE" --limit 100 \
  --json number,title,state,author,createdAt,closedAt,comments,labels,url \
  --jq '[.[] | {number, title, state, author: .author.login, createdAt, closedAt, comments: (.comments | length), labels: [.labels[].name], url}]')"

runs="$(gh run list --repo "$REPO" --created ">=$SINCE" --limit 100 \
  --json databaseId,workflowName,conclusion,event,headBranch,url \
  --jq '[.[] | select(.conclusion != null and .conclusion != "")]')"

jq -n \
  --arg since "$SINCE" --arg day "$DAY" --arg repo "$REPO" \
  --argjson commits "$commits" --argjson prs "$prs" --argjson openPrs "$open_prs" \
  --argjson issues "$issues" --argjson runs "$runs" '
  {
    repository: $repo,
    since: $since,
    day: $day,
    counts: {
      commits: ($commits | length),
      prsUpdated: ($prs | length),
      prsMerged: ($prs | map(select(.mergedAt != null and .mergedAt >= $since)) | length),
      prsOpened: ($prs | map(select(.createdAt >= $since)) | length),
      issuesUpdated: ($issues | length),
      issuesOpened: ($issues | map(select(.createdAt >= $since)) | length),
      issuesClosed: ($issues | map(select(.closedAt != null and .closedAt >= $since)) | length),
      workflowRuns: ($runs | length),
      workflowFailures: ($runs | map(select(.conclusion == "failure")) | length),
      openPrs: ($openPrs | length)
    },
    commits: $commits,
    pullRequests: $prs,
    openPullRequests: $openPrs,
    issues: $issues,
    workflowRuns: $runs
  }' > "$OUT"

echo "Wrote $OUT"
jq '.counts' "$OUT"
