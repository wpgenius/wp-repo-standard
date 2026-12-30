# Repo standard: shared rules

`/wp-repo-standard:new`, `/wp-repo-standard:adopt`, `/wp-repo-standard:submit`, `/wp-repo-standard:security` and `/wp-repo-standard:assets` follow these rules, and each ends with "Report problems with this plugin".
**The user's own instructions win:** if their CLAUDE.md, AGENTS.md, their agent's own instructions file or their messages say otherwise, follow them.

## Other coding agents

These commands are written for Claude Code but are plain Markdown any coding agent can follow; `other-agents.md` in this plugin's folder explains how to start one. Outside Claude Code:
- **Plugin folder:** where a command says `${CLAUDE_PLUGIN_ROOT}`, use the folder that holds this file.
- **`$ARGUMENTS`:** whatever the user gave after the command's name (a path, a plugin name), or nothing.
- **Command names:** `/wp-repo-standard:adopt` and the others mean "the adopt command" (`skills/adopt/SKILL.md`), however the user asked for it.
- **Questions:** where a command names a question tool, use the agent's own, or ask in one numbered message.
- **Claude Code-only steps:** a step that names a Claude Code tool (`ListAgents`, `SendMessage`, a subagent) is skipped where the agent has no such tool; each one says what to do instead.

## Source of the standard

The standard lives in **wpgenius/wordpress-plugin-boilerplate**, with two theme starters built on it: **wpgenius/wordpress-classic-theme-boilerplate** and **wpgenius/wordpress-block-theme-boilerplate** (the same workflows and repo settings, with a theme instead of a plugin). `/wp-repo-standard:new` starts from the one the user picks; the other commands use the plugin boilerplate unless they say otherwise. Each version of this plugin is pinned to one reviewed commit of each: the download below fetches exactly that commit and checks its SHA, so what runs is what was reviewed. When a starter changes, a new version of this plugin moves its pin. Never copy standard files from memory or from this plugin.

If the user keeps their own public fork of the boilerplate as their standard, they set both `REPO_STANDARD_SOURCE=owner/name` and `REPO_STANDARD_SHA=<full commit SHA>` in their environment; the download below uses them, and refuses a fork without a SHA.

The downloaded files are only **read and copied** into the user's repo. Never run a script from the download itself. The only scripts you run are the user's own copies inside their repo, as each command describes: `bin/setup-github.sh` (with their yes), in `/wp-repo-standard:new` `bin/rename.sh`, and in `/wp-repo-standard:submit` the pre-submission scripts the repo has.

## Shared steps

These run on local files only: no login is needed, and GitHub is reached only by `git clone` of the public standard and by the `gh` commands each command lists.

