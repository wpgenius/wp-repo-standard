# WP Repo Standard

A Claude Code plugin that starts and sets up WordPress plugin, classic theme and block theme repositories the same way every time: automatic versioned releases, a deploy workflow with an on/off switch, a "linked issue" check, Dependabot and a protected `main`, where every change goes issue → branch → pull request → squash merge.

The standard itself lives in [wpgenius/wordpress-plugin-boilerplate](https://github.com/wpgenius/wordpress-plugin-boilerplate), with two theme starters built on it: [wordpress-classic-theme-boilerplate](https://github.com/wpgenius/wordpress-classic-theme-boilerplate) and [wordpress-block-theme-boilerplate](https://github.com/wpgenius/wordpress-block-theme-boilerplate). Each version of this plugin is pinned to one reviewed commit of each, checked by SHA on download. Improvements to the starters reach you with the next plugin update.

## Why use it

- **One command sets up the whole repo.** `new` starts a plugin or theme that is ready for its first release. `adopt` does the same for a project you already have, in one pull request, and never restructures your code without your yes.
- **Merging is releasing.** Each merge that changes the plugin or theme gets a version number, a changelog and a zip on GitHub. No tagging, no hand-edited `Stable tag`.
- **Made for WordPress.org.** It checks your project against what the review teams flag before you upload, and helps you answer them afterwards.
- **You stay in control.** It asks before anything leaves your computer, deploys are off until you turn them on, and it has no server of its own.
- **No lock-in.** The workflows are ordinary files in your repo. Remove this plugin and your releases keep working.
- **It stays current.** When the standard improves, your repo gets a pull request that says so.

## Commands

| Command | What it does |
|---|---|
| `/wp-repo-standard:adopt [path]` | Brings an existing plugin, classic theme or block theme repo up to the standard (a theme is compared with the matching theme starter). It audits the repo, asks one round of questions, opens one issue per change, adds the files on a branch and opens a single PR. Code restructuring is only proposed, never done without your yes. |
| `/wp-repo-standard:new [name]` | Asks whether you're making a **plugin**, a **classic theme** or a **block theme**, then starts it from the matching starter: renames everything, resets the version to 1.0.0, creates the GitHub repo, protects `main` and pushes, so the first release is v1.0.0. |
| `/wp-repo-standard:submit [path]` | Gets a plugin or theme ready for the WordPress.org plugin or theme directory and through review: audits the code, readme, licences and package against what reviewers flag (for themes, the Theme Review handbook's required items and the Theme Unit Test), runs the repo's pre-submission checks, fixes findings through issues and one PR, says what to upload and drafts replies to the review (emails for plugins, the Trac ticket for themes). After approval it sets up WordPress.org deploys for a plugin, or tells you which zip to upload for each theme update. |
| `/wp-repo-standard:security [changes]` | Reviews a plugin or theme for security holes while you develop it, on WordPress.org or private: who may run each form, AJAX, REST and shortcode action, input, output, SQL, files, secrets, and known problems in bundled libraries. `changes` checks only the current branch. Reports each hole with file, line, severity and fix, changes nothing without your yes, and keeps serious findings out of public issues. `submit` runs it too. |
| `/wp-repo-standard:assets [icon \| banner \| screenshots]` | Plugins: makes or refreshes the WordPress.org directory images in `.wordpress-org/`: icon and banner drafts, and screenshots matching `readme.txt`'s captions, taken from a local site with headless Chrome. Ships them through an issue and PR, and offers the deploy that uploads them. Themes: makes `screenshot.png`, their one directory image. |

Each asks before anything outward-facing: creating a repo, changing GitHub settings, creating a deploy key, opening or merging a PR. Nothing is deployed to WordPress.org, and deploys aren't switched on, unless you explicitly ask.

## What a repo gets

- `.gitignore`, and `.distignore`, which decides what ships.
- **Automatic releases** (`release.yml`): each merge to `main` that changes the plugin zip bumps the version (patch, or minor/major by label), writes it into the plugin header (or `style.css`) and `readme.txt` with a changelog built from the closed issues, tags it and publishes a GitHub release with the zip. Forks don't release, unless you set `RELEASE_ON_FORK` to `true` there.
- **Deploys** (`deploy.yml`) to FTPS, SSH or WordPress.org (plugins; a theme on WordPress.org is updated by uploading its release zip), off until the repo variable `DEPLOY_ENABLED` is `true`. WordPress.org gets a release when you run Deploy for it, or every release with `WPORG_AUTO_DEPLOY=true`.
- **Linked issue check**: a PR must close an issue. You can switch it off per repo (`REQUIRE_LINKED_ISSUE=false`); the changelog then uses PR titles.
- **Requirements and agent files:** `REQUIREMENTS.md` (what the project must do), `AGENTS.md` (how to work in the repo, for any coding agent) and a `CLAUDE.md` that points to it. Adopt drafts them from your code and asks only what it can't tell; existing files are extended, never replaced. They don't ship.
- **Admin screen advice** for plugins: `new` asks whether you want regular PHP pages or React with WordPress's own components, and writes the layout and saving rules into `AGENTS.md`. The guide is [`admin-screens.md`](admin-screens.md).
- **Dependabot** for GitHub Actions.
- **Update notices.** The linked-issue check runs as a shared action from this repo, so Dependabot opens a PR when the standard has a new version, and your coding agent offers to run adopt again. Nothing updates by itself. A public repo that uses it can appear in this repo's public "Used by" list.
- **A "Built with WP Repo Standard" badge** in the README.
- **The plugin in the repo's `.claude/settings.json`**, so someone who continues on another computer gets it offered. Each person still installs it themselves.
- These three are always added. Ask to leave one out, or remove it later: adopt won't put it back.
- **GitHub settings** (`bin/setup-github.sh`): squash-only merges, release labels, a release deploy key and a "Protect main" ruleset (on a private repo it needs a paid GitHub plan, see [Requirements](#requirements)).
- Optional, for public repos: [Props Bot](https://github.com/WordPress/props-bot-action) lists the people to credit on each pull request.
- Optional: CI with security checks on the lines each PR changes, PHPCS, PHPStan, unit tests and Plugin Check, community files, a WordPress Playground demo.

## Install

From the [Claude plugin directory](https://claude.ai/customize/plugins/id/79b782a9-6c8c-41f9-bef5-64db744f573e%40anthropic-plugin-directory) (sign in and choose "Add"), or in Claude Code:

```
/plugin marketplace add wpgenius/wp-repo-standard
/plugin install wp-repo-standard@wpgenius
```

Updates: `/plugin marketplace update wpgenius`, or turn on auto-update for the marketplace in `/plugin`.

### Other coding agents

The commands are plain Markdown, so other coding agents (for example Codex, Cursor, Gemini CLI or GitHub Copilot) can run them too: clone a release of this repo outside your project and ask the agent to follow [`other-agents.md`](other-agents.md), for example "Follow `<path>/wp-repo-standard/other-agents.md` and run adopt in this repo". `rules.md` says how the Claude Code-specific parts map to other agents. In the repos it sets up, the WordPress skills stay in `.claude/skills/`, and `AGENTS.md` points other agents to them. Only Claude Code is tested so far; if you run a command in another agent, [tell us](https://github.com/wpgenius/wp-repo-standard/issues/new) how it went.

## Requirements

- `git` and `bash`.
- The [GitHub CLI](https://cli.github.com) signed in (`gh auth login`) as an admin of the repo, for the GitHub settings. Without it (for example in a cloud session) the commands still do the file work and the PR, then give you the one command to run on your own computer: `bin/setup-github.sh OWNER/REPO --linked-issue on` (or `off`, as you chose).
- For a **private** repo, a paid GitHub plan (Pro, Team or Enterprise) to protect `main`: GitHub Free has rulesets only on public repos. On Free, make the repo public, or `main` stays unprotected.
- `php` for the syntax checks; Composer and npm only if you add the tooling.

## Data and network use

The plugin has no server of its own and collects or stores no personal data. Nothing is sent to WPGenius unless you agree to a problem report (below). While it works on your repo, it contacts only these services:

| Service | What for | What is sent |
|---|---|---|
| **GitHub** (`github.com`, through `git` and the GitHub CLI) | Download the public starter (plugin boilerplate, classic or block theme); look up this plugin's release tags (to say when your copy is old, and for the shared check); read the repo's settings; create the repo, issues, PRs, labels, the ruleset and the release deploy key; push the branch | Your repo's code and the issue and PR text, to your own GitHub repo, signed in as you. Every outward step is confirmed with you first. The security review also looks up copied-in libraries in GitHub's public advisories: only the library's name and version. |
| **WordPress.org** (`api.wordpress.org`, `wordpress.org`) | Look up the latest WordPress version, to check "Tested up to"; the name check (whether a plugin or theme slug is taken, and similar names in the directory); whether the plugin is listed, for the README badges | The plugin or theme name and slug for those lookups; nothing else about you or your repo (plain public requests) |
| **Packagist and npm** | Only if you add the optional tooling group: `composer install` and `npm install` download the dev tools. The security review asks both for known problems (`composer audit`, `npm audit`) | The package names and versions in `composer.json` and `package.json` and their lock files |

**Problem reports:** when a command hits a problem in this plugin or the standard, it ends by showing you a short report (plugin version, pinned standard, shell and OS, what failed and the fix that worked) with nothing that identifies your project. Only with your yes does it open an issue on [wpgenius/wp-repo-standard](https://github.com/wpgenius/wp-repo-standard/issues), as you. Maintainers can set `WP_REPO_STANDARD_MAINTAINER_SESSION` to the name of their maintenance Claude session to get reports there instead.

Deploys (FTPS, SSH, WordPress.org SVN) run later in your repo's GitHub Actions, not in this plugin, and stay off until you turn them on. Props Bot, if you choose it, runs there too: it sends contributors' GitHub usernames and the repo's name to WordPress.org.

## Use your own standard

Fork the boilerplate or a theme starter (keep the fork public), change it, and set `REPO_STANDARD_SOURCE=your-org/your-boilerplate` and `REPO_STANDARD_SHA=<full commit SHA>` in your environment. The commands then use that commit of your fork as the standard, for whichever kind of project they run on, so set them for one kind at a time.

## Contributing

Issues and pull requests: [wpgenius/wp-repo-standard](https://github.com/wpgenius/wp-repo-standard). See the repo's README for how changes are released.

## License

[GPL-3.0-or-later](LICENSE)
