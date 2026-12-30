---
name: adopt
description: Bring an existing WordPress plugin, classic theme or block theme repo up to the standard (wordpress-plugin-boilerplate, or the matching theme starter for a theme). It adds ignore files, automatic versioned releases, a deploy workflow with an on/off switch, a linked-issue check, Dependabot and a protected main. Code restructuring is only proposed. Use when the user runs /wp-repo-standard:adopt or asks to standardize or adopt the standard in an existing repo.
argument-hint: "[path to repo, default: current folder]"
---

# /wp-repo-standard:adopt

First read `rules.md` in this plugin's folder, and follow it throughout. The plugin folder is `${CLAUDE_PLUGIN_ROOT}` in Claude Code; in another coding agent it's the folder that holds `rules.md` and `other-agents.md`, two levels above this file.

The goal is to add the standard files and settings automatically. Code changes are only **proposed**. Work in the repo given as `$ARGUMENTS`, or in the current folder if none is given.

## 1. Audit
1. "Check the plugin version", then download the standard ("Download the standard" in the rules).
2. Work through `skills/adopt/audit.md` in the plugin folder, every section, and give the user the report. For a theme, its section 1 switches `$STD` to the matching theme starter; also follow "Themes" at the end of this file.

For a plugin not yet on WordPress.org that the user plans to submit (no `"slug"` from the plugin_information check in "README badges" in the rules), add "Name check" from the rules to the report, report-only, run with the standard's copy on the plugin's name (`"$STD/bin/presubmit/name-check.sh" "<Plugin Name>"`), since the repo may not have the script yet. Skip it for a listed plugin (`slug_status=listed`): its slug can't change.

Then read `$STD/README.md` ("How changes ship", "Deploys"), so you can explain the flow.

Stop and explain if any of these is true:
- **Not WordPress:** the audit found no WordPress plugin or theme. The standard doesn't cover it; offer to adapt it by hand.
- **Not root layout:** the plugin or theme sits in a subfolder. The release scripts need it at the repo root. Moving it is a restructuring, so propose it (step 6), and continue only after the user says yes and that move is merged.
- **No admin rights:** the user isn't an admin of the GitHub repo, so only an admin can apply the settings. Offer to do the file work and PR anyway, and hand the settings commands to an admin.

If only this session can't reach GitHub as an admin (no `gh`, not signed in, a cloud session) but the user is an admin, don't stop: follow "Where it runs" in the rules.

