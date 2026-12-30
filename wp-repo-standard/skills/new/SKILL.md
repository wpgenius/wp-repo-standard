---
name: new
description: Start a new WordPress plugin, classic theme or block theme from the matching wpgenius starter (wordpress-plugin-boilerplate, wordpress-classic-theme-boilerplate or wordpress-block-theme-boilerplate). Asks which first, renames everything, resets the version to 1.0.0, creates the GitHub repo, applies the protected-main settings, and pushes so the first release is v1.0.0. Use when the user runs /wp-repo-standard:new or asks to start or scaffold a new plugin or theme from the boilerplate.
argument-hint: "[plugin or theme name]"
---

# /wp-repo-standard:new

Read `rules.md` in this plugin's folder first and follow it throughout. The plugin folder is `${CLAUDE_PLUGIN_ROOT}` in Claude Code; in another coding agent it's the folder that holds `rules.md` and `other-agents.md`, two levels above this file.

## 0. Plugin, classic theme or block theme?
Ask this first, unless `$ARGUMENTS` or the conversation already says:
- **Plugin:** from wpgenius/wordpress-plugin-boilerplate. Steps 1–5 below as written.
- **Block theme:** from wpgenius/wordpress-block-theme-boilerplate: templates, parts, patterns and style variations, styled from `theme.json`, edited in the Site Editor. The usual choice for a new theme.
- **Classic theme:** from wpgenius/wordpress-classic-theme-boilerplate: PHP templates, the Customizer, widgets and menus, with block editor styles. For a site or client that needs a PHP-template theme.

For a theme, follow the steps below with the changes under "Themes" at the end of this file.

## 1. Fetch and read
"Check the plugin version" in the rules, then download the standard ("Download the standard" in the rules), with `STD_KIND=block-theme` or `STD_KIND=classic-theme` for a theme.
Read `$STD/README.md`, section "Start a new plugin" (a theme starter: "Start a new theme"). It is the source of truth for the rename variables and commands, and it changes over time. Use what it says now, not what you remember.

## 2. One round of questions
`$ARGUMENTS` may already give the plugin name. Ask everything else at once:
- **Plugin name and description:** the name, plus a one-line description. The slug (main file, text domain, zip) comes from the name: show it, and when the repo or folder name differs, ask which one to change.
- **Rename values:** the options `$STD/bin/rename.sh` lists in its header comment. Read the file; don't run it from `$STD`. Ask for each one it takes, offering the values it would derive from the name. At the time of writing:
  - vendor and prefix;
  - the WordPress.org username(s) for `readme.txt` Contributors (optional; without it `readme.txt` gets a placeholder);
  - examples: *all* (the default) or *minimal* (without the daily report email, the log table and the "View details" popup). Minimal suits a plugin that won't use them.
- **Admin screens** (plugins only): *regular admin page* (recommended: PHP, no build step) or *React, with WordPress's own components* (for a live preview, options that depend on each other, or lists to reorder; it needs a build step). Say that React doesn't load faster, and that this records the choice and builds nothing yet. Skip it for a plugin without admin screens.
- **Author details:** author name and URI, and plugin URI. Never keep the boilerplate's author unless the user says so. The plugin URI must differ from the author URI (the WordPress.org upload form refuses a plugin where they are the same); offer the GitHub repo URL.
- **GitHub repo:** the owner (user or organisation) and the visibility. Say that on a private repo the "Protect main" ruleset needs a paid GitHub plan (Pro, Team or Enterprise); on GitHub Free choose public, or accept that `main` stays unprotected.
- **Folder:** where to create it. Default: next to the current folder.
- **Deploy target:** none (recommended), ftps, ssh or wporg.
- **Linked-issue rule:** on (recommended: every PR closes an issue and the changelog lists them) or off (no issue needed; the changelog uses PR titles).
- **Props Bot:** only for a public repo; worded as in "Props Bot" in the rules.
- **Requirements**, for `REQUIREMENTS.md`. Ask these in their own second call or message, so the setup answers above don't get lost:
  - what problem does it solve, and who uses it (visitors, editors, administrators, developers)?
  - which features must the first version have?
  - what should it deliberately not do?
  - does it call an outside service or need another plugin?
  - what does it store, and what should uninstall delete?

  Don't ask again what the conversation already answered. "Don't know yet" is fine: write "To decide" under that heading and go on.

If the plugin will go to WordPress.org (a `wporg` deploy target, or the user says so), run "Name check" in the rules on the name now, before anything is renamed, and report its verdict with the questions' answers. This is the cheapest point to change it.

Before creating anything, confirm the plan in one message:
- the repo `OWNER/SLUG` and its visibility;
- the settings that `setup-github.sh` will apply;
- the deploy key it will create.

