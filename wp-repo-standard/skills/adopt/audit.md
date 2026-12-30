# Audit checklist

Read-only: change nothing while auditing. Run each check from the repo's root, with `$STD` from "Download the standard" in the rules. Then report the results to the user in these sections, in this order.

## 1. Type and layout
```bash
for f in $(find . -maxdepth 1 -name '*.php' | sort); do head -n 30 "$f" | grep -qiE '^[[:space:]/*#@]*Plugin Name:' && echo "plugin: ${f#./}"; done
head -n 30 style.css 2>/dev/null | grep -qiE '^[[:space:]/*#@]*Theme Name:' && echo "theme: style.css"
```
- A root `.php` file with `Plugin Name:` means a **plugin**, and that file is the main file. Otherwise `style.css` with `Theme Name:` means a **theme**.
- If neither is in the root, look one level deeper:
  ```bash
  grep -rliE --include='*.php' --include=style.css --exclude-dir={.git,.claude,vendor,node_modules} '^[[:space:]/*#@]*(Plugin|Theme) Name:' . | head -n 5
  ```
  A hit means **not root layout**: the release scripts need the plugin or theme at the repo root. No hit at all means it isn't a WordPress plugin or theme.
- **A theme: block or classic?**
  ```bash
  { [ -f templates/index.html ] || [ -f block-templates/index.html ]; } && echo "block theme" || echo "classic theme"
  ```
  A block theme has `templates/index.html` (older ones `block-templates/`); a classic theme has PHP templates, even with a `theme.json` (a hybrid counts as classic). **For a theme, download the standard again now** with `STD_KIND=block-theme` or `STD_KIND=classic-theme` ("Download the standard" in the rules) and use that `$STD` for the rest of the audit and for adopt: the matching theme starter has the same workflows and repo settings as the plugin boilerplate, plus the theme's own CI, pre-submission checks and skills. Say which starter you compared with.

## 2. Slug (the zip folder name)
```bash
git remote get-url origin
grep -m1 -iE '^[[:space:]/*#@]*Text Domain:' MAIN_FILE
```
- Take `OWNER/REPO` from the github.com remote URL (https or ssh form, without `.git`).
- The repo name works as the slug if it's lowercase letters, digits and hyphens, and equals the Text Domain (when there is one). Otherwise the repo variable `PLUGIN_SLUG` must be set to the Text Domain.

## 3. Versions
```bash
grep -m1 -iE '^[[:space:]/*#@]*Version:' MAIN_FILE
git tag --list 'v*' --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1
git tag --list | grep -vE '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 5
```
- The header `Version:` must be `X.Y.Z`. If it isn't, the first automatic release falls back to 1.0.0 unless it is fixed.
- **No `vX.Y.Z` tag:** the first merge after setup releases `v<header version>` ("Initial release").
- **With a tag:** the next release is its patch bump (or minor/major by label), and only on a merge that changes the zip. If the header version is *ahead* of that next version, warn: the user must choose how to line them up (a `release:minor`/`release:major` label on the PR, or correcting the header).
- Other tags are ignored by the release workflow; mention them.

## 4. readme.txt
```bash
grep -iE '^(Stable tag|Tested up to):' readme.txt; grep -c '^== Changelog ==' readme.txt
curl -fsS --max-time 10 https://api.wordpress.org/core/version-check/1.7/ | grep -oE '"current":"[0-9]+\.[0-9]+' | head -n 1
```
- Missing `readme.txt`: the release writes the changelog there, so one must be created.
- **Plugin:** needs `Stable tag:` and `== Changelog ==`. **Theme:** needs `== Changelog ==` only.
- **Plugin headed to WordPress.org:** the main file's `Plugin URI:` must differ from `Author URI:`; the WordPress.org upload form refuses a plugin where they are the same. If they match, suggest the repo or product page as the Plugin URI.
- `Tested up to:` older than the latest WordPress (the `curl` result) makes Plugin Check in the tooling group fail until it's bumped after testing. Missing entirely also fails it, for plugins.
- **Plugin header:** `grep -m1 -iE '^[[:space:]/*#@]*Tested up to:' MAIN_FILE`. Plugin Check rejects "Tested up to" in a plugin's main file (`plugin_header_tested_up_to_not_allowed`): it belongs in `readme.txt` only. A hit becomes an adopt change: remove the line from the header. Themes are the other way round: "Tested up to" goes in `style.css` (and `readme.txt`), so leave it there.

