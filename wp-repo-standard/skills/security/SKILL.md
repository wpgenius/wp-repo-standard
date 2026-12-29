---
name: security
description: Review a WordPress plugin or theme for security holes while it is being developed. It lists every place a request or stored data enters the code, follows it to where it is used, and reports each hole with file, line, severity and fix. It changes nothing without a yes and keeps serious findings out of public issues. Use when the user runs /wp-repo-standard:security, or asks for a security review, audit or check of a WordPress plugin or theme.
argument-hint: "[changes | path to repo, default: the whole current repo]"
---

# /wp-repo-standard:security

First read `rules.md` in this plugin's folder, and follow it throughout. The plugin folder is `${CLAUDE_PLUGIN_ROOT}` in Claude Code; in another coding agent it's the folder that holds `rules.md` and `other-agents.md`, two levels above this file.

Work in the current folder, or in the repo given as `$ARGUMENTS`. It works on any WordPress plugin or theme the user owns or maintains, on the standard or not, private or public. This review only reads code: never attack, probe or send test requests to a live site.

`/wp-repo-standard:submit` and `/wp-repo-standard:adopt` run the same review from steps 1–3 here, so the rules live in one place.

## 1. What to review
- **`changes`:** only what the current branch adds or edits against the default branch, uncommitted work included. Quick; use it before a pull request. Read the whole function around each change, and also look at what was *removed*: a deleted nonce, capability or escaping call opens a hole on a line nobody edited.
- **Otherwise:** the whole plugin or theme, as it ships.

Say which one you're doing, how many PHP and JS files that is, and start. Do the review yourself, in this conversation. Only when there are more than about 60 PHP files, offer the choice: go on here folder by folder, or use a subagent, if this tool has them. Say that a subagent keeps the long read out of the conversation but makes its own requests, so it usually uses more of the user's allowance. Never start one without their yes.

## 2. Review
Work through `skills/security/checklist.md` in the plugin folder, every section. If the repo has `.claude/skills/wp-plugin-development/references/security.md`, read it too.

## 3. Report
Give the report here, in the conversation only:
- **What was covered:** files read, the entry points counted by kind, and anything not reviewed. "No findings" without these numbers means nothing.
- **Findings, worst first.** For each one: severity, `file:line`, who can use it (anyone, a subscriber, an editor, only an administrator), what they could do, in one or two plain sentences, and the fix. Mark each **confirmed** (you followed the whole path) or **needs checking** (say what you couldn't see).
- **Checked and fine:** the entry points that hold up, in one line each, so the user sees they weren't skipped.

Severity:
- **Critical:** anyone, logged in or not, can take over the site, run code, or read or change the database.
- **High:** any low-level account can do that, or visitors can read private data or store a script that runs for others.
- **Medium:** needs a trick on a logged-in user (a crafted link), or exposes limited data.
- **Low:** hardening. Nobody can use it today.

Don't inflate: an unescaped value that only an administrator with `unfiltered_html` can set is Low, though it still gets fixed because reviewers flag it.

End by saying that a review finds many holes but doesn't prove there are none.

## 4. Fix, only with a yes
Ask which findings to fix. Then follow the working rules (issues, a branch, one PR), with these differences:
- **Critical, High and Medium in a public repo:** nothing public may say where the hole is before the fix is released: no issue, PR text, branch name or commit message with the file, the function or how to use it. Check first with `gh repo view --json visibility`. Offer:
  1. **A private advisory on GitHub** (recommended for Critical and High): the user opens it under the repo's *Security* tab, *Advisories*, *New draft security advisory*, and you give them the text to paste. Only the repo's admins and the people they add can see it, and GitHub can make a temporary private fork for the fix.
  2. **A neutral issue and PR**, for example "Stricter checks when saving settings", labelled `security`. The code change itself is still public once pushed, so merge and release soon after.
- **Low findings, and everything in a private repo:** normal issues labelled `security`.
- **Already released with the hole:** say so. The fix must reach users: name the release it will be in, and that with manual WordPress.org deploys the user has to run Deploy for it. Never suggest `release:skip` on a security fix.
- **Someone else reported it:** thank them and credit them if they want, and don't publish details until users could update.

Fix the cause, not the symptom: add the missing check where the request comes in *and* escape where the value is printed. Never silence a finding with `phpcs:ignore` unless the code is safe, with the reason in the same comment. After fixing, review the changed paths again, and look for the same mistake elsewhere.

Don't write a working exploit into the repo, an issue or a test. A test that a request without permission is refused is welcome.

## Last: report problems with this plugin
If this run hit problems in the plugin or the standard (not in the repo), follow "Report problems with this plugin" in the rules. Never put a security finding from the user's project in that report.