## 3. Build the plugin locally
1. **Get a fresh copy.** Copy the pinned standard into the new folder without its history, never a new clone: `rsync -a --exclude=.git "$STD/" "<folder>/" && git -C "<folder>" init --quiet -b main`.
2. **Rename.** Run `bin/rename.sh` with the chosen values and `--yes`, for example:
   ```bash
   bin/rename.sh "Acme Events" --vendor Acme --prefix acme_events --description "…" --author "…" --author-uri "…" --plugin-uri "…" --contributors wporg-user --github OWNER/SLUG --full --yes
   ```
   It renames every file and string, fills in the plugin header, resets the version to 1.0.0, and empties the changelog. If the README describes a different rename step, follow the README.
   Use `--minimal` instead of `--full` if chosen, and leave out `--contributors` if the user has no WordPress.org username.
3. **Record the standard** (after the rename, which would rewrite names in it): first follow "Link to WP Repo Standard" in the rules (always, no question): the shared check and the plugin settings; the badge and the `AGENTS.md` section come in step 6. Unless the user said yes to Props Bot, delete `.github/workflows/props-bot.yml`. Then write `.github/standard-version` with "Record the standard" in the rules. Later runs of `/wp-repo-standard:adopt` use it to see what changed upstream.
4. **Hand edits.** Anything the script reports as left over, `readme.txt` (description, FAQ, and Contributors if it's still the placeholder: delete the line for a private plugin, or for a public one that isn't going to WordPress.org, or where that isn't known; for one that is, ask for the username, because the directory needs it). For a private plugin, also remove the lines in `readme.txt` that call the source code public. Replace the starter's author in `.wordpress-org/blueprints/blueprint.json`. Regenerate the `.pot` file (`composer install && composer make-pot`): after `--minimal` it still has the removed examples' text. Then run `npm ci && npm run format && npm run build`, as `bin/rename.sh` asks, and commit the result. If Composer or npm can't run here, give the user those commands, and say so in the report.
5. **Version check.** Confirm the header `Version:`, the `*_VERSION` constant and `Stable tag:` all say `1.0.0`, and that `readme.txt` "Tested up to" is the latest WordPress (Plugin Check in CI fails otherwise).
6. **Write a README.** Replace `README.md` with a short one for this plugin: name, the badges from "README badges" in the rules, description, a "Development" pointer and "How changes ship". Keep the boilerplate's developer notes where they still apply. In what you keep, check that constant names match the code and that links to sections still lead somewhere.
   - **Public repo:** keep a "Try it in your browser" link to `https://playground.wordpress.net/?blueprint-url=https://raw.githubusercontent.com/OWNER/SLUG/main/.wordpress-org/blueprints/blueprint.json`. It works from the first release on.
   - **Private repo:** leave the Playground link out (Playground can't download a private release). The blueprint file can stay; it isn't shipped.
   - Remove the boilerplate's `.wordpress-org/screenshot-*` files, or replace them with this plugin's. Without screenshots, remove the `== Screenshots ==` section from `readme.txt` too.
   - **WordPress skills:** keep `.claude/skills/wp-plugin-development`. Keep `.claude/skills/wp-plugin-directory-guidelines` for a public plugin or a `wporg` deploy target. Otherwise remove it everywhere: the folder (Claude Code asks before deleting under `.claude/`; if that's refused, give the user the command), its name in `SKILLS` in `.github/workflows/agent-skills-sync.yml` (or the monthly sync brings it back), its row in `.claude/skills/README.md` and its line in `AGENTS.md`. The pre-submission scripts can stay, but their name check needs that skill: say so in `AGENTS.md`.
   - **Requirements and agent files:** as "Requirements and agent files" in the rules. Fill `REQUIREMENTS.md` with the answers from step 2, with no prompt in brackets left. Read `AGENTS.md` once after the rename, and remove anything this plugin doesn't have. Both exist after `bin/rename.sh`; if the pinned starter doesn't have them, write them. `AGENTS.md` also gets its "Repo standard" section.
   - **Admin screens** (plugins that have any): write the choice in `REQUIREMENTS.md` under "Must-have features" ("Admin screens: regular PHP pages" or "Admin screens: React, with WordPress's own components"). Add an "Admin screens" section of at most eight lines to `AGENTS.md`, taken from `admin-screens.md` in the plugin folder: the choice, and the layout and saving rules; for React also the setup and pitfalls that fit the plugin's lowest WordPress version. With React, say in the report that the boilerplate's PHP settings page stays until the React screen is built, in its own issue.
7. **Check:**
   - No leftover boilerplate names (anything unintended is a miss; the skills' own examples are fine, so they're left out):
     ```bash
     grep -rIn -e wordpress-plugin-boilerplate -e 'Plugin boilerplate for WordPress' -e '"author": "wpgenius"' -ie myplugin --exclude-dir={.git,vendor,node_modules,skills} --exclude={rename.sh,standard-version} .
     ```
     `bin/rename.sh` is left out because it holds the starter's names on purpose.
   - `php -l` passes on all PHP files.
   - The package looks right:
     run "Preview the package" from the rules (after `git add -A`, so the new files count).

## 4. Create the repo, protect it, then push
Do it in this order, so the first release runs with the deploy key already in place. Creating the repo and applying settings need the GitHub CLI as an admin of the owner; without it, follow "Where it runs" in the rules: give the user these commands to run themselves.
1. **Create the empty repo:**
   ```bash
   gh repo create OWNER/SLUG --private
   ```
   Use `--public` if chosen, and no `--source`.
2. **Apply the settings:**
   ```bash
   bin/setup-github.sh OWNER/SLUG --linked-issue on   # or off, as chosen
   ```
3. **Push the first commit.** This is the one allowed direct push to `main`: the repo is new and the user is an admin.
   ```bash
   git add -A
   git commit -m "Start <Name> from wordpress-plugin-boilerplate"
   git remote add origin git@github.com:OWNER/SLUG.git
   git push -u origin main
   ```
4. **Deploy target.** If one was chosen, set `DEPLOY_METHOD` and list the `gh secret set` commands the user needs.

## 5. Report
The first push triggers the Release workflow, which publishes **v1.0.0** ("Initial release"). Check it once with:
```bash
gh run list --repo OWNER/SLUG --workflow release.yml --limit 1
```
Give the release URL, or the error.

Then remind the user that every further change goes issue → branch → PR, and that `/wp-repo-standard:security changes` reviews a branch for security holes before its PR.

## Themes
The same steps, with these differences. Where they don't say, follow the theme starter's README ("Start a new theme"), as it is now.
- **Questions (step 2):** the theme name and a one-line description; what `$STD/bin/rename.sh --help` lists (prefix, author, author URI, theme URI, WordPress.org contributors, GitHub repo); the GitHub owner and visibility; the folder, named after the theme's slug (WordPress.org and Theme Check expect the folder, slug and text domain to match); the deploy target: none (recommended), ftps or ssh. Never `wporg`: WordPress.org themes are updated by uploading the release zip (see `/wp-repo-standard:submit`). There are no examples to choose.
- **Name check:** if the theme will go to WordPress.org, check the name with "Name and slug" in the plugin folder's `skills/submit/theme.md` (no "WordPress", "Theme" or "Twenty"; a free slug) before renaming. `name-check.sh` covers plugins only.
- **Rename (step 3.2):** `bin/rename.sh "Acme Studio" --description "…" --author "…" --author-uri "…" --theme-uri "…" --contributors wporg-user --github OWNER/SLUG --yes`. The theme URI must differ from the author URI. The classic starter's script also renames the class files in `includes/` and gives the classes the prefix with capitals (`Acme_Journal_Setup` for `acme_journal`); the block starter's renames the slug inside block markup, pattern slugs and `theme.json`. Use the script; never rename by hand.
- **Hand edits (step 3.4):** `style.css` (description, tags that fit the theme) and `readme.txt` (description, FAQ, Copyright and Resources); a new `screenshot.png` (1200 × 900), from your own artwork with `bin/screenshot.sh` or a capture of the theme; `composer make-pot`.
- **Version check (step 3.5):** the `style.css` `Version:` is `1.0.0`, and "Tested up to" in `style.css` and `readme.txt` is the latest WordPress.
- **README (step 3.6):** keep the starter's "Theme structure" and "Local development" notes where they apply. Keep the starter's `.claude/skills/` (`wp-block-themes` and `wp-patterns` for a block theme, `wp-patterns` for a classic one); `AGENTS.md` lists them.
- **Requirements (step 2):** ask what kind of site it's for, which templates, patterns and style variations the first version needs, and what belongs in a plugin instead.
- **Check (step 3.7):** grep for the starter's names (`wordpress-block-theme-boilerplate` or `wordpress-classic-theme-boilerplate`, and their display names) instead of the plugin ones, also with `--exclude={rename.sh,standard-version}`. Run the theme's own Theme Check with `bin/presubmit/run.sh` (the argument for Theme Check only is in its header comment: `check` in the block starter, `themecheck` in the classic one) and say what it needs first.
- **Commit message (step 4.3):** "Start <Name> from wordpress-block-theme-boilerplate" (or `-classic-`). `bin/setup-github.sh OWNER/SLUG --linked-issue on|off` works the same.
- **Report (step 5):** the first push publishes v1.0.0 with the theme zip; the version comes from `style.css`.

## Last: report problems with this plugin
If this run hit problems in the plugin or the standard (not in the repo), follow "Report problems with this plugin" in the rules.