## 2. One round of questions
Ask everything in one round, with the recommended answer first. A question tool may take only a few questions per call (Claude Code's AskUserQuestion: 4): group them, for example the optional groups (tooling, community files, Playground) as one multi-select, or use two calls back to back. Without a question tool, ask in one numbered message with the options under each question. Skip questions that don't apply.
- **Linked-issue rule:** must every PR close an issue?
  - *on* (recommended, the standard): the changelog lists the closed issues;
  - *off*: PRs need no issue; the check always passes and the changelog uses PR titles.

  If the audit found `REQUIRE_LINKED_ISSUE` already set, don't ask: keep that value and tell the user, unless they ask to change it. On an update run that can't read the variables (no `gh`), don't ask either: leave the setting alone, and leave `--linked-issue` out of the setup command you hand over.
- **Fork:** only if the audit says the repo is a fork and `RELEASE_ON_FORK` isn't set. Is it *a copy for contributing to the parent* (then adopt belongs in the parent: stop and say so), or *a project of its own* that makes its own releases? For the second, `gh variable set RELEASE_ON_FORK --body true` must run before the merge, with the user's yes; without it the repo stops releasing. Say it in the PR's "What happens on merge".
- **Deploy target:**
  - *none for now* (recommended);
  - *ftps*;
  - *ssh*;
  - *wporg*. Plugins only: themes aren't deployed to WordPress.org by SVN.

  `DEPLOY_ENABLED` stays `false` whatever they choose. On an update run, don't ask: keep `DEPLOY_METHOD` as it is, and no value means *none*.
- **Tooling group:** add CI, coding standards, PHPStan, local Docker and the pre-submission checks from the boilerplate? Warn that existing code may fail the jobs: With `ci.yml` in the repo, the ruleset requires the "CI" check, so a failing job blocks every merge until it's fixed or made report-only.
  - PHPCS and PHPStan usually report many issues in older code. Offer to keep either job report-only (`continue-on-error: true`) or to drop it.
  - **Security checks always block, but only on lines a PR adds or changes**, so nobody gets stuck on older code. They don't depend on the PHPCS choice: say this in the question, don't ask about it.
  - Plugin Check fails if `readme.txt` "Tested up to" is behind the latest WordPress (the audit says) and on anything WordPress.org would reject. Offer to drop the job for private client plugins.
  - JS/CSS lint usually reports many issues too (mostly formatting, which `npm run format` fixes). Same choice: blocking, report-only or dropped.
  - Say which boilerplate-only parts will be left out, from the audit's "Code shape": the block build, integration tests, the rename job.
- **Security review:** read the existing code for security holes too? *After the standard PR* (recommended), *now*, or *not now*. It never holds up adopting the standard, and its findings are shown only to the user, never in the audit report's issues or the PR.
- **Community files:** add `CONTRIBUTING.md`, `SECURITY.md`, the issue forms and the PR template? Recommended for public repos; optional for private ones.
- **Props Bot:** only for a public repo with no recorded answer; worded as in "Props Bot" in the rules.
- **Playground demo:** only for a public plugin. Add the blueprint and a "Try it in your browser" link? It works once the repo has a release.
- **Version mismatch:** only if the audit warned that the header version is ahead of the latest tag. How should they be lined up? For example, a `release:minor` or `release:major` label on this PR, or correcting the header.
- **Old workflows:** only if the audit found workflows that aren't in the standard. Replace or keep each one. An old release or deploy workflow must go, or every change would be released twice.
  - **One that already deploys or syncs to WordPress.org** (an SVN deploy, or an asset/readme sync such as 10up's `action-wordpress-plugin-asset-update`): removing it while `DEPLOY_ENABLED` stays `false` leaves no path to WordPress.org. Offer: *remove it, and set up the wporg deploy after the merge* (recommended; step 8 then asks before anything is switched on or uploaded), or *keep it until the wporg deploy is on*, then remove it in its own PR. Set `DEPLOY_METHOD=wporg` either way. Say the chosen steps in the PR's "What happens on merge".
  - **A readme sync kept for "Tested up to" bumps:** under the standard `readme.txt` ships in the zip, so a "Tested up to" bump makes a patch release (which reaches WordPress.org when Deploy is run for it, or on its own with `WPORG_AUTO_DEPLOY=true`). `changelog:skip` on its issue keeps it out of the changelog. Say so in the question.
- **Classic branch protection:** only if present. Replace it with the ruleset?
- **readme.txt details:** only if the repo has no `readme.txt`. The WordPress.org username(s) for `Contributors` (optional; leave a placeholder if none), and confirm `Requires at least`, `Requires PHP` and `Tested up to` (offer values from the README or code, and the latest WordPress from the audit).

## 3. Issues
Create one issue per change you'll actually make, each with one type label (these are mostly `maintenance`). Each body says what's wrong now and the expected outcome. A typical set:
- **Standard ignore files:** `.gitignore`, and `.distignore` deciding what ships.
- **Automatic releases:** `release.yml` and `.github/scripts/`, including the `readme.txt` Stable tag and changelog.
- **Deploy workflow:** off by default, naming the chosen target.
- **Linked issue check on PRs:** the workflow, with the chosen on/off setting.
- **Link to WP Repo Standard:** the shared check, the README badge and the plugin in `.claude/settings.json`.
- **Dependabot for GitHub Actions.**
- **GitHub setup script:** `bin/setup-github.sh`.
- **WordPress skills for coding agents:** for a plugin, the standard's (audit section 5). For a theme, the matching theme starter's `.claude/skills/` (`wp-block-themes` and `wp-patterns` for a block theme, `wp-patterns` for a classic one); audit section 5 lists them, since `$STD` is the theme starter.
- **Requirements and agent files:** `REQUIREMENTS.md`, `AGENTS.md` and `CLAUDE.md`, whichever the audit (section 5) says are missing or lack a part. Not asked in step 2: they're part of the standard and don't ship. Label `maintenance` plus `changelog:skip`. A repo already on the standard gets this issue too when only the pointer to the skills is missing.
- **Tooling group:** if chosen (name PHPStan and Plugin Check in it, and any job kept report-only).
- **Community files:** if chosen.
- **Props Bot:** if chosen.
- **Playground demo:** if chosen.
- **Tested up to:** if the audit says it's behind, as its own issue (bump it after testing on the latest WordPress).
- **"Tested up to" out of the plugin header:** if audit section 4 found it in the main file, its own issue (Plugin Check rejects it there; `readme.txt` keeps it). Plugins only.
- **Remove old workflows:** if chosen.

## 4. Branch and files
Create a branch from an up-to-date default branch, e.g. `git switch -c repo-standard` (`repo-standard-update` or another free name when that branch is still there from an earlier run). Then:
- **Copy as-is** from `$STD`:
  - `.github/workflows/release.yml`, `deploy.yml` and `linked-issue.yml`;
  - `.github/scripts/*` (without the tooling group, leave out `security-check.sh`, and remove an existing copy when no workflow or script uses it: only its CI job does);
  - `bin/setup-github.sh` (keep it executable);
  - for a plugin, the WordPress skills from `$STD/.claude/skills/` as whole folders: `wp-plugin-development` always, and `wp-plugin-directory-guidelines` for a public plugin or a WordPress.org deploy. Copy `$STD/.claude/skills/LICENSE` and `README.md` with them (the skills' upstream licence and source); when the repo has no `agent-skills-sync.yml`, first change the README's sentence about the "Agent skills sync" workflow, in a temporary copy, to "Running `/wp-repo-standard:adopt` again updates them.", and copy that one (writing files under `.claude/` directly may be refused). The audit says `sync sentence` when an earlier run missed this. They replace any older copy of the same folder; other skills in `.claude/skills/` stay. Claude Code asks before writing under `.claude/`; if that's refused, give the user the `cp -R` command to run. A theme gets its starter's skill folders the same way ("Themes" below). `.distignore` already keeps `/.claude` out of the zip.
- **`bin/rename.sh`**, only when the repo has it (made with `new`): it has done its work, so offer to delete it, or leave it as it is. Never update or run it.
- **Props Bot** (if chosen): "Props Bot" in the rules.
- **Link to WP Repo Standard** (always, no question): follow that section in the rules, after copying `linked-issue.yml`: the shared check, the badge, the plugin settings and the `AGENTS.md` section.
- **Requirements and agent files:** follow "Requirements and agent files" in the rules.
  - `AGENTS.md` and `CLAUDE.md`: write or extend them from what the audit found.
  - `REQUIREMENTS.md`: draft it from the code: the header and `readme.txt` (purpose, versions), post types, blocks, shortcodes, settings pages and REST routes (features), `wp_remote_*` calls and bundled libraries (outside services), options, tables, meta and scheduled events with what uninstall removes (data stored). Mark every line you inferred and couldn't confirm with "(to confirm)".
  - Then show the draft and ask only about the "(to confirm)" lines and what code can't tell (who it's for, what's out of scope), in one round, each question with your best guess as the first answer (except out of scope: ask that one openly). Correct the file and remove the marks the answers settle.
  - **Never wait on it.** If the user doesn't know or wants to move on, leave the marks and go on; say in the PR which lines are still to confirm. On a later run, offer the marks that are left once, as one optional question.
- **Merge** each of `.gitignore` and `.distignore`:
  as "Merge an ignore file" in the rules describes, including reading the "Project-specific" block afterwards.
- **Merge `.github/dependabot.yml`:** take the standard's file, without its `npm` entry when the repo has no `package.json` (after this run) and without its `composer` entry when it has no `composer.json` (remove the comment above the entry too). Then add back the repo's own `updates` entries, groups and ignore rules that the standard doesn't have (for example a group for a bundled library, with the exclude-pattern it needs on the catch-all group). Say in the PR what was kept.
- **Record the standard:** "Record the standard" in the rules, so a later run can see what changed upstream since (audit section 5) and doesn't ask the same questions again.
- **`readme.txt`:**
  - A plugin needs a `Stable tag:` equal to the header version, plus an `== Changelog ==` section.
  - A theme needs `== Changelog ==` only.
  - If the file is missing, create one in WordPress readme format from the header fields and the answers in step 2. Seed `== Changelog ==` with the earlier versions you can find in tags or commit messages, newest first, so the history isn't lost.
  - An entry for the current header version may stay: with no tags, the first release is that version, and the release keeps an existing `= X.Y.Z =` entry instead of adding a second one.
  - Keep every existing changelog entry.
  - **Changelog style:** generated entries look like `= X.Y.Z - YYYY-MM-DD =` with lines such as `* Fix: …`, from issue titles and type labels. Compare with the existing entries: if they use other prefixes ("New:", "Fixed:") or another date format, tell the user how new entries will look next to them, and let them choose to keep the old entries as they are or reword them in this PR.
- **Header `Version:`** must be `X.Y.Z`. Fix it if it isn't, and say so.
- **Blocks ship:** after the merge, remove any `/blocks` or `blocks/` line from the "Project-specific" block of `.distignore`. Plain blocks (`block.json` in `blocks/`, no build) run from that folder, and for built blocks it's the readable source WordPress.org asks for.
- **Tooling group** (if chosen):
  - Copy the files, including `phpstan.neon.dist` and `tests/phpstan/bootstrap.php`.
  - Adapt the names to this repo: composer `name`, the `.env.example` slug, the `paths` in `phpstan.neon.dist`, and the constants in `tests/phpstan/bootstrap.php` (the ones the main plugin file defines).
  - **Fit `phpcs.xml.dist`:**
    - `text_domain`: the plugin's Text Domain (or slug).
    - `prefixes`: the plugin's real function/option/hook prefix; keep a namespace element only if the plugin uses a PHP namespace (its own, never `WPGenius\MyPlugin`).
    - `minimum_wp_version` = `Requires at least`, and `testVersion` = `Requires PHP` followed by `-` (e.g. `7.4-`), from the plugin header or `readme.txt`.
    - The `src/` and `tests/` rules (FileName exclusions, test-only comment rules, the test bootstraps) are for the boilerplate's autoloaded layout: drop them, or point them at this plugin's folders, for a classic `includes/class-*.php` plugin.
  - **Security checks:** copy `phpcs-security.xml.dist`, set its `minimum_wp_version` to the plugin's `Requires at least`, and exclude only folders that hold no code of the plugin's own (drop the `build/` line if the plugin keeps hand-written code there). Keep the `security` job in `ci.yml` and in `needs:`. Never make it report-only: it looks only at lines a PR changes. Run `bash .github/scripts/security-check.sh --all` once, tell the user how many older findings it lists, and say that they block nothing; the security review sorts the real ones from the harmless ones. Look at the lines first, though: if one clearly prints or runs request data unescaped (`$_GET`, `$_POST`, `$_REQUEST`, `$_COOKIE`), tell the user in the chat that it's likely exploitable today, and offer to do the security review before the standard PR instead of after it. In a public repo, don't put that list in an issue.
  - **Fit `ci.yml` to this plugin.** The boilerplate's file tests the boilerplate's own layout. Remove what doesn't apply, and remove the same job names from the `needs:` list of the final `ci` job (otherwise it waits on jobs that don't exist):
    - `rename`: always remove; it tests the boilerplate's `bin/rename.sh`.
    - `presubmit`: keep it when the pre-submission checks are copied (it runs `bin/presubmit/run.sh --strict`), but remove its step "Boilerplate only - rename before checking". Without the checks, remove the job.
    - Unit tests: without them (audit's "Code shape"), remove `composer test` from the PHP job and name it "PHP <version> syntax"; in `composer.json` drop `phpunit/phpunit`, `brain/monkey`, `yoast/phpunit-polyfills`, the `test` script and `autoload-dev`; don't copy `phpunit.xml.dist`, `tests/bootstrap.php`, `tests/TestCase.php` or `tests/Unit`.
    - `integration`: remove unless the plugin has integration tests (`tests/Integration`, `phpunit-integration.xml.dist`).
    - `js-css-lint`: without a build step, remove its `npm run build` and "build/ is committed" steps and rename it "JS/CSS lint"; without any JS or CSS, remove the job.
    - Then check the YAML (`actionlint` if installed) and that every name in `needs:` is a job that exists.
  - **Fit `package.json`:** without a build step or integration tests, keep only `@wordpress/scripts` and the `lint`, `lint:js`, `lint:css` and `format` scripts (pointed at this plugin's JS and CSS folders), and drop `build`, `start`, `env`, `test:integration*` and the block, interactivity and `@wordpress/env` dependencies. Likewise drop `.wp-env.json` and the integration PHPUnit config if copied.
  - **Pre-submission checks:** copy `bin/presubmit/` (keep `run.sh` executable). They run Plugin Check and `WP_DEBUG` runs in WordPress Playground on the packaged files, for `/wp-repo-standard:submit`. With a build step, also copy `bin/asset-guard.js` and add `"postbuild": "node bin/asset-guard.js"` to `package.json`, so the generated `build/*.asset.php` files get the `ABSPATH` guard.
    - **Adapt them to this plugin:** copy `activate.php`, `plugin-check.php`, `runtime.php` and `run.sh` unchanged; they're generic, and the standard's `phpcs.xml.dist` excludes `bin/presubmit/` (keep that exclude when fitting it). Write only `bin/presubmit/plugin.php`, which returns an array of optional keys (its header comment explains each): `prefix` (default: the Text Domain with `-` as `_`), `setup` (create the content to show, and start the plugin's admin-only parts if it registers them only under `is_admin()`, or the Dashboard check passes for the wrong reason; text it returns is reported), `own_screen` (the plugin's own admin screen id, or `array( 'id' => …, 'hook' => … )`, so its assets are checked there), `render` (this plugin's block markup and shortcodes), `check_render` (checks on the rendered HTML), `settings_page`, `before_deactivate`, `before_uninstall`, `after_uninstall`. Replace every boilerplate example in it with this plugin's own; remove keys that don't apply. Copy `bin/presubmit/accepted-warnings.txt` too, as the standard ships it (comments only): it's per plugin like `plugin.php`, so create it once and never overwrite it on an update run.
  - **Update run, older pre-submission scripts:** a `bin/presubmit/runtime.php` with this plugin's code in it (from before `plugin.php`): move that code into `plugin.php` keys (`render`, `check_render`, `settings_page`, `before_uninstall` and so on), then take the four generic files as they are.
  - **Node:** if the audit found `node -v` older than the standard's `engines`, the lint tools crash. Ask the user to switch to the version in `.nvmrc` with their Node version manager, following that tool's own instructions, then continue. If they can't switch now, don't run the lint tools locally: say so in the PR, and let CI run them.
  - **Integrations:** if the audit found Elementor, WooCommerce or ACF code, PHPStan needs stubs for those classes: a stubs package where one exists (for example `php-stubs/woocommerce-stubs`, `php-stubs/acf-pro-stubs`) as a dev dependency listed under `scanFiles`, or a small stub file of the classes and methods the plugin uses, under `tests/phpstan/` and listed in `scanFiles`. Never `ignoreErrors` whole classes.
  - Run `composer phpstan` and `npm run lint` once each, and tell the user how many issues each reports, so the choice of blocking or report-only is informed.
  - **Only a script added to `composer.json`, no package changed:** refresh the lock file's hash with `composer update --lock --no-install`, and check that its diff touches no package. The rest of this point is for changed packages.
  - Never copy the boilerplate's lock files. Ask the user to regenerate `composer.lock` and `package-lock.json` with their own Composer and npm, following those tools' instructions, and commit them.
- **Community files** (if chosen): copy them and replace `wpgenius/wordpress-plugin-boilerplate` (security link in `.github/ISSUE_TEMPLATE/config.yml`) and the boilerplate's name with this repo's.
- **Playground demo** (if chosen): copy `.wordpress-org/blueprints/blueprint.json`, replace the zip URL and slug, and add the "Try it in your browser" link to the README with this repo's raw URL. The `runPHP` step (it creates the boilerplate's example items and a page with its blocks) and `landingPage` are boilerplate-specific: rewrite them for this plugin, for example sample content it uses (its own shortcodes or blocks, sideloaded images) and landing on its admin or demo page.
  - Sample content must come from the blueprint itself, never from core files: Playground's WordPress build leaves some out (for example `wp-admin/images/`). Embed small files in the `runPHP` code instead (a tiny palette PNG is a few hundred base64 characters), write them with `file_put_contents()` to `wp_tempnam()`, then sideload them.
  - **Elementor in the blueprint:** install and activate it after any `setSiteOptions` step that changes the site name, or call `wp_set_current_user( 1 )` first. Otherwise Elementor's kit sync throws "Access denied" with no current user, and the blueprint fails.
  - When a step returns `WP_Error` (`media_handle_sideload()`, `wp_insert_post()` and the like), `throw new Exception(...)` with its message, so the blueprint fails visibly instead of opening an empty demo.
  - Before the PR, ask the user to try the blueprint in WordPress Playground and check the landing page shows the sample content. Playground's documentation explains how to load a blueprint that isn't pushed yet; the hosted site can't fetch a `localhost` `blueprint-url`. Until the repo has a release, the zip step has nothing to install, so the full blueprint can only be tried after the first release.
- **Slug:** if the audit says the repo name isn't a valid slug, `PLUGIN_SLUG` must be set (step 7).
- **README:** add a short "How changes ship" section, adapted from the boilerplate's, and the badges from "README badges" in the rules.

## 5. Verify before pushing
- **Script syntax:** run `bash -n` on every `.github/scripts/*.sh` and on `bin/setup-github.sh`, and `actionlint` if it's installed.
- **Package contents:** run "Preview the package" from the rules and show the user the file list.
  - The main file must be in it.
  - Nothing dev-only may ship.
  - Everything needed at runtime must ship, e.g. `build/`, `vendor/` for runtime dependencies, `languages/`.

  Fix `.distignore` until the list is right.
- **Ignored runtime files:** run the audit's section 8 check again, now with the merged `.gitignore`. Nothing under a runtime folder may be ignored; fix the rule and commit the missing files (they may be missing from `main` today).
- **PHP syntax:** run `find . -name '*.php' -not -path './vendor/*' -not -path './node_modules/*' -not -path './.claude/*' -exec php -l {} \;`.
- **PHPCS really scans** (tooling group): `vendor/bin/phpcs --report=summary` must list the plugin's files. A clean run that checked 0 files means an exclude pattern matched the whole checkout; for example, an absolute `/.claude/*` pattern hides everything when the repo sits in an agent's worktree inside a dot-folder, such as Claude Code's `.claude/worktrees/`. Fix the pattern (the standard anchors its folder excludes to the repo root with `type="relative"`, such as `^\.claude/*`; keep that when fitting `phpcs.xml.dist`), or run PHPCS from a checkout outside `.claude/`, before trusting the result. The list must not include `release/` either, where the pre-submission checks write a packaged copy.

## 6. Code restructuring: propose only
Compare the code with the boilerplate's current structure (its README's "What you get" and "Plugin structure", and its `src/` folders). Write a short proposal: what you'd move or rename, why, and the risk.

For a theme, compare with the matching theme starter's structure instead: the "Theme structure" section of its README (https://github.com/wpgenius/wordpress-classic-theme-boilerplate for a classic theme, https://github.com/wpgenius/wordpress-block-theme-boilerplate for a block theme: `templates/`, `parts/`, `patterns/`, `styles/` and `theme.json`). For a classic theme: read it as it is now. At the time of writing, root files hold no code, `functions.php` only loads `includes/theme-init.php`, functionality lives in one class per file in `includes/`, the CSS lives in `assets/css/`, and templates call action hooks while classes add the default markup from `template-parts/`.

**Admin screens** (plugins with a settings screen): read `admin-screens.md` in the plugin folder, compare the screen with its layout and saving rules, and name at most three improvements. Suggest React only when its "PHP or React" part says it fits. A saved value that an error wipes is a bug, not one of the three: report it separately and offer its own issue.

For anything that changes behaviour, say what existing sites would notice: renamed hooks, options, classes or namespaces.

Do nothing until the user says yes. Then do it in its own issues and its own PR, after the standard PR.

## 7. GitHub settings
If this session has no admin `gh`, skip to the hand-off in "Where it runs" in the rules.

If the GitHub check in step 1 showed `"visibility": "private"`, warn first: rulesets on private repos need a paid GitHub plan (Pro, Team or Enterprise). On GitHub Free the script stops at the ruleset and `main` stays unprotected, unless the repo is made public.

Show what `bin/setup-github.sh` will do (from its header comment), and get a clear yes. Creating the deploy key needs explicit approval. Then run it with the linked-issue choice from step 2 (leave the flag out only when keeping an existing value):
```bash
bin/setup-github.sh OWNER/REPO --linked-issue on   # or off
```
Then, where needed:
- set `gh variable set PLUGIN_SLUG --body <slug>`;
- set `gh variable set DEPLOY_METHOD --body <method>` for the chosen target;
- give the user the `gh secret set …` commands for that target. The list is in the header of `deploy.yml`.

## 8. Pull request
Commit and push the branch. Open one PR that closes every issue. In the body:
- **Changes:** one line per change, under its issue.
- **Verification:** what you checked.
- **What happens on merge:**
  - With no tags yet, this merge publishes `v<header version>`: with the changelog entry `readme.txt` already has for that version, or "Initial release" if it has none.
  - With tags, it releases only if the zip changed compared with the last release (for example a `readme.txt` or header fix). Adding only workflows, scripts and ignore rules makes no release.
  - Deploys stay off until `DEPLOY_ENABLED=true`. With `wporg`, a release then reaches WordPress.org only when Deploy is run for it, unless `WPORG_AUTO_DEPLOY=true`.

Check CI once and report. Merge only when asked. After the merge, check the Release run once, and report the release URL or the error.

**Setting up the wporg deploy after the merge** (only if chosen in step 2). The answers so far, and the yes to the merge, don't cover any of this ("Deploys only on request" in the rules). Once the secrets are set:
1. Run Deploy with "deploy" unticked for the latest release, and show the result. It uploads nothing.
2. Ask whether to switch deploys on: `DEPLOY_ENABLED=true`. If the old workflow shipped every release, ask in the same message, as its own question, whether to keep that with `WPORG_AUTO_DEPLOY=true`; without it, each release waits for a Deploy run by hand.
3. Ask, naming the tag: "Deploy vX.Y.Z to WordPress.org now?" Say whether that version is already live there. If this merge made no release, there's nothing new to deploy: say so instead of asking.

Do only what got a clear yes. Without one, stop there and give the user the commands for later.

If the user chose the security review in step 2, do it now (or when they said): `/wp-repo-standard:security`, steps 1–4, in its own issues and PR. If they didn't, mention the command in one line.

## Already on the standard?
Run this again to update. Update the plugin first: its version decides which standard is pinned.
- **WordPress.org auto-deploy:** if the audit's variables show `DEPLOY_ENABLED=true` and `DEPLOY_METHOD=wporg` without `WPORG_AUTO_DEPLOY`, and the repo's `release.yml` doesn't mention `WPORG_AUTO_DEPLOY`, every release deploys to WordPress.org today; with the standard's `release.yml` it would stop, and each release would wait for a manual Deploy run. Ask: *keep deploying every release* (`gh variable set WPORG_AUTO_DEPLOY --body true`, with the user's yes, before the merge) or *deploy by hand from now on*. Say the choice in the PR's "What happens on merge".
- **New labels:** the standard's labels change over time (type labels, `changelog:skip`, `release:skip`). Run `bin/setup-github.sh` again in an update run (step 7, with the user's yes): it creates the missing ones and keeps the rest.
- **With `.github/standard-version`:** the audit's "Recorded standard" check lists every file the standard changed since, tooling files included. Replace the copied files, carry the change into fitted files, merge the merged ones again, and update `.github/standard-version` in the same PR. If nothing changed but the plugin version, update only that file: the update notice stops there.
- **With the shared check:** never put the copied script back. Take the standard's `linked-issue.yml`, then switch it again as the rules say, so its version matches the plugin you're running.
- **Links to WP Repo Standard:** add the ones that are missing or recorded as `no`, without asking. Leave out the ones someone removed ("Link to WP Repo Standard" in the rules).
- **Without it** (adopted before plugin 1.1.17): use section 6's comparison with the names swapped to find real standard changes, then write the record in the same PR.

Update through issues and one PR, as on the first run.

## Themes
The same steps, with `$STD` the matching theme starter (audit section 1) and these differences. Where they don't say, follow the starter's README as it is now.
- **Deploy target:** none, ftps or ssh. Never `wporg`: a WordPress.org theme is updated by uploading its release zip (`/wp-repo-standard:submit`).
- **`style.css`:** `Version:` must be `X.Y.Z` (the release writes it there), and `Tested up to`, `Requires at least` and `Requires PHP` stay in the header. `readme.txt` needs `== Changelog ==` only.
- **Skills:** the starter's `.claude/skills/` folders (`wp-block-themes` and `wp-patterns`, or `wp-patterns`), copied whole; no plugin skills. `AGENTS.md` lists these.
- **`REQUIREMENTS.md`:** draft it from templates, patterns, style variations, Customizer settings, menus and widget areas instead of post types and settings pages.
- **Tooling group:** the starter's files. In `ci.yml` remove the `rename` job and its name from `needs:`; keep "Theme Check", "Pre-submission checks" and, for a block theme, "theme.json schema". Fit `phpcs.xml.dist` (`text_domain` = the theme's slug, `prefixes` = its real prefix, `minimum_wp_version`, `testVersion`). Drop the JS/CSS lint job and `package.json` when the theme has no JS or CSS to lint. An existing `phpcs.xml.dist` also needs the starter's `bin/presubmit/` exclude. Plugin-only parts (`plugin.php`, `bin/asset-guard.js`, PHPStan's plugin bootstrap, the block build, unit and integration tests) don't apply.
- **`theme.json` schema** (block themes): the "theme.json schema" job needs `bin/validate-theme-json.mjs`, the `validate:theme-json` script, and `ajv` and `ajv-draft-04` from the starter's `package.json`. "Fit `package.json`" in step 4 is for plugins: the block starter doesn't use `@wordpress/scripts`, so add these and keep what the theme already has. Run `npm run validate:theme-json` once on the branch, right after copying these. If it fails, give the user the findings and ask: fix them (shipped files, so the zip changes: its own issue) or make the job report-only. The job runs `npm ci`, so CI fails until a `package-lock.json` is committed: offer to create it with `npm install --package-lock-only`, or ask the user to.
- **Submitted, not listed yet:** for a theme headed to WordPress.org that isn't listed, ask in step 2 whether it's waiting for review. If so, compare "Preview the package" with the last release's zip before the PR, by content. If anything that ships changed, say what, and offer the `release:skip` label, so the latest release stays the one under review. Never upload anything.
- **Pre-submission checks:** copy the starter's `bin/presubmit/` as it is; the scripts are generic for every theme of that kind. Copy `accepted-warnings.txt` once and never overwrite it. Run `bin/presubmit/run.sh` with its Theme Check argument (`check` in the block starter, `themecheck` in the classic one) and give the user the counts, so blocking or report-only is an informed choice. A repo that already has the other kind's scripts (a classic theme with block-theme scripts, or plugin scripts) gets the right ones, through its own issue.
- **Theme name and slug:** report-only, check the name with "Name and slug" in the plugin folder's `skills/submit/theme.md` for a theme headed to WordPress.org that isn't listed yet (`https://wordpress.org/themes/<slug>/` is a 404). `name-check.sh` covers plugins only.
- **Screenshot:** report whether `screenshot.png` is 1200 × 900; a starter's placeholder screenshot left in place is a finding.
- **Code restructuring (step 6):** compare with the starter's "Theme structure", as step 6 says.

## Last: report problems with this plugin
If this run hit problems in the plugin or the standard (not in the repo), follow "Report problems with this plugin" in the rules.