## 5. Standard files
**Recorded standard** (repos adopted with plugin 1.1.17 or later have `.github/standard-version`):
```bash
OLD=$(grep -oE '^[0-9a-f]{40}' .github/standard-version 2>/dev/null | head -n 1)
if [ -z "$OLD" ]; then echo "no recorded standard"
elif [ "$OLD" = "$STD_SHA" ]; then echo "recorded standard is the pinned one: nothing new upstream"
else
  FROM=$(sed -nE 's/^# source: ([A-Za-z0-9._-]+\/[A-Za-z0-9._-]+)$/\1/p' .github/standard-version | head -n 1); FOUND=
  for r in "${FROM:-$STD_REPO}" "$STD_REPO" wpgenius/wordpress-plugin-boilerplate; do
    git -C "$STD" fetch --quiet --depth 1 "https://github.com/$r.git" "$OLD" 2>/dev/null && { FOUND=$r; break; }
  done
  if [ -z "$FOUND" ]; then echo "could not fetch the recorded standard $OLD"; OLD=
  elif [ "$FOUND" != "$STD_REPO" ]; then echo "recorded against another starter: $FOUND"
  else git -C "$STD" diff --name-status "$OLD" "$STD_SHA"; fi
fi
```
**Recorded against another starter** (a theme adopted before the theme starters existed): a list of changes between two different starters would mislead. Compare the files directly instead, with section 6's name swap. If they already match, only the record is wrong: write it again in this run. `$OLD` still helps the ignore-file merge tell the old standard's rules from the repo's own.

The list is every file the standard changed since this repo last took it, tooling files included. For each one the repo has: a file copied as-is is replaced; a fitted file (`ci.yml`, `composer.json`, `phpcs.xml.dist`, `phpstan.neon.dist`, `package.json`, community files and the like) gets that change carried over by hand, shown by `git -C "$STD" diff "$OLD" "$STD_SHA" -- <file>`; a merged file is merged again. With no record, use the comparison in section 6.

```bash
for f in .github/workflows/release.yml .github/workflows/deploy.yml .github/workflows/linked-issue.yml \
  .github/scripts/lib.sh .github/scripts/release-plan.sh .github/scripts/stamp-version.sh \
  .github/dependabot.yml bin/setup-github.sh .gitignore .distignore; do
  if [ ! -f "$STD/$f" ]; then echo "not in standard  $f"; elif [ ! -f "$f" ]; then echo "missing          $f"
  elif cmp -s "$STD/$f" "$f"; then echo "same             $f"; else echo "differs          $f"; fi
done
```
The links to WP Repo Standard, and what the repo recorded about them:
```bash
grep -oE 'wp-repo-standard/linked-issue@[0-9a-f]{40} # v[0-9.]+' .github/workflows/linked-issue.yml 2>/dev/null || echo "linked-issue.yml: no shared check"
grep -E '^# (plugin version|shared check|badge|plugin settings|props bot):' .github/standard-version 2>/dev/null || echo "nothing recorded"
grep -q 'Built_with-WP_Repo_Standard' README.md 2>/dev/null && echo "badge: in the README" || echo "badge: not in the README"
grep -q '"wp-repo-standard@wpgenius"' .claude/settings.json 2>/dev/null && echo "plugin settings: there" || echo "plugin settings: not there"
grep -rlE 'uses: +WordPress/props-bot-action' .github/workflows 2>/dev/null | sed 's/^/props bot: /'
```
With the shared check, `linked-issue.yml` always shows `differs`: that's expected. A shared-check version newer than the recorded plugin version is the update notice this run answers.

