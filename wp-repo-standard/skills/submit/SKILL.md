---
name: submit
description: Prepare a WordPress plugin or theme for the WordPress.org plugin or theme directory and see it through review. It audits the code, readme and package against what reviewers flag, runs the repo's pre-submission checks, fixes findings through issues and one PR, says what to upload and drafts replies to review emails, then sets up WordPress.org deploys after approval (themes: the update uploads). Use when the user runs /wp-repo-standard:submit or asks to submit, resubmit or get a plugin or theme ready for WordPress.org.
argument-hint: "[path to repo, default: current folder]"
---

# /wp-repo-standard:submit

First read `rules.md` in this plugin's folder, and follow it throughout. The plugin folder is `${CLAUDE_PLUGIN_ROOT}` in Claude Code; in another coding agent it's the folder that holds `rules.md` and `other-agents.md`, two levels above this file.

Work in the repo given as `$ARGUMENTS`, or in the current folder if none is given. This is for plugins and themes going to WordPress.org. **A theme** (`style.css` has `Theme Name:`): read `skills/submit/theme.md` in the plugin folder and follow it instead of steps 2, 3, 5 and 6 below. The rest of this file still applies, with Trac ticket comments in place of review emails and the Theme Review handbook in place of the plugin skills. The repo should already be on the standard; if it isn't (no `release.yml`), run `/wp-repo-standard:adopt` first, because the zip you upload comes from the release workflow.

The user does everything on WordPress.org themselves: uploading, replying to the review team, the SVN password. You prepare, check and draft; never sign in, upload or send for them.

## 1. Where it stands
"Check the plugin version" in the rules first. Then ask, or read from the conversation, which stage this is:
- **First submission:** go through every step.
- **Review email received:** the user pastes the email. Every point in it becomes an issue first (step 4), then run steps 2–3 again on the whole plugin, because reviewers check everything again on each upload.
- **Approved:** go to step 6.

On a first submission, or when a review email raises the name, run "Name check" in the rules before the audit, and settle the name with the user first: a rename changes the slug, the text domain and the zip, so everything after it would run again.

Download the standard ("Download the standard" in the rules). Check that the repo has `.claude/skills/wp-plugin-development` and `.claude/skills/wp-plugin-directory-guidelines`. If the standard has them and the repo doesn't, or its copies differ, copying them is the first issue. Outside Claude Code, read them from there. If `REQUIREMENTS.md` exists, read it too: the readme's features, outside services and stored data should agree with it. Use both skills for the checks below: the guidelines skill for the 18 directory guidelines, naming and Plugin Check, the development skill for security and lifecycle.

## 2. Audit
Read every PHP file, the JS sources, `block.json` files, the plugin header and `readme.txt`, the way a reviewer would. Report each finding with file and line. Look for:

**Code**
- **Escaping at the point of output:** every `echo`/`printf`/`print` is escaped where it prints, including HTML built a few lines earlier. A `phpcs:ignore …OutputNotEscaped` comment is a finding unless core escapes the value (`get_block_wrapper_attributes()`, `wp_interactivity_data_wp_context()`). For renderer HTML, use a filterable allowed-HTML list (with `data-*`, ARIA attributes, `hidden`, `tabindex`, `style`) and `wp_kses()` at the echo.
- **Security:** do the full review in `/wp-repo-standard:security`, steps 1–3, on the whole plugin (permissions, nonces, input, SQL, files, REST and AJAX, bundled libraries), and put its findings in this report. Handle them as its step 4 says: in a public repo, no details in a public issue.
- **Assets:** no `<style>` or `<script>` printed into the page (`admin_head`, `wp_head`, templates). Use `wp_enqueue_*` with `wp_add_inline_style()` / `wp_add_inline_script()`, loaded only on the screens that need them.
- **Admin notices:** shown only on the Plugins screen, the Dashboard and the plugin's own pages.
- **Direct access:** every PHP file starts with `defined( 'ABSPATH' ) || exit;`, including generated `*.asset.php` (`uninstall.php` checks `WP_UNINSTALL_PLUGIN`).
- **Data:** the plugin changes only data it owns. A migration or recount touches only its own terms, posts and options.
- **Lifecycle:** deactivation clears scheduled events; uninstall removes options, transients and caches (and says what it keeps on purpose).
- **Versions:** editor and front-end scripts use the plugin's version constant, not a fixed `'1.0.0'`, so browsers load new files after updates.
- **Translations:** no `load_plugin_textdomain()` (WordPress.org language packs load on demand, and Plugin Check flags it). `block.json` has `textdomain`. The `.pot` scans `build/`, not the block sources `.distignore` drops, because JSON translations are matched against `build/<block>/index.js`.
- **Unused code:** helpers nothing calls, for example the boilerplate's `Api` methods (`render_template`, `locate_template`, `send_email`, `replace_placeholders`, `verify_request`); find callers with `grep -rn` before listing one. Unused code draws review notes, and so does `extract()` anywhere, even behind a phpcs:ignore: pass an array instead.
- **Core includes:** search the package for `ABSPATH .`, `WPINC`, `wp-admin/includes/` and `wp-includes/` in `require`/`include` lines (the repo's `bin/presubmit/run.sh` lists them in `release/presubmit/core-includes.txt` when it has that check). Reviewers count each as "calling core loading files directly", which Plugin Check only reports for `wp-load.php`, `wp-config.php` and `wp-blog-header.php`. For each one, trace where the code runs: admin pages and `admin-ajax.php` handlers already load `wp-admin/includes/admin.php` (so `file.php`, `image.php`, `media.php`, `plugin.php` and the rest), so remove the include there. Cron, REST, WP-CLI and front-end code don't, and `admin.php` never loads some files (`wp-admin/includes/upgrade.php` for `dbDelta()`): keep those only as `require_once`, with a function from that file used right after (a `function_exists()` guard around it is fine). A review that flags one asks for every other occurrence too. `bin/presubmit/runtime.php` loads `admin.php` the way `admin-ajax.php` does, so a passing presubmit doesn't prove an include is needed: never add one back to make a test pass.
- **Remote code:** no tracking, no code or assets loaded from other servers unless the readme discloses it (step 2, readme).

**readme.txt and header**
- **External services:** a section that names every outside address the plugin contacts, when (on save, on page view, by cron), what data it sends, and links to that service's terms and privacy policy. Check it against the code; it must be accurate.
- **Claims agree:** before every upload, read the header `Description:`, the short description, the long description, every FAQ answer, the external services section and the latest changelog entry side by side. List each factual claim (what is kept, what changes, what is sent where, what is stored or deleted, what is required) with the FAQ line or code (file:line) that backs it. Reword any claim the code doesn't support or that's stronger than another part of the readme, usually the bolder one; an FAQ answer added later often contradicts the opening lines. Reviewers' tools compare these, and Plugin Check doesn't.
- **Naming:** the name passed "Name check" in the rules (step 1). Also no trademarks in the description or tags, and never "Gutenberg" (say "block editor").
- **Header in sync:** the header `Description:` matches the readme's short description (150 characters at most) and promises nothing the plugin doesn't do yet. `package.json` and `composer.json` descriptions too.
- **Plugin URI** differs from **Author URI**; WordPress.org's upload form refuses them when equal.
- **Contributors:** each is a real WordPress.org username (`https://profiles.wordpress.org/<name>/` exists).
- **Tested up to** is the current WordPress version; **Stable tag** equals the header `Version:`; at most 5 tags.
- **Changelog wording:** release changelog lines come from issue titles plus a type prefix from the issue's label (see the working rules). Look at recent closed issues: titles are user-facing, so no "Gutenberg" and no CI or tooling noise, and each has one type label. Reword or relabel before the next release; dev-only ones get `changelog:skip`. A readme-only fix still releases and deploys unless its PR has `release:skip`.

**Licences**
- The plugin is GPL-2.0-or-later or compatible, with a licence file.
- Every bundled library (`assets/vendor/`, `src/vendor/`, copied files) has a GPL-compatible licence, a public human-readable source linked from the readme, and its own licence file. Libraries with commercial dual licences are a finding.
- **Minified builds:** list what `build/` bundles: the npm packages the JS sources import, and their dependencies (`node_modules/<package>/package.json` has `license`). Minifiers strip licence banners, so MIT, BSD and similar notices must ship in a `THIRD-PARTY-NOTICES.txt` (or the boilerplate's equivalent) linked from the readme.
- `.distignore` mustn't drop a library's README or licence: unanchored `README.md` lines match every folder; anchor them as `/README.md`.

**Package**
Run "Preview the package" from the rules on the latest release tag's contents, or on `main`. The main file, `build/`, `languages/` and bundled libraries with their licences must be in it; nothing dev-only.
- **Readable sources (guideline 4):** for every compiled or minified file in the package (`build/**/*.js`, `*.css`, minified files under `assets/`), its readable source must ship too: block sources (`blocks/<block>/` or `src/`) next to `build/<block>/`, SCSS next to compiled CSS. A `.distignore` line that drops them (older standards dropped `/blocks`) is a finding. Reviewers reject a minified build with no source in the zip even when Plugin Check passes.
- **"Source code and build" in the readme:** a `= Source code and build =` section in the description with the public repo URL, which source folder builds which `build/` folder, the build commands (`npm install`, `npm run build`, the Node version from `package.json` `engines`), and a repository link (not only the website) for every bundled library. A link in a FAQ answer isn't enough.

## 3. Checks
- **PHPCS:** `vendor/bin/phpcs --report=summary` must have scanned the plugin's files (not 0), and nothing under `release/`, the pre-submission output. In an agent's worktree inside a dot-folder (such as Claude Code's `.claude/worktrees/`) an absolute `/.claude/*` exclude hides every file, so a local pass can hide errors CI then reports (see adopt step 5, "PHPCS really scans").
- **Plugin Check:** with the experimental checks, on the packaged files, not the repo. CI's Plugin Check job covers the basic run; read its last result.
- **Runtime:** a clean site with `WP_DEBUG` on, on the lowest and highest PHP the plugin supports: activation prints nothing, the front end, settings pages and blocks render, uninstall cleans up, and the debug log stays empty.

Run them with the repo's own `bin/presubmit/run.sh` (the boilerplate's, added by adopt's tooling group):
```bash
bin/presubmit/run.sh          # all checks; or: pcp, runtime
```
`--strict` exits 1 on any failure, as the CI `presubmit` job runs it. It packages the plugin with `.distignore`, runs Plugin Check with every static check (experimental ones included) and the `WP_DEBUG` runs on the "Requires PHP" version and the newest PHP, and writes the results to `release/presubmit/`. With `--strict`, a Plugin Check warning passes only when it matches a pattern in `bin/presubmit/accepted-warnings.txt` (per plugin; `grep -E` patterns, one per line, matched against `WARNING <file>:<line> <code> <message>`; blank lines and `#` comments ignored). Accepted warnings are still printed, under "Accepted Plugin Check warnings". Add a pattern only for a warning WordPress.org accepts for this plugin, such as a "wp…" brand name the owner may use (`trademarked_term .*restricted term "wp"`), with the reason in a comment above it, through its own issue; fix every other warning. Read the header comment of `run.sh` for what it needs (Node and a network connection) and say so before running it. Read the result files, not only the exit code.

Before trusting the results, check `bin/presubmit/plugin.php` describes this plugin (adopt step 4, "Adapt them to this plugin"): one that still renders the boilerplate's example blocks and shortcode proves nothing about this plugin. Write it first, as its own issue. A repo with older, plugin-specific copies of the scripts gets the generic ones from the standard plus its own `plugin.php`.

If the repo has no `bin/presubmit/`, say which checks couldn't run, and offer to add the scripts through `/wp-repo-standard:adopt`. Report every result with numbers (checks run, errors, warnings, notices).

## 4. Fix
Follow the working rules: one issue per finding, all fixes in one PR, merge only when the user asks. Title each issue as the changelog line it becomes, give it one type label (`fix`, `enhancement`, `maintenance` or `security`), never `documentation` or another label (the release changelog gives those lines no prefix; docs fixes are `maintenance`), and create dev-only issues (CI, tooling, images, docs) with `changelog:skip` too. Each fix gets tested before the PR (the checks in step 3, or the part of them it affects).

After the merge, the release workflow publishes the new version and its zip. Run steps 2–3 on that release's zip before telling the user it's ready.

## 5. Submit or reply
- **Upload:** the `<slug>.zip` from the latest GitHub release, never a zip built by hand. Use the same WordPress.org account as any earlier submission. The user uploads it at wordpress.org/plugins/developers/add/, or on the plugin's review page for a resubmission.
- **Ownership:** a plugin under a company name needs proof: the WordPress.org account email on the company's domain, or the DNS TXT record the review team asks for. Tell the user before they submit.
- **Slug:** the review team can still change the slug before approval; ask them in the reply. It can't change after.
- **Review replies:** draft a reply in the same email thread: the version uploaded, then each point the reviewers raised with what changed, then other improvements, then the checks run. Keep it factual. The user sends it; the upload must happen before the reply says it's there.
- **Renaming before approval:** when the reviewers ask for a new name (often a trademark point), the slug changes too, and the Text Domain must equal the new slug: Plugin Check reports one `TextDomainMismatch` error per string otherwise. In one PR, change the plugin header `Plugin Name:` and `Text Domain:`, the readme title, the text domain in every translation call (PHP and block JS), `block.json` `textdomain`, the `.pot` file name and header, PHPCS's `text_domain` property and the make-pot command, plus the titles listed under "Renaming after approval" (step 6). Leave PHP namespaces, classes, prefixes and option names alone unless they carry the trademark. The release zip's folder and CI's Plugin Check job use the `PLUGIN_SLUG` variable, else the repo name: set it with `gh variable set PLUGIN_SLUG --body <new-slug>` (or rename the repo) before the PR's CI runs. In the reply, ask the reviewers to change the slug to the new one.
- **Optional, screenshots:** if the readme lists screenshots, the images go in `.wordpress-org/` as `screenshot-1.png` and so on, matching the captions in order.

## 6. After approval
Two emails arrive: the review team's (with the reviewed zip's hash and a Playground link) and an automatic one. No reply is needed. Commit access starts within an hour. The SVN address is `https://plugins.svn.wordpress.org/<slug>/`, and the SVN username is the WordPress.org username: case-sensitive, never the email. The reviewed version may be older than the latest release; deploying the latest is fine.

The user's own steps: set the SVN password, add plugins@wordpress.org to their email allowlist, and follow make.wordpress.org/plugins. Then:
1. **SVN password:** the user creates it on their WordPress.org profile (Account & Security). It's separate from the login.
2. **Secrets:** `gh secret set SVN_USERNAME --repo OWNER/REPO --body <username>` can run anywhere. `gh secret set SVN_PASSWORD --repo OWNER/REPO` prompts for the value, so the user runs it in a real terminal (the app's Terminal panel or the system one), never in a shell without a TTY and never by pasting the password into the chat. Confirm both with `gh secret list` (names and update times only); never read the terminal for it.
3. **Variables:** `gh variable set DEPLOY_METHOD --body wporg`, and `WPORG_SLUG` only if the WordPress.org slug differs from `PLUGIN_SLUG` or the repo name.
4. **Directory images:** make them with `/wp-repo-standard:assets` (icon, banner, screenshots in `.wordpress-org/`). The deploy uploads them to SVN `assets/`, but only when it runs: `.wordpress-org/` isn't in the zip, so a PR that changes only images makes no release and no deploy. Deploys take `.wordpress-org/` from the default branch, not the release tag, so images merged after a release still go out with the first deploy. Later, offer to upload new images with Deploy run by hand with "assets_only" and "deploy" ticked (it commits only `assets/`), run only on the user's clear yes, or let them go out with the next release. A `deploy.yml` without the `assets_only` input is older than the standard: update it first, through its own issue.
5. **Test the connection:** run the Deploy workflow by hand with "deploy" unticked. It checks that the slug's SVN repo exists, which is publicly readable; check the workflow's own output for whether it also tests the password. If it doesn't, a wrong password only shows on the first real deploy, which then fails with an authorization error and changes nothing.
6. **Switch on:** only when the user explicitly asks ("Deploys only on request" in the rules), `gh variable set DEPLOY_ENABLED --body true`. Then ask, as its own question, whether to ship the latest release to WordPress.org now, naming its tag, and run Deploy with "deploy" ticked only on a clear yes. Then ask how later releases reach WordPress.org:
   - *when you run Deploy* (recommended, the standard's default): each release stays on GitHub until the user runs Deploy with its tag and "deploy" ticked; the Release run's notice says which tag waits. A WordPress.org release reaches every site and can't be taken back, and this keeps commits to SVN deliberate (guideline 14).
   - *every release*: `gh variable set WPORG_AUTO_DEPLOY --body true`, only if the user picks this.
   A `release.yml` that doesn't mention `WPORG_AUTO_DEPLOY` is older than the standard and deploys every release: update it first, through its own issue.
   Either way, hold `readme.txt`-only tweaks for the next release (guideline 14: no rapid-fire commits of minor tweaks); a "Tested up to" bump may ship alone.

If a deploy ran, check it once and report the result, and the plugin page `https://wordpress.org/plugins/<slug>/` once it's live. Then add the WordPress.org badges and the Deploy badge to the README ("README badges" in the rules), through an issue labelled `maintenance` and `changelog:skip`.

**Renaming after approval:** only the slug is fixed; the display name can change in a normal release (it goes live on WordPress.org with that release's deploy). Change the title everywhere it shows: the plugin header `Plugin Name:`, the readme title, the README heading, the GitHub repo description and topics, `composer.json` and `package.json` descriptions, `block.json` titles, widget titles (for example Elementor), admin menu labels, notices and the demo blueprint. Leave code names alone (slug, Text Domain, classes, JS globals, CSS classes, test namespaces) and earlier changelog entries. The "never Gutenberg" rule covers the GitHub repo description too.

## Last: report problems with this plugin
If this run hit problems in the plugin or the standard (not in the repo), follow "Report problems with this plugin" in the rules.
