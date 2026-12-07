---
name: new
description: Start a new WordPress plugin from wordpress-plugin-boilerplate. Renames everything, resets the version to 1.0.0, creates the GitHub repo, applies the protected-main settings, and pushes so the first release is v1.0.0. Use when the user runs /wp-repo-standard:new or asks to start or scaffold a new plugin from the boilerplate.
argument-hint: "[plugin name]"
---

# /wp-repo-standard:new

Read `rules.md` in this plugin's folder first and follow it throughout. The plugin folder is `${CLAUDE_PLUGIN_ROOT}` in Claude Code; in another coding agent it's the folder that holds `rules.md` and `AGENTS.md`, two levels above this file.

The boilerplate is a plugin, so this command makes plugins. For a theme, build the theme first, then run `/wp-repo-standard:adopt` in its repo.

## 1. Fetch and read
Download the standard ("Download the standard" in the rules).
Read `$STD/README.md`, section "Start a new plugin". It is the source of truth for the rename variables and commands, and it changes over time. Use what it says now, not what you remember.

## 2. One round of questions
`$ARGUMENTS` may already give the plugin name. Ask everything else at once:
- **Plugin name and description:** the name, plus a one-line description.
- **Rename values:** the options `$STD/bin/rename.sh` lists in its header comment. Read the file; don't run it from `$STD`. Ask for each one it takes, offering the values it would derive from the name. At the time of writing:
  - vendor and prefix;
  - the WordPress.org username(s) for `readme.txt` Contributors (optional; without it `readme.txt` gets a placeholder);
  - examples: *all* (the default) or *minimal* (without the daily report email, the log table and the "View details" popup). Minimal suits a plugin that won't use them.
- **Author details:** author name and URI, and plugin URI. Never keep the boilerplate's author unless the user says so. The plugin URI must differ from the author URI (the WordPress.org upload form refuses a plugin where they are the same); offer the GitHub repo URL.
- **GitHub repo:** the owner (user or organisation) and the visibility. Say that on a private repo the "Protect main" ruleset needs a paid GitHub plan (Pro, Team or Enterprise); on GitHub Free choose public, or accept that `main` stays unprotected.
- **Folder:** where to create it. Default: next to the current folder.
- **Deploy target:** none (recommended), ftps, ssh or wporg.
- **Linked-issue rule:** on (recommended: every PR closes an issue and the changelog lists them) or off (no issue needed; the changelog uses PR titles).

Before creating anything, confirm the plan in one message:
- the repo `OWNER/SLUG` and its visibility;
- the settings that `setup-github.sh` will apply;
- the deploy key it will create.

## 3. Build the plugin locally
1. **Get a fresh copy.** Copy the pinned standard into the new folder without its history, never a new clone: `rsync -a --exclude=.git "$STD/" "<folder>/" && git -C "<folder>" init --quiet -b main`.
2. **Rename.** Run `bin/rename.sh` with the chosen values and `--yes`, for example:
   ```bash
   bin/rename.sh "Acme Events" --vendor Acme --prefix acme_events --description "…" --author "…" --author-uri "…" --contributors wporg-user --github OWNER/SLUG --full --yes
   ```
   It renames every file and string, fills in the plugin header, resets the version to 1.0.0, and empties the changelog. If the README describes a different rename step, follow the README.
   Use `--minimal` instead of `--full` if chosen, and leave out `--contributors` if the user has no WordPress.org username.
3. **Record the standard** (after the rename, which would rewrite names in it): `git -C "$STD" log -1 --format='%H%n# wp-repo-standard pinned standard, %cs' > .github/standard-version`. Later runs of `/wp-repo-standard:adopt` use it to see what changed upstream.
4. **Hand edits.** Anything the script reports as left over, `readme.txt` (description, FAQ, and Contributors if it's still the placeholder), and regenerate the `.pot` file (`composer make-pot`) if Composer is set up.
5. **Version check.** Confirm the header `Version:`, the `*_VERSION` constant and `Stable tag:` all say `1.0.0`, and that `readme.txt` "Tested up to" is the latest WordPress (Plugin Check in CI fails otherwise).
6. **Write a README.** Replace `README.md` with a short one for this plugin: name, the badges from "README badges" in the rules, description, a "Development" pointer and "How changes ship". Keep the boilerplate's developer notes where they still apply.
   - **Public repo:** keep a "Try it in your browser" link to `https://playground.wordpress.net/?blueprint-url=https://raw.githubusercontent.com/OWNER/SLUG/main/.wordpress-org/blueprints/blueprint.json`. It works from the first release on.
   - **Private repo:** leave the Playground link out (Playground can't download a private release). The blueprint file can stay; it isn't shipped.
   - Remove the boilerplate's `.wordpress-org/screenshot-*` files, or replace them with this plugin's.
   - **WordPress skills:** keep `.claude/skills/wp-plugin-development`. Keep `.claude/skills/wp-plugin-directory-guidelines` for a public plugin or a `wporg` deploy target, and remove it otherwise. If this run isn't in Claude Code, or the user says the team uses another coding agent, add the `AGENTS.md` pointer from "WordPress skills in other coding agents" in the rules.
7. **Check:**
   - No leftover boilerplate names (anything unintended is a miss):
     ```bash
     grep -rIn -e wordpress-plugin-boilerplate -e 'Plugin boilerplate for WordPress' -ie myplugin --exclude-dir={.git,vendor,node_modules} .
     ```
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

Then remind the user that every further change goes issue → branch → PR.

## Last: report problems with this plugin
If this run hit problems in the plugin or the standard (not in the repo), follow "Report problems with this plugin" in the rules.