The workflows, scripts and setup script are copied as-is; `dependabot.yml` and the two ignore files are merged. `differs` on an already-adopted repo means the standard has moved on, or (for merged files) that the repo has its own additions: check which.

WordPress skills for coding agents (copied as whole folders):
```bash
for d in $(cd "$STD" && find .claude/skills -mindepth 1 -maxdepth 1 -type d | sort); do
  if [ ! -d "$d" ]; then echo "missing          $d"
  elif diff -rq "$STD/$d" "$d" >/dev/null; then echo "same             $d"; else echo "differs          $d"; fi
done
[ ! -f .github/workflows/agent-skills-sync.yml ] && grep -qs 'Agent skills sync' .claude/skills/README.md && echo "sync sentence    .claude/skills/README.md names a workflow this repo doesn't have"
```
`wp-plugin-development` goes in every plugin repo. `wp-plugin-directory-guidelines` goes in public plugins and plugins deployed to WordPress.org. A theme gets its starter's skills instead (`wp-block-themes` and `wp-patterns` for a block theme, `wp-patterns` for a classic one), which this loop lists when `$STD` is the theme starter.

Requirements and agent files:
```bash
for f in REQUIREMENTS.md AGENTS.md CLAUDE.md; do
  if [ -L "$f" ]; then echo "symlink  $f -> $(readlink "$f")"; elif [ -f "$f" ]; then echo "present  $f ($(wc -l < "$f" | tr -d ' ') lines)"; else echo "missing  $f"; fi
done
[ -f CLAUDE.md ] && [ ! -L CLAUDE.md ] && { grep -q '^@\(\./\)\{0,1\}AGENTS\.md' CLAUDE.md && echo "CLAUDE.md imports AGENTS.md" || echo "CLAUDE.md does not import AGENTS.md"; }
[ -f AGENTS.md ] && { grep -q '\.claude/skills/' AGENTS.md && echo "AGENTS.md points to the skills" || echo "AGENTS.md does not point to the skills"; }
```
These belong to the project: never compare them with the standard's or replace them, also when the recorded-standard list above names them. A present file is only extended ("Requirements and agent files" in the rules): read it for missing headings or sections, and a symlinked `CLAUDE.md` is fine as it is. All complete means no issue and no change. Read what's there now, so nothing gets repeated.

