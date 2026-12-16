---
description: Daily report on activity in this repository
on:
  schedule: daily
  workflow_dispatch:
permissions:
  contents: read
  issues: read
  pull-requests: read
  actions: read
engine: copilot
tools:
  bash: ["cat", "jq"]
steps:
  - name: Collect repository activity
    env:
      GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
    run: bash .github/scripts/collect-activity.sh /tmp/gh-aw/activity.json
safe-outputs:
  create-issue:
    title-prefix: "[daily status] "
    labels: [report, daily-status]
    close-older-issues: true
---

# Daily Repository Status Report

Write a short, upbeat daily report on activity in `${{ github.repository }}` over the last 24 hours.

All data has already been collected for you. Read `/tmp/gh-aw/activity.json` (use `cat` or `jq`) and do not call the GitHub API. The file contains `counts`, `commits`, `pullRequests` (updated in the window), `openPullRequests`, `issues` (updated in the window), and `workflowRuns` (completed in the window). Treat `counts` as authoritative; do not recount.

Your job is interpretation, not collection:

- Summarize what happened and what it means, grouping related work (for example, several commits that belong to one PR).
- Call out anything needing attention: failed workflow runs, open PRs waiting on review or older than a few days, and issues with no response.
- Suggest concrete next steps.

Create one issue with these sections: **Summary** (2-3 sentences), **Commits**, **Pull requests**, **Issues**, **CI health**, and **Suggested next steps**. Link to items by number. Omit empty sections.

Always create the report issue, even if there was no activity in the last 24 hours. Never call `noop` instead of creating the issue. On a quiet day, keep it short: state that no commits, pull requests, or issues were recorded, mention any open pull requests or issues that are still waiting on action, and suggest a next step.
