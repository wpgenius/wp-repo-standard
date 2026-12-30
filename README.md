# wp-repo-standard

**Start, release and submit WordPress plugins and themes without setting up a repo by hand.** One command gives a new or existing project automatic releases, a protected `main` and checks for the WordPress.org review. It asks before anything goes out, and everything it adds is an ordinary file in your repo. [Why use it](wp-repo-standard/README.md#why-use-it)

Source of the **WP Repo Standard** Claude Code plugin: `/wp-repo-standard:new` starts a new WordPress plugin, classic theme or block theme from the matching starter ([plugin](https://github.com/wpgenius/wordpress-plugin-boilerplate), [classic theme](https://github.com/wpgenius/wordpress-classic-theme-boilerplate), [block theme](https://github.com/wpgenius/wordpress-block-theme-boilerplate)), `/wp-repo-standard:adopt` brings an existing plugin or theme repo up to the standard, `/wp-repo-standard:submit` gets a plugin or theme through WordPress.org review, `/wp-repo-standard:security` reviews one for security holes, and `/wp-repo-standard:assets` makes the directory images (a plugin's icon, banner and screenshots, a theme's `screenshot.png`).

**What the plugin does, how to install it and what it needs: [wp-repo-standard/README.md](wp-repo-standard/README.md).**

Listed in the [Claude plugin directory](https://claude.ai/customize/plugins/id/79b782a9-6c8c-41f9-bef5-64db744f573e%40anthropic-plugin-directory) (Verified). To install from this repo instead:

```
/plugin marketplace add wpgenius/wp-repo-standard
/plugin install wp-repo-standard@wpgenius
```

## Layout

| Path | What |
|---|---|
| `wp-repo-standard/` | The plugin: `.claude-plugin/plugin.json`, `skills/`, `rules.md`, `admin-screens.md` (the guide for admin pages), `other-agents.md` (how other coding agents run the commands), its README and LICENSE. Its icon (`.claude-plugin/icon.png`) is a copy of the root one; CI checks they match. This folder is what the Claude plugin directory reviews and what Claude Code installs. |
| `.claude-plugin/marketplace.json` | Lets people install straight from this repo (`source: ./wp-repo-standard`). |
| `.github/` | CI, the release workflow and its scripts. Not part of the plugin. |
| `linked-issue/` | The linked-issue check as a shared GitHub Action, for repos set up with the plugin. Not part of the plugin, but a change here makes a release too: Dependabot in those repos follows the release tags. |
| `CHANGELOG.md` | Written by the release workflow. |
| `HISTORY.md` | How the boilerplate and this plugin were built: stages, decisions, features, contributors and lessons. Update it in the pull request that changes any of these. |

Don't add an `AGENTS.md` or `CLAUDE.md` to the plugin folder: the plugin directory lists them as files it doesn't normally accept. The plugin folder holds only Markdown, text, JSON and YAML files, PNG/JPEG/GIF/WebP images and LICENSE: the plugin directory holds scripts and other binaries for a reviewer, and CI enforces the list. Never name the icon's path in a skill or command (the directory flags a bundled image that code refers to); `plugin.json`'s `icon` field is the one place. Commands the skills need are written as steps in the skills, not as script files.

## Changing it

Every change starts with an issue. Open a PR that closes it (`Closes #N`); CI and the linked-issue check must pass, then squash-merge. Props Bot comments with the people to credit: paste the `Co-authored-by` lines that fit into the PR description before merging, never one for an AI tool.

Merges that change anything in `wp-repo-standard/` are released automatically: the version in `wp-repo-standard/.claude-plugin/plugin.json` is bumped (patch, or minor/major with a `release:minor`/`release:major` label), `CHANGELOG.md` gets an entry, and a GitHub release is published. Other changes make no release. The plugin directory picks up new commits and reviews each new version before it goes live.

The skills download one pinned commit of each starter (the `STD_DEFAULT_SHA` lines in `wp-repo-standard/rules.md`: plugin boilerplate, classic theme, block theme) and check its SHA, as the plugin directory requires. The "Standard pin" workflow checks weekly whether the plugin boilerplate's `main` has moved and opens an issue and a PR that moves its pin; the theme starters' pins move by hand, through an issue, when they change; close and reopen that PR to start CI. Merging it releases a new plugin version.

Test locally without installing:

```bash
claude --plugin-dir wp-repo-standard
```

## License

[GPL-3.0-or-later](LICENSE)