## 6. Optional groups
```bash
for f in .github/workflows/ci.yml composer.json phpcs.xml.dist phpcs-security.xml.dist phpstan.neon.dist tests/phpstan/bootstrap.php phpunit.xml.dist \
  $(cd "$STD" && ls bin/presubmit/*.sh bin/presubmit/*.php 2>/dev/null | grep -vE '/(plugin)\.php$') bin/asset-guard.js bin/validate-theme-json.mjs \
  package.json .nvmrc .editorconfig .env.example docker-compose.yml \
  CONTRIBUTING.md SECURITY.md .github/pull_request_template.md .github/ISSUE_TEMPLATE/bug_report.yml \
  .github/ISSUE_TEMPLATE/feature_request.yml .github/ISSUE_TEMPLATE/config.yml .wordpress-org/blueprints/blueprint.json; do
  [ -f "$STD/$f" ] || continue
  if [ ! -f "$f" ]; then echo "missing  $f"; elif cmp -s "$STD/$f" "$f"; then echo "same     $f"; else echo "differs  $f"; fi
done
for f in bin/presubmit/plugin.php bin/presubmit/accepted-warnings.txt; do
  [ -f "$STD/$f" ] && [ -d bin/presubmit ] && { [ -f "$f" ] && echo "present  $f" || echo "missing  $f"; }
done
git ls-files '*.json' | grep -E '(blueprint|playground)[^/]*\.json$' | sed 's/^/blueprint found  /'
[ -f .github/workflows/agent-skills-sync.yml ] && echo "present  agent-skills-sync.yml: $(grep -m1 'SKILLS:' .github/workflows/agent-skills-sync.yml)"
```
- **README links to files that aren't there** (`LICENSE`, a blueprint path in a Playground link) are a finding: point them to the right file, or remove them.
- **A blueprint somewhere else** than `.wordpress-org/blueprints/` is this repo's demo: keep it where it is and don't add a second one.
- **`agent-skills-sync.yml`** is reported only when the repo has it. Then compare it with the standard's: take changes, but keep the `SKILLS` list equal to the skills in this repo's `.claude/skills/`. It needs "Allow GitHub Actions to create and approve pull requests" (Settings → Actions → General); tell the user.
- **Tooling the standard doesn't have** (for example PHPStan or a CSS lint in a block theme) is the repo's own: keep it and its CI jobs.
- **Copied unchanged** (every `bin/presubmit/*.sh` and `*.php` the standard has except `plugin.php`, and `bin/asset-guard.js`): `differs` means take the standard's file. For a theme these come from its starter (the block starter's `theme-*.php`, the classic starter's `activate.php`, `content.php` and `theme-check.php`), so a theme never gets the plugin scripts. `bin/presubmit/plugin.php` (plugins only) and `bin/presubmit/accepted-warnings.txt` are per project: only report them missing.
- **Fitted files differ by design**, because they carry the plugin's names and its own steps. When section 5 has a recorded standard, its list says which changed upstream. Without one, compare with the boilerplate's names swapped for the plugin's, so only real standard changes are left (set `SLUG` to the Text Domain and `PREFIX` to the plugin's prefix):
  ```bash
  SLUG=acme-events PREFIX=acme_events
  UPPER=$(printf %s "$PREFIX" | tr '[:lower:]' '[:upper:]')
  case "${STD_KIND:-plugin}" in block-theme) OLD=wordpress-block-theme-boilerplate ;; classic-theme) OLD=wordpress-classic-theme-boilerplate ;; *) OLD=wordpress-plugin-boilerplate ;; esac
  OLD_=$(printf %s "$OLD" | tr - _); OLDU=$(printf %s "$OLD_" | tr '[:lower:]' '[:upper:]')
  swap() { sed -e "s/$OLD/$SLUG/g" -e "s/$OLDU/$UPPER/g" -e "s/$OLD_/$PREFIX/g" -e "s/MYPLUGIN/$UPPER/g" -e "s/myplugin/$PREFIX/g" -e "s/MYTHEME/$UPPER/g" -e "s/mytheme/$PREFIX/g" "$1"; }
  diff <(swap "$STD/$f") "$f"   # for each fitted file f that differs
  ```
  Lines that still differ only by namespace or class prefix (`WPGenius\MyPlugin`, or the classic starter's `MyTheme_`, against the project's), by the display name or description, or by the plugin's own CI steps and paths are adaptations, not changes to carry over.
Group them for the user: **tooling** (CI, coding standards, static analysis, tests, local Docker), **community files**, and the **Playground demo** (public plugins with a release only).

## 7. Code shape
What the tooling group and `.distignore` must adapt to. The boilerplate's own layout is: block sources in `blocks/` compiled into a committed `build/`, integration tests in `tests/Integration`, and no other plugins' classes.
```bash
find blocks -name block.json -maxdepth 3 2>/dev/null | head -n 5
ls -d build 2>/dev/null; grep -s '"build"' package.json
ls -d tests/Unit phpunit.xml.dist tests/Integration phpunit-integration.xml.dist 2>/dev/null
grep -rlIE --include='*.php' --exclude-dir={vendor,node_modules,.git,.claude} 'Elementor\\|\bWC_|WooCommerce|\bacf_|ACF' . | head -n 5
grep -s '"node"' package.json; node -v 2>/dev/null
```
Report each:
- **Blocks:** `block.json` under `blocks/` with no `build/` and no `build` script means **plain blocks** whose runtime files live in `blocks/`. The standard `.distignore` ships `blocks/`, but the repo's own may still have a `/blocks` line (older standards did): `grep -nE '^/?blocks/?$' .distignore`. With it, this plugin ships without its blocks (step 4).
- **Build step:** none means the tooling's block-build CI job and the `build`/`start` npm scripts don't apply.
- **Unit tests:** no `tests/Unit` and no `phpunit.xml.dist` means the tooling's `composer test` step, the PHPUnit dev dependencies and the test bootstrap don't apply.
- **Integration tests:** none means the tooling's integration job and the `env`/`test:integration` scripts and `@wordpress/env` don't apply.
- **Integrations:** code that extends Elementor, WooCommerce or ACF classes makes PHPStan report "class not found" for them until stubs are added (step 4).
- **Asset guard:** `find build -name '*.asset.php' -exec grep -L ABSPATH {} + 2>/dev/null` lists generated asset files without the `ABSPATH` guard (repos built before the standard had `bin/asset-guard.js`). Any hit: add the asset guard and its `postbuild` step (step 4), rebuild, and commit `build/`.
- **Node:** compare `node -v` with the standard's `engines` (in `$STD/package.json`) and with the repo's own; the stricter one counts (`@wordpress/scripts` needs 20.19+ or 22.12+). An older Node makes `npm run lint` crash (for example ERR_REQUIRE_ESM on Node 22.10).