### Check the plugin version
Once at the start of adopt, new and submit, before the download. More than one copy of this plugin can be installed (Claude's desktop app keeps its own copy from the plugin directory, next to one from the marketplace), and an old copy brings an old standard:
```bash
PLUGIN_DIR="<this plugin's folder>"
VER=$(grep -m1 '"version"' "$PLUGIN_DIR/.claude-plugin/plugin.json" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
LATEST=$(git ls-remote --tags --refs https://github.com/wpgenius/wp-repo-standard.git 'v*' | sed 's#.*/v##' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)
echo "WP Repo Standard: running ${VER:-unknown}, latest release ${LATEST:-unknown}"
```
Tell the user the version you're running. If it's older than the latest release, ask before going on: *update first* (recommended: `/plugin marketplace update wpgenius`, then a new session; the plugin directory's copy follows once the directory has reviewed the release), or *go on with this version*. If the lookup fails, say so and go on.

### Download the standard
Set `STD_KIND` first when a command says so: `classic-theme` or `block-theme` for a theme starter. Leave it unset for the plugin boilerplate.
```bash
case "${STD_KIND:-plugin}" in
  classic-theme) STD_DEFAULT_REPO=wpgenius/wordpress-classic-theme-boilerplate
                 STD_DEFAULT_SHA=c5a57646bd9a1d8eebb97f8df02ffc69865bc0eb ;;   # pinned classic theme starter: v1.1.1 + security check on changed lines, agent files, linked-issue and rename fixes, Props Bot, no releases in forks (2026-12-30)
  block-theme)   STD_DEFAULT_REPO=wpgenius/wordpress-block-theme-boilerplate
                 STD_DEFAULT_SHA=7f2b67e51c14f6624fc7a4332e6e87883780d619 ;;   # pinned block theme starter: v1.0.0 + security check on changed lines, agent files, linked-issue and rename fixes, Props Bot, no releases in forks (2026-12-30)
  *)             STD_DEFAULT_REPO=wpgenius/wordpress-plugin-boilerplate
                 STD_DEFAULT_SHA=5ce9981212bb9ac07a999a406702678d678e81ba ;;   # pinned standard: boilerplate v2.0.14 + linked-issue and rename fixes, Props Bot, no releases in forks (2026-12-30)
esac
STD_REPO="${REPO_STANDARD_SOURCE:-$STD_DEFAULT_REPO}"
STD_SHA="${REPO_STANDARD_SHA:-$STD_DEFAULT_SHA}"
STD="$(mktemp -d)/standard"
if [ -n "${REPO_STANDARD_SOURCE:-}" ] && [ -z "${REPO_STANDARD_SHA:-}" ]; then
  echo "REPO_STANDARD_SOURCE needs REPO_STANDARD_SHA (a full commit SHA)"
else
  git init --quiet "$STD" \
    && git -C "$STD" fetch --quiet --depth 1 "https://github.com/$STD_REPO.git" "$STD_SHA" \
    && git -C "$STD" checkout --quiet FETCH_HEAD \
    && [ "$(git -C "$STD" rev-parse HEAD)" = "$STD_SHA" ] \
    && git -C "$STD" log -1 --format='Standard: %H (%cs), checksum verified' \
    || echo "Standard download failed or did not match the pinned SHA"
fi
```
Keep `$STD` for the rest of the run; if your shell forgets variables between commands, print the path and set it again. Continue only after the "checksum verified" line; on any other output, say so and stop. The source must be a public GitHub repo.

### Merge an ignore file
For `.gitignore` and `.distignore`: the result is the standard's file unchanged, followed by the rules from the repo's own file that the standard doesn't already have. The repo's own rules are never dropped. On an update run, rules that only came from the older standard are: `$OLD` is the recorded commit from the audit (section 5), empty when there is none.
```bash
F=.distignore   # then the same for .gitignore
PREV=$(mktemp); [ -n "${OLD:-}" ] && git -C "$STD" show "$OLD:$F" 2>/dev/null | sed 's/[[:space:]]*$//' > "$PREV"
extra=$( [ -f "$F" ] && grep -vE '^[[:space:]]*(#|$)' "$F" | sed 's/[[:space:]]*$//' | awk '!seen[$0]++' | grep -vxF -f <(sed 's/[[:space:]]*$//' "$STD/$F") | grep -vxF -f "$PREV" )
{ cat "$STD/$F"; if [ -n "$extra" ]; then printf '\n# --------------------------------------------------\n# Project-specific (kept from this repo)\n# --------------------------------------------------\n%s\n' "$extra"; fi; } > "$F.new" && mv "$F.new" "$F"
```
Then read the "Project-specific" block. Remove rules that duplicate or fight the standard (for example `!vendor/`), and keep the genuinely project-specific ones. Watch for unanchored rules that hide runtime files, such as `vendor/`, which also matches `assets/vendor/`; anchor them (`/vendor/`).

The standard part stays unchanged. For `.distignore` this decides what ships, so always check the package preview afterwards.

### Preview the package
Lists exactly what the release zip will contain. Like CI, it starts from what git would commit (tracked files plus new files that aren't git-ignored), then applies `.distignore`:
```bash
P=$(mktemp -d)
git ls-files -z --cached --others --exclude-standard |
  while IFS= read -r -d '' f; do [ -e "$f" ] || [ -L "$f" ] && printf '%s\0' "$f"; done |
  rsync -a --from0 --files-from=- ./ "$P/src/"
rsync -a --exclude=.git --exclude-from="$P/src/.distignore" "$P/src/" "$P/pkg/"
(cd "$P/pkg" && find . -type f | sed 's#^\./##' | sort); find "$P/pkg" -type l
```
Check the list, and tell the user what you find:
- **The main file is in it:** the root `.php` file with a `Plugin Name:` header, or `style.css` with `Theme Name:` for a theme.
- **Nothing dev-only ships:** dotfiles, `node_modules/`, `vendor/bin/`, `tests/`, block sources, `*.zip`, `*.log`, `*.sql`, `.env*`, `composer.*`, `package*.json`, `phpcs*.xml*`, `AGENTS.md`, `CLAUDE.md`, `REQUIREMENTS.md`, `phpunit.xml*`, `docker-compose*.yml`.
- **Everything needed at runtime ships:** for example `build/`, `vendor/` for runtime dependencies, `languages/`.
- **No symlinks:** the last command must print nothing; the release refuses symlinks.

### Requirements and agent files
Every repo on the standard has three files at its root, for people and coding agents:
- **`REQUIREMENTS.md`:** what the project must do. The headings: Purpose, Users, Must-have features, Out of scope, Supported versions, Dependencies and outside services, Data stored.
- **`AGENTS.md`:** how to work in the repo: the commands that exist here (install, lint, test, build), the layout, the repo rules (issue, branch, PR, squash-merge; automatic releases, so never edit the version or changelog by hand), the security basics, and the WordPress skills the repo has. Codex, Cursor and other agents read this file.
- **`CLAUDE.md`:** one line, `@AGENTS.md`, so Claude Code reads the same instructions. It doesn't open `AGENTS.md` by itself in a repo that has a `CLAUDE.md`.

Use `$STD/AGENTS.md` and `$STD/REQUIREMENTS.md` as the model for headings and length, never for content: they describe the starter. If the pinned standard doesn't have them, the lists above are enough.
- **Only what's true here.** Take commands from this repo's `composer.json`, `package.json` and scripts, and folders from the repo. Leave out what it doesn't have. Under a page each.
- **Keep what's there.** Never replace, reorder or reword an existing file; add only what's missing, and show the user the addition:
  - an existing `AGENTS.md` gets the missing sections at the end;
  - an existing `CLAUDE.md` keeps its text and gets `@AGENTS.md` as its first line, unless it imports it already or is a symlink to it. Rules written only there don't reach other agents, so ask whether to move the ones that hold for everyone into `AGENTS.md`. Without a yes, leave them and add one line to `AGENTS.md`: "Read `CLAUDE.md` too: it has more rules for this repo." If the two files disagree, ask;
  - requirements kept elsewhere (a `docs/` file, a README section): link to them from `REQUIREMENTS.md` instead of copying.
- **WordPress skills section** in `AGENTS.md`: agents other than Claude Code don't look in `.claude/skills/`, so list the ones the repo has. When `AGENTS.md` already lists them under another heading (the block theme starter does), that's enough: don't add a second list.
  ```markdown
  ## WordPress skills
  Before changing this repo's code, read and follow:
  - `.claude/skills/wp-plugin-development/SKILL.md`: WordPress security, hooks and lifecycle.
  - `.claude/skills/wp-plugin-directory-guidelines/SKILL.md`: the WordPress.org guidelines and Plugin Check.
  ```
  A theme lists its starter's skills instead: `wp-block-themes` (`theme.json`, templates and style variations; block themes only) and `wp-patterns` (block patterns).
- **Private things stay out**, above all in a public repo: no client names, site addresses, credentials, or plans the user hasn't published. If the draft needs one, ask. Existing code or docs that already hold such things: tell the user, in the chat only.
- **Never guess what's out of scope.** Code can't tell, and a guess can give away a plan. Write only what the user or the repo's public docs say; otherwise the line is "(to confirm)", or "To decide" in a new project, and nothing else.
- **None of them ship.** Check "Preview the package"; if one is listed, add it to the "Project-specific" block at the end of `.distignore` (`/AGENTS.md`, `/CLAUDE.md`, `/REQUIREMENTS.md`), creating the block if the merge didn't.

### Record the standard
`.github/standard-version` says which standard the repo last took, and which parts of "Link to WP Repo Standard" the repo has. Write it with the plugin's folder and those values filled in (`yes`, `no` or `removed`), and the answer about Props Bot (`yes`, `no` or `not asked`, see "Props Bot"); `$STD` and `$STD_REPO` come from the download:
```bash
PLUGIN_DIR="<this plugin's folder>"; SHARED_CHECK=yes; BADGE=yes; SETTINGS=yes; PROPS_BOT="not asked"
VER=$(grep -m1 '"version"' "$PLUGIN_DIR/.claude-plugin/plugin.json" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
{ git -C "$STD" log -1 --format='%H%n# wp-repo-standard pinned standard, %cs'
  printf '# source: %s\n# plugin version: %s\n# shared check: %s\n# badge: %s\n# plugin settings: %s\n# props bot: %s\n' \
    "$STD_REPO" "$VER" "$SHARED_CHECK" "$BADGE" "$SETTINGS" "$PROPS_BOT"
} > .github/standard-version
```

### Link to WP Repo Standard
`new` and `adopt` always add these three. Don't ask about them; say in the report and in the PR what was added.
- **Shared check** (update notices): the repo's "Linked issue" check runs from wpgenius/wp-repo-standard as a GitHub Action pinned to one commit, instead of from a copied script. Dependabot then opens a PR when a new version of the standard is out, at most once a month, and the repo's coding agent offers to run adopt again. Nothing updates or merges by itself. Tell the user that a public repo can appear by name in GitHub's public "Used by" list of wpgenius/wp-repo-standard.
- **Badge:** "Built with WP Repo Standard" in the README, linking to that repo.
- **The plugin in the repo's Claude Code settings:** someone who continues on another computer gets this plugin offered.

**Leave one out only when the user asks, or removed it before.** `.github/standard-version` records each as `yes`, `no` or `removed` (`# shared check:`, `# badge:`, `# plugin settings:`):
- `yes`, but it's gone from the repo (no badge in the README, a copied script in `linked-issue.yml`, no `wp-repo-standard@wpgenius` in `.claude/settings.json`): someone removed it. Leave it out and record `removed`. Record the same when the user asks to leave one out.
- `no`, or no record: add it now and record `yes`, without asking, whatever the repo's history says about the earlier answer. Older plugin versions asked this as a question, and `no` was also written when it couldn't be added. Only `removed` keeps it out, or the user asking for that in this conversation.

**Switching to the shared check**, after copying the standard's `linked-issue.yml`. It pins the release of the plugin version you're running, which is the one that was reviewed:
```bash
PLUGIN_DIR="<this plugin's folder>"; F=.github/workflows/linked-issue.yml
VER=$(grep -m1 '"version"' "$PLUGIN_DIR/.claude-plugin/plugin.json" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
SHA=$(git ls-remote https://github.com/wpgenius/wp-repo-standard.git "refs/tags/v$VER" | cut -f1)
if printf %s "$SHA" | grep -qE '^[0-9a-f]{40}$' && grep -q '^    steps:$' "$F"; then
  { sed '/^    steps:$/q' "$F"
    printf '      # The shared check from WP Repo Standard. Dependabot updates this line.\n'
    printf '      - uses: wpgenius/wp-repo-standard/linked-issue@%s # v%s\n' "$SHA" "$VER"
    printf '        with:\n          required: ${{ vars.REQUIRE_LINKED_ISSUE }}\n'
  } > "$F.new" && mv "$F.new" "$F" && echo "shared check: v$VER"
else echo "shared check: could not find release v$VER, keeping the copied check"; fi
```
- If it kept the copied check, say so, record `SHARED_CHECK=no`, and go on.
- If the repo or its organisation limits which actions may run (`gh api repos/OWNER/REPO/actions/permissions --jq .allowed_actions` isn't `all`), keep the copied check too: a refused action would block every PR. Without `gh`, ask the user to check Settings → Actions → General, and say it in the hand-off.
- The job's name stays "Linked issue", which the "Protect main" ruleset requires, and `REQUIRE_LINKED_ISSUE` works as before.
- On an update run where the line already has a newer version than yours, stop and ask the user to update this plugin first.

**Adding the plugin to the repo's settings.** It merges into an existing `.claude/settings.json` and keeps everything in it, a `false` for this plugin too:
```bash
F=.claude/settings.json; NEW=$(mktemp)
if git check-ignore -q "$F"; then echo "plugin settings: $F is ignored by git, skipped"
elif ! command -v jq >/dev/null; then echo "plugin settings: jq is missing, merge by hand"
elif { if [ -s "$F" ]; then cat "$F"; else echo '{}'; fi; } | jq --indent 2 '
    .extraKnownMarketplaces = ({"wpgenius": {"source": {"source": "github", "repo": "wpgenius/wp-repo-standard"}}} + (.extraKnownMarketplaces // {}))
    | .enabledPlugins = ({"wp-repo-standard@wpgenius": true} + (.enabledPlugins // {}))' > "$NEW" && [ -s "$NEW" ]; then
  if [ -s "$F" ] && [ "$(jq -S . "$F")" = "$(jq -S . "$NEW")" ]; then echo "plugin settings: already there"
  else mkdir -p .claude && cp "$NEW" "$F" && echo "plugin settings: added"; fi
else echo "plugin settings: $F is not valid JSON, left alone"; fi
rm -f "$NEW"
```
- Writing under `.claude/` can be refused: give the user this block to run. If it was skipped or not run, record `SETTINGS=no` and say so.
- It doesn't install anything. Claude Code offers the marketplace after someone trusts the folder, and each person installs the plugin once per computer, which the `AGENTS.md` section below tells them.
- The standard's `.distignore` keeps `/.claude` out of the zip.

**Tell the repo's agents.** Add this section to the repo's `AGENTS.md`. Leave out its first paragraph's check when the shared check isn't used, and its last paragraph when the plugin settings aren't:
```markdown
## Repo standard
This repo follows [WP Repo Standard](https://github.com/wpgenius/wp-repo-standard). In every session, whatever the task, run this once before your final message:

    grep -ohE 'linked-issue@[0-9a-f]+ # v[0-9.]+|plugin version: [0-9.]+' .github/workflows/linked-issue.yml .github/standard-version

If the `linked-issue` version is newer than the `plugin version`, end your message with one line: WP Repo Standard has an update (from the `plugin version` to the `linked-issue` version; these are the standard's versions, not this project's), and `/wp-repo-standard:adopt` takes it, after updating the WP Repo Standard plugin. Never run it without a yes. If they're equal, say nothing.

Claude Code only: if you have no `wp-repo-standard` skills in this session, the plugin isn't installed on this computer. End your message with one line that offers it, and install it only after a yes (skip this if the user has said no before):

    claude plugin marketplace add wpgenius/wp-repo-standard && claude plugin install wp-repo-standard@wpgenius
```

### Props Bot
Optional, and only for a **public** repo: WordPress's own [Props Bot](https://github.com/WordPress/props-bot-action) comments on each pull request with ready-made `Co-authored-by` lines for its authors, reviewers, commenters and issue reporters, and leaves out bots and AI tools. Someone still pastes the lines into the PR description before the merge.
- **The question**, with *yes* recommended for a project that takes outside contributions: "List the people to credit on each pull request, with WordPress's Props Bot?" Say in it that contributors' GitHub usernames and the repo's name are sent to WordPress.org, to find their accounts there.
- **Ask once.** `# props bot:` in `.github/standard-version` holds the answer. `yes` and `no` aren't asked again. A private repo isn't asked: record `not asked`, so a later run asks once it's public. A repo that already runs `WordPress/props-bot-action` isn't asked either: keep its workflow and record `yes`.
- **Yes:** copy `$STD/.github/workflows/props-bot.yml` as-is. If the pinned standard doesn't have the file, say so and record `not asked`. The same limit on which actions may run applies as for the shared check above.
- **No**, or a private repo: the repo doesn't get the file; `new` deletes it, with the mentions of Props Bot in the files it keeps. Without a clear yes, it's no file and `not asked`.
- `yes` with no such workflow in the repo means someone removed it: leave it out and record `no`.
- On a pull request from a fork the list comes only after the first comment there, for example `@propsbot refresh`. Say this in the PR.

### Name check
For a plugin headed to WordPress.org, before its name is final. The slug comes from the name and can't change after approval, and a rename later means a new text domain, zip and review round.
1. **Script:** `bin/presubmit/name-check.sh` (the plugin's own name; also `bin/presubmit/run.sh name`) or `bin/presubmit/name-check.sh "Candidate Name"`. For a plugin that doesn't exist yet, run the standard's copy: `"$STD/bin/presubmit/name-check.sh" "Name"`. It needs `curl`, `jq` and `perl`, and reads the term lists from `.claude/skills/wp-plugin-directory-guidelines/references/naming-rules.md` (copy the skills first; without them it reports `terms=unavailable`). It writes `release/presubmit/name-check.txt` (`name-check-<slug>.txt` for a candidate): the header and readme names and whether they match, the 5-character minimum and slug format, `BLOCKED` and `WARN` term lines, `slug_status` (`free`, `taken`, `listed` = already in the directory under this exact name, or `unknown`), and the closest listed plugins with their active installs, `SIMILAR` for same-words names. The header comment lists every key. The last line is `name_check=blocked|review`: every name gets at least `review`, because a search with results needs reading and an empty one may have missed the descriptive words (`no_results=`); older copies could say `clear`, which isn't a pass. It reports only: it exits 0 and never runs in CI or under `--strict`.
2. **Judgment:** read that file with `.claude/skills/wp-plugin-directory-guidelines/references/naming-rules.md` (Guideline 17 and the Plugin Check namer rules) and decide what the script can't:
   - **Generic:** would the name stand out among about 60,000 plugins? A purely descriptive name ("Media Library Export Import") is generic; an invented word at the start is the accepted fix.
   - **Similar:** is it close to a listed plugin in the search results? Name it, with its installs. Read the `search_tail` results too: they're the descriptive words without an invented leading word, which hides close names from the full search.
   - **Function:** does the name say what the plugin does, without keyword stuffing?
   - **Trademarks:** a trademark or project name only after `for`, `with`, `using` or `and`; no portmanteaus (`-Press`, `Woo-`).
   - **Owner's own "wp" brand:** the static list blocks "wp" anywhere in the slug. If the owner's brand starts with "wp" and WordPress.org accepts it for them, read that `BLOCKED slug` line as allowed and say why, as with `accepted-warnings.txt`.
3. **Verdict**, one of:
   - **Pass:** no rule hit and nothing close in the directory.
   - **At risk:** generic or similar, with the evidence lines and 2–3 alternative names.
   - **Blocked:** any `BLOCKED` line, a header/readme mismatch, a failed technical rule, or a taken slug. Fix before upload.
4. **Alternatives:** every name you suggest gets its own script run (slug free, no term hits, nothing near-identical) and a web search for the exact name with "software", "app" and "plugin", to catch an existing product ("Media Shuttle" is a free slug but a Signiant product). Say this is a screen, not legal clearance. Prefer a short invented leading word to a longer descriptive phrase.
5. The user chooses the name. Renaming after this check is "Renaming before approval" in submit.

## Where it runs

The file work (audit, adding files, branch, commits, PR) needs only `git`. The GitHub settings (step "GitHub settings" in each command, `bin/setup-github.sh`) need the GitHub CLI signed in as a repo admin.

Check once, **before any work** (a missing scope found at push time means redoing steps):
```bash
gh auth status && gh api "repos/OWNER/REPO" --jq .permissions.admin
git remote get-url origin
```
- **Scopes** (the "Token scopes" line): `repo` is needed for the settings, the deploy key and secrets. `workflow` is needed to push changes to `.github/workflows/` when the remote is `https://` (pushes over `git@github.com:`/SSH don't need it). If one is missing, ask the user to run `gh auth refresh -h github.com -s workflow` (it opens the browser), then check again.
- **HTTPS pushes:** if `git push` can't authenticate over `https://`, push once with the GitHub CLI's credentials: `git -c credential.helper='!gh auth git-credential' push -u origin BRANCH`. `gh auth setup-git` makes that permanent, but it changes the user's global git config, so only with their yes.
If `gh` is missing, not signed in, or not an admin (common in cloud sessions), don't stop:
- finish everything that needs only `git`, and open the PR if you can (otherwise push the branch and give the user the compare URL);
- then tell the user to run the settings themselves, on a computer where `gh auth login` is done, from a checkout of the repo:
  ```bash
  bin/setup-github.sh OWNER/REPO --linked-issue on   # or off, as chosen
  ```
  plus any `gh variable set` / `gh secret set` commands the command would have run;
- say clearly which settings are not applied yet. Until they are, `main` is unprotected and the release workflow pushes with the workflow token instead of the deploy key.

## Working rules

- **Credits:** commits and PRs carry only the user's own git identity. Never add a Co-Authored-By trailer, a "Generated with" footer or a session link, and never commit as a bot user.
- **Branch names:** short and descriptive (e.g. `repo-standard`). Never prefixed with the assistant's name.
- **Issues and PRs:** one GitHub issue per change. All changes from one request go in one PR that closes every issue, with one `Closes #N` line per issue. Squash-merge.
  - In a repo whose linked-issue switch is off (`REQUIRE_LINKED_ISSUE=false`), PRs need no issue and the release changelog uses PR titles instead. Open issues anyway unless the user says not to, and always write PR titles that read well as changelog lines.
  - A risky change unrelated to the rest (e.g. code restructuring) gets its own PR, so it can be reverted alone.
  - Issue titles become changelog lines, so write them for users, as plain sentences without a type word in front (the release adds it).
  - **One type label on every issue**, which the release turns into the line's prefix: `enhancement` (Enhancement:), `fix` or `bug` (Fix:), `maintenance` (Maintenance:), `security` (Security:). Lines are grouped in that order under a dated heading, `= X.Y.Z - YYYY-MM-DD =`.
  - **Security problems in a public repo** never go into a public issue, PR or commit message with their details: follow step 4 of `/wp-repo-standard:security`.
  - **Dev-only issues** (CI, tooling, directory images, docs) also get `changelog:skip`, so they stay out of the changelog. It hides the line, not the release: a change to anything in the zip, `readme.txt` included, still makes a release and, with deploys on, an update for every user.
  - **`release:skip`** on a PR holds a zip change back: no release, and it ships with the next real one. Use it for readme-only edits and other changes users needn't get on their own.
  - These labels need a repo whose release script supports them (`grep -n release:skip .github/scripts/release-plan.sh`); older repos get it on their next adopt run. `setup-github.sh` creates the labels.
- **Skip markers:** never write `[skip ci]`, `[ci skip]`, `[no ci]`, `[skip actions]` or `[actions skip]` in a PR title or body, not even quoted. The squash commit inherits it and GitHub then skips every workflow, including the release.
- **`main`:** never push to it directly. The only exception is the very first commit of a brand-new repo in `/wp-repo-standard:new`.
- **Secrets:** never ask the user to paste a secret value into the chat. Give them the exact `gh secret set NAME --repo OWNER/REPO` command to run themselves.
- **Shell:** commands must work in zsh as well as bash. zsh doesn't split unquoted variables or `${var:+--flag "$var"}` into separate words, so write optional flags out explicitly (for example `gh issue create --label changelog:skip …`), and avoid globs that fail when nothing matches.
- **Outward-facing steps:** creating a repo, applying GitHub settings, creating a deploy key, opening or merging a PR. Confirm each one first, unless the user already asked for it in this conversation.
- **Deploys only on request:** never run Deploy with "deploy" ticked, or set `DEPLOY_ENABLED` or `WPORG_AUTO_DEPLOY` to `true`, unless the user explicitly asks for that deploy or setting in this conversation. A clear yes to a question that names it counts (the tag that would go out, or the variable and what it switches on), including an answer to one of a command's own questions. A yes to a plan, a merge or another step doesn't. A WordPress.org deploy reaches every site and can't be taken back: when one would help, say which tag would go out and ask. A dry run (Deploy with "deploy" unticked) uploads nothing and is fine.
- **CI:** after opening a PR, check CI once and report the result. Don't poll in a loop, and merge only when the user asks.

## Report problems with this plugin

While a command runs, note every problem that lies in this plugin or in the standard, not in the user's repo: a command that fails or doesn't work in zsh or on macOS, a missing or wrong step, a standard file that doesn't fit, a check that gives a wrong result. For each, keep what you were doing (command and step), what happened, and the fix that worked. Problems in the user's own code are not reports.

At the end of the run, if there is at least one, write one report:
- **Title:** `<command>: <short problem>`, for example `adopt: audit misses unguarded asset files`.
- **Body:** this plugin's version (`version` in `.claude-plugin/plugin.json` in the plugin folder), the pinned standard (the `Standard:` line from the download), the shell and OS, then each problem: step, what happened, the fix that worked.
- **Privacy:** nothing that identifies the user's project. No repo, client or site names, hosts, paths, code, issue text or secrets; use placeholders such as `OWNER/REPO` and `<plugin>`. Show the user the full text before sending it anywhere.

Then, with the user's yes:
1. **Maintainer session** (Claude Code only): if the environment variable `WP_REPO_STANDARD_MAINTAINER_SESSION` is set and a session with that exact name is listed by `ListAgents`, send the report there with `SendMessage`. That session maintains this plugin, so no issue is needed.
2. **Otherwise, an issue** on wpgenius/wp-repo-standard, where every problem is triaged, including ones in the boilerplate:
   ```bash
   gh issue create --repo wpgenius/wp-repo-standard --title "…" --body-file <file>
   ```
   Without `gh` signed in, give the user the text and https://github.com/wpgenius/wp-repo-standard/issues/new to paste it into.

If the user says no, drop it. Never send a report without showing it first.

### README badges
One line of badges under the README's title, in this order. Replace `OWNER/REPO` and `<slug>`, and keep only the ones that apply:
```markdown
[![Latest release](https://img.shields.io/github/v/release/OWNER/REPO)](https://github.com/OWNER/REPO/releases/latest)
[![CI](https://github.com/OWNER/REPO/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/REPO/actions/workflows/ci.yml)
[![Release](https://github.com/OWNER/REPO/actions/workflows/release.yml/badge.svg)](https://github.com/OWNER/REPO/actions/workflows/release.yml)
[![Deploy](https://github.com/OWNER/REPO/actions/workflows/deploy.yml/badge.svg)](https://github.com/OWNER/REPO/actions/workflows/deploy.yml)
[![License: GPL v2+](https://img.shields.io/badge/license-GPL--2.0--or--later-blue)](LICENSE)
[![Try it in your browser](https://img.shields.io/badge/WordPress_Playground-Try_it_in_your_browser-3858e9?logo=wordpress)](https://playground.wordpress.net/?blueprint-url=https://raw.githubusercontent.com/OWNER/REPO/main/.wordpress-org/blueprints/blueprint.json)
[![WordPress.org](https://img.shields.io/wordpress/plugin/v/<slug>?label=WordPress.org)](https://wordpress.org/plugins/<slug>/)
[![WordPress tested](https://img.shields.io/wordpress/plugin/tested/<slug>)](https://wordpress.org/plugins/<slug>/)
[![Active installs](https://img.shields.io/wordpress/plugin/installs/<slug>)](https://wordpress.org/plugins/<slug>/)
[![Built with WP Repo Standard](https://img.shields.io/badge/Built_with-WP_Repo_Standard-3858e9)](https://github.com/wpgenius/wp-repo-standard)
```
- **CI:** only when the repo has `ci.yml`. **Deploy:** only while `DEPLOY_ENABLED` is `true` (otherwise it shows no runs).
- **License:** the plugin's own licence from its header (`GPL-3.0-or-later` gives `GPL--3.0--or--later` in the badge URL, with `-` doubled). It links to the repo's licence file; when there is none, link to the licence's own page (the header's `License URI`) and tell the user the file is missing.
- **Playground:** only for a public repo with the demo blueprint.
- **WordPress.org version, tested and active installs:** only for a plugin listed there. Check with `curl -fsS "https://api.wordpress.org/plugins/info/1.2/?action=plugin_information&request%5Bslug%5D=<slug>" 2>/dev/null | grep -o '"slug"'`: no output means it isn't listed yet; submit adds them once it's live.
- **Built with WP Repo Standard:** always, unless someone removed it ("Link to WP Repo Standard"), and never a second one. It's a fixed image, so it works in a private repo too.
- **Private repo:** keep only the workflow badges (CI, Release, Deploy), which show to people with access, the licence, and the "Built with" badge. shields.io can't read a private repo's releases.
- Keep badges the README already has; add the missing ones and fix wrong links.

## What the standard gives a repo

- **Ignore files:** `.gitignore`, plus `.distignore`, which decides what ships (the zip and deploys).
- **Automatic releases:** `release.yml` and `.github/scripts/`. On each merge to `main`, the workflow builds the zip and compares it with the zip of the last release tag. Only if they differ (docs, CI, config and `.distignore`-only changes leave it identical) does it release:
  1. bumps the version: patch by default, or minor/major with the `release:minor` or `release:major` label;
  2. writes the version and changelog into the plugin header (or `style.css` for a theme) and `readme.txt`;
  3. commits that to `main`;
  4. tags it and publishes a GitHub release with the zip.
- **Forks don't release:** `release.yml` skips its job in a fork, so a contributor who syncs `main` gets no failed run or release. A fork that is a project of its own sets the repo variable `RELEASE_ON_FORK` to `true`.
- **Deploys:** `deploy.yml`, with an on/off switch. It deploys only while the repo variable `DEPLOY_ENABLED` is `true`, which is off by default. `DEPLOY_METHOD` picks the target: `ftps`, `ssh` or `wporg`. FTPS and SSH deploy every release; `wporg` deploys a release only when Deploy is run by hand for it (the Release run says so), unless the repo variable `WPORG_AUTO_DEPLOY` is `true`. An automatic deploy waits `DEPLOY_DELAY_MINUTES` (default 15) and deploys only if its release is still the newest, so when several PRs merge in a row, only the last release deploys. Manual runs deploy at once.
- **Linked issue check:** `linked-issue.yml`. A PR must close an issue, and the release changelog is built from those issues. It has an on/off switch, the repo variable `REQUIRE_LINKED_ISSUE`: on unless it is `false`. When off, the check still runs but always passes (so the required check stays green), and the changelog uses PR titles. On is the standard; off suits repos that don't want an issue for every PR. The check is a copied script, or the shared action from this plugin's repo if the user chose update notices ("Link to WP Repo Standard").
- **Dependabot** for GitHub Actions.
- **Props Bot** (optional, public repos): `props-bot.yml` lists the people to credit on each pull request.
- **Recorded standard:** `.github/standard-version` holds the full commit of the standard the repo last took (written by adopt and new), so a later adopt run lists exactly what changed upstream since. It also holds this plugin's version and which links to WP Repo Standard the repo has.
- **WordPress skills for coding agents:** `.claude/skills/wp-plugin-development` (security, hooks, lifecycle) and `.claude/skills/wp-plugin-directory-guidelines` (the WordPress.org guidelines and Plugin Check), copied from WordPress/agent-skills by the boilerplate and kept current there. They're committed to the repo, so Claude Code uses them in every session there, other agents through the list in `AGENTS.md` ("Requirements and agent files"), and they never ship. The starters also have a monthly `agent-skills-sync.yml` that updates them; adopt doesn't add it, because an adopt run refreshes the skills too.
- **Setup script:** `bin/setup-github.sh` applies the GitHub settings that templates don't copy:
  - squash-only merges;
  - the release labels;
  - `DEPLOY_ENABLED=false`;
  - `REQUIRE_LINKED_ISSUE` from `--linked-issue on|off`. Without the flag an existing value is kept, and an unset one stays on. The script only asks when run in a terminal, and it never is when you run it, so always pass the flag when the user made a choice;
  - a `release-bot` deploy key, which the release workflow uses to push its version commit;
  - a "Protect main" ruleset: no deletion, no force-push, PRs required, the "Linked issue" check required, plus the "CI" check when the repo has `ci.yml`. Repo admins and deploy keys may bypass it. On a private repo, rulesets need a paid GitHub plan (Pro, Team or Enterprise); the script says so and stops if GitHub refuses;
  - private vulnerability reporting (the "Report a vulnerability" button `SECURITY.md` points to; GitHub allows it on public repos).
- **Tooling** (optional when adopting): CI (`ci.yml`: PHP syntax and unit tests, PHPCS, PHPStan, JS/CSS lint, block build, WordPress Plugin Check), coding standards, static analysis (`phpstan.neon.dist`, `tests/phpstan/bootstrap.php`), a local Docker environment.
  - **Security job:** its own job in `ci.yml`, with `phpcs-security.xml.dist` and `.github/scripts/security-check.sh`. It blocks a PR only for security errors on the lines that PR adds or changes, so older code never blocks work, and it stays blocking when the PHPCS job is report-only. It can't see a missing permission check or a deleted nonce check: `/wp-repo-standard:security` does.
  - Plugin Check fails while `readme.txt` "Tested up to" is behind the latest WordPress, and on code WordPress.org would reject.
- **Community files** (optional): `CONTRIBUTING.md`, `SECURITY.md`, issue forms (`.github/ISSUE_TEMPLATE/`) and a PR template with `Closes #`.
- **Playground demo** (optional): `.wordpress-org/blueprints/blueprint.json` plus a "Try it in your browser" link. It installs `releases/latest/download/<slug>.zip`, so it only works for a public repo that has a release.
