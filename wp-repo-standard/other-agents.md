# WP Repo Standard: instructions for coding agents

This folder is a Claude Code plugin, but its commands are plain Markdown instructions that any coding agent can follow. If you are a coding agent and the user asked you to run one of them, read this first.

## Commands

| The user asks for | Read and follow |
|---|---|
| **adopt**: bring an existing WordPress plugin, classic theme or block theme repo up to the standard | `skills/adopt/SKILL.md` (it also uses `skills/adopt/audit.md`) |
| **new**: start a new plugin, classic theme or block theme from the matching starter | `skills/new/SKILL.md` |
| **submit**: get a plugin or theme through WordPress.org review | `skills/submit/SKILL.md` (for a theme, it also uses `skills/submit/theme.md`) |
| **security**: review a plugin or theme, or one branch, for security holes | `skills/security/SKILL.md` (it also uses `skills/security/checklist.md`) |
| **assets**: make a plugin's WordPress.org directory images, or a theme's `screenshot.png` | `skills/assets/SKILL.md` |

Paths are relative to this folder. Each command starts by reading `rules.md` here; its "Other coding agents" section says how to read the parts written for Claude Code (`${CLAUDE_PLUGIN_ROOT}`, `$ARGUMENTS`, the question and message tools).

Work in the user's repo, not in this folder, and never edit this folder while running a command.

## Getting this folder

In Claude Code, install the plugin (see `README.md`). In any other agent, keep a copy of a released version outside the repo you're working on, for example:

```bash
git clone --depth 1 --branch vX.Y.Z https://github.com/wpgenius/wp-repo-standard.git
```

Use a release tag (the latest is on the repo's Releases page), the same versions Claude Code users get, rather than `main`. Then ask the agent, for example: "Follow `<path>/wp-repo-standard/other-agents.md` and run adopt in this repo."

Agents that load skill folders (a `SKILL.md` with `name` and `description`) can also be pointed at `skills/` directly; each skill still needs `rules.md` from this folder.