## 8. Ignored files the plugin may need
The package preview only sees what git would commit, so a file wrongly ignored by an old rule (for example an unanchored `vendor/` that also hides `assets/vendor/`) is missing from every release and nothing else catches it. Run this now and again after merging `.gitignore` in step 4:
```bash
git ls-files --others --ignored --exclude-standard --directory | grep -vE '^(vendor|node_modules)/|(^|/)\.|\.(log|cache)$' | head -n 30
```
- Anything under runtime folders (`assets/`, `includes/`, `src/`, `blocks/`, `build/`, `languages/`, `templates/`) is almost certainly needed: warn, and find the rule with `git check-ignore -v <path>`.
- Root `vendor/` is fine while Composer is dev-only. If `composer.json` has runtime `require` packages besides `php`, `vendor/` must ship: say so.

## 9. Other workflows
```bash
for f in $(find .github/workflows -maxdepth 1 \( -name '*.yml' -o -name '*.yaml' \) 2>/dev/null | sort); do [ -f "$STD/$f" ] || echo "$f: $(sed -nE 's/^name:[[:space:]]*(.*)/\1/p' "$f" | head -n 1)"; done
```
Workflows that aren't in the standard. An old release or deploy workflow must go, or every change would be released twice.

## 10. GitHub settings
Only if the GitHub CLI is available (see "Where it runs" in the rules); otherwise say this part was skipped.
```bash
gh api repos/OWNER/REPO --jq '{visibility, fork, parent: .parent.full_name, admin: .permissions.admin, squash: .allow_squash_merge, merge_commit: .allow_merge_commit, rebase: .allow_rebase_merge}'
gh api repos/OWNER/REPO/rulesets --jq '[.[].name]'
gh api repos/OWNER/REPO/branches/main/protection --silent 2>/dev/null && echo "classic branch protection: yes" || echo "classic branch protection: no"
gh label list --repo OWNER/REPO --search release:
gh variable list --repo OWNER/REPO
gh secret list --repo OWNER/REPO
gh release list --repo OWNER/REPO --limit 20
```
- `DEPLOY_ENABLED`, `DEPLOY_METHOD` and `WPORG_AUTO_DEPLOY` in the variables: report them. `DEPLOY_ENABLED=true` with `DEPLOY_METHOD=wporg` and no `WPORG_AUTO_DEPLOY=true` is a finding when the repo's `release.yml` doesn't mention `WPORG_AUTO_DEPLOY` (adopt, "Already on the standard?").
- `REQUIRE_LINKED_ISSUE` in the variables: report it. Not set means the linked-issue rule is on; `false` means off (the check always passes and the changelog uses PR titles); anything else means on.
- `"fork": true`: releases are skipped in forks, unless the variable `RELEASE_ON_FORK` is `true`. Report the parent and that variable; adopt asks what this fork is for.
- Secret values are never readable; the list shows names only.
- Note draft releases: one named like a future version would clash with it.
- `"visibility": "private"` matters for step 7 of adopt: rulesets on private repos need a paid GitHub plan.
