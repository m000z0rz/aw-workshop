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
  github:
    toolsets: [default]
safe-outputs:
  create-issue:
    title-prefix: "[daily status] "
    labels: [report, daily-status]
    close-older-issues: true
---

# Daily Repository Status Report

Create a short, upbeat daily report on activity in `${{ github.repository }}` over the last 24 hours.

Use the GitHub tools to gather:

- Commits pushed (author, branch, one-line summary)
- Pull requests opened, merged, or closed, and those awaiting review
- Issues opened, closed, or commented on
- Failed or notable workflow runs
- New contributors, if any

Format the report as a GitHub issue with these sections: **Summary** (2-3 sentences), **Commits**, **Pull requests**, **Issues**, **CI health**, and **Suggested next steps**. Link to items by number. Omit empty sections.

Always create the report issue, even if there was no activity in the last 24 hours. Never call `noop` instead of creating the issue. On a quiet day, keep it short: state that no commits, pull requests, or issues were recorded, mention any open pull requests or issues that are still waiting on action, and suggest a next step.
