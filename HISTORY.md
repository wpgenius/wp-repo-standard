# How I built wordpress-plugin-boilerplate and wp-repo-standard

A history from the first commit (13 December 2022) to 29 December 2026.

- **wordpress-plugin-boilerplate** ("the boilerplate"): a working WordPress plugin and its tooling, used as the starting point for new plugins and as the reference for my repo standard. <https://github.com/wpgenius/wordpress-plugin-boilerplate>
- **wp-repo-standard** ("the plugin"): a Claude Code plugin that starts new WordPress repos from the starters, brings existing repos up to the standard, and prepares them for WordPress.org. <https://github.com/wpgenius/wp-repo-standard>

## About this document

**Sources**
- The git log, issues, pull requests and releases of both repos.
- The plugin's `CHANGELOG.md`, and the changelog in the boilerplate's `readme.txt` (it has no `CHANGELOG.md`).
- My saved Claude Code transcripts for the boilerplate project. They start on 14 November 2026.

**How to read it**
- Dates are in India time (IST). GitHub and the changelogs use UTC, so an entry there can be one day earlier.
- "[B#19](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/19)" is an issue or pull request in the boilerplate; "[S#121](https://github.com/wpgenius/wp-repo-standard/issues/121)" is one in the plugin.
- **Unconfirmed** marks anything the sources don't settle. Section 7 lists all the gaps.
- Other plugins and themes I tested on are described, not named.

**Keeping it up to date**
- A pull request that adds a feature, changes a decision or teaches a lesson updates this file too: the stage, the feature list, the open items and the appendices.
- This belongs to every merge and isn't a separate task. A change merged in one of the starters gets its entry here straight away, as part of the same work.
- The same rules apply: give the reason, mark what can't be confirmed, and leave out client names, passwords and keys.

**The numbers on 29 December 2026** (before this file was merged)

| | Boilerplate | Plugin |
|---|---|---|
| Repo created on GitHub | 14 Dec 2022 | 14 Nov 2026 |
| Commits on `main` | 77 | 85 |
| Issues | 124, all closed | 86, of which 3 open |
| Pull requests | 44, all merged | 47: 43 merged, 1 closed unmerged, 3 open |
| Releases | 21 (v1.0.0 to v2.0.14) | 48 (v1.0.0 to v1.7.0) |

## 1. The short version

1. **2022 to June 2026:** a small plugin skeleton, touched a few times, then given Docker and a first release workflow.
2. **14 November 2026:** in one day it became a modern starter kit with automatic releases. The skill that applies the same setup to other repos was built, moved to its own repo and submitted to the Claude plugin directory.
3. **15 to 30 November:** real runs on my own plugins found most of the bugs. The directory's rules removed the scripts, the unpinned download and the icon from the plugin.
4. **December:** WordPress.org review feedback, theme support with two more starter repos, and the first pull requests from outside contributors.
5. **By 26 December:** the plugin was public in the Claude plugin directory.
6. **29 December:** the ideas put aside in November were built: security checks and a security review (v1.2.0), then requirements and agent files in every repo (v1.3.0).

## 2. Stage by stage

### Stage 1. Origin (13–14 December 2022)

- **Problem:** **Unconfirmed.** There are no transcripts or notes from this time.
- **Decision and why:** **Unconfirmed.** The commit says only "Resolves #1 Basic structure for plugin". That #1 can't be today's [B#1](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/1), which was opened in November 2026.
- **What changed:** the first commit and ignore files, then 17 files forming the skeleton of an events-calendar plugin, with prefixed class files (`3b8fd80`).

### Stage 2. One fix (3 December 2024)

- **Problem and why:** **Unconfirmed** beyond the commit message.
- **What changed:** files are included by absolute path (`41032ae`). It is the only commit between December 2022 and February 2026.

### Stage 3. From events plugin to generic boilerplate (21 February 2026)

- **Problem:** the skeleton was still named and structured as an events plugin. This is visible in the code; my reasons at the time are **unconfirmed**.
- **What changed:** three commits added generic names (`myplugin.php`, `class-*.php`), generic templates, corrected package names and a tidier settings class, and removed the old files (`f4dca3a`, `308d706`, `ee919f9`).

### Stage 4. Docker and the first releases (23–24 June 2026)

- **Problem:** the repo had no local environment and no release build. My reasons are **unconfirmed**.
- **What changed:**
  - Docker setup, `.distignore`, `uninstall.php` and `readme.txt`.
  - A GitHub Actions workflow that built a zip when a version tag was pushed. It was reworked several times the same evening.
  - Six releases, v1.0.0 to v1.0.5, in about four and a half hours.

### Stage 5. "The best starter kit for any plugin" (14 November 2026, night)

This is the first stage with transcripts.

- **Problem:** I wanted this repo to be the best starting point for any plugin. A review found real faults: a tracked `.env`, a class file whose name didn't match its class, activation hooks that relied on a global variable, and an uninstall that never ran.
- **Decisions and why:**
  - **Keep the plugin at the repo root**, not in a `plugin/` folder. The repo can then be cloned straight into `wp-content/plugins`, and Composer, `@wordpress/scripts`, wp-env and the packaging tools expect that layout. `.distignore` keeps development files out of the zip.
  - **Squash merge.** One pull request becomes one commit, one release and one thing to revert.
  - **Commits carry only my own identity.** The first two pull requests went out with Claude credits. I had them removed, which meant rewriting and force-pushing `main`.
  - **Put the rules in my global Claude settings.** Memory is stored per project, so rules I had set in another repo weren't known here.
- **What changed:**
  - The faults were fixed ([B#2](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/2)).
  - Testing in a real Docker WordPress then showed a port clash with another project, so the ports became configurable ([B#4](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/4)).

### Stage 6. The repo standard (14 November 2026, morning)

- **Problem:** I wanted every plugin and theme repo to work the same way: ignore files, automatic releases, a deploy with an on/off switch, a protected `main`, and issue → branch → pull request.
- **Decisions and why:**
  - **Build the changelog from closed issues**, so a pull request with several changes still lists each one.
  - **Release only when something that ships has changed.**
  - **Deploys start switched off** (`DEPLOY_ENABLED`), so adopting the standard can't upload anything by accident.
  - **Composer is for development only.** An autoloader through Composer was added in [B#10](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/10) and removed the same morning in [B#19](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/19), so that a fresh clone can be activated without `composer install`.
  - **A setup script for GitHub settings**, because a template repo copies files but not rulesets, labels or variables.
  - The release and deploy workflows were modelled on ones I already used in another repo.
- **What changed:**
  - Composer tooling, coding standards, translations, JS/CSS linting and CI ([B#10](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/10)).
  - The standard itself, released as **v2.0.0** ([B#19](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/19)).
- **What went wrong:** the text of [B#19](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/19) contained a "skip CI" phrase. The squash commit inherited it and GitHub skipped the release, which I then ran by hand. Never writing those phrases in a pull request is now a rule.

### Stage 7. Modern code with working examples (14 November 2026, afternoon)

- **Problem:** the code was still old-style, with 984 coding-standard errors. I also needed the setup to be repeatable in other repos.
- **Decisions and why:**
  - **Namespaces, one class per file, and a shared `Api` base class.** Each part of a plugin gets its own file. Elementor support was dropped from the plan.
  - **`WPGenius\MyPlugin` as the namespace**, with post types in their own folder because they register on every request, not only in the admin.
  - **Commit the compiled blocks**, so a clone works without a build step. CI checks that they're up to date.
  - **The skill downloads the boilerplate instead of keeping its own copies**, so there is one source to maintain.
- **What changed:**
  - The first `/repo-standard` skill, installed only on my computer.
  - Release scripts that also work for themes ([B#34](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/34)).
  - The rework, released as v2.0.1 ([B#35](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/35)).

### Stage 8. Ready to share (14 November 2026, afternoon to early evening)

- **Problem:** a personal skill can't be used by anyone else. The next release, v2.0.2, was also a false one: only the `.distignore` file had changed.
- **Decisions and why:**
  - **Publish the skill as a Claude Code plugin**, at first inside the boilerplate repo ([B#39](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/39)).
  - **Compare the built packages.** A release now happens only when the zip differs from the last released one ([B#46](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/46)).
- **What changed:**
  - Plugin Check in CI, community files and the rename script, v2.0.3 ([B#46](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/46)).
  - A browser demo with WordPress Playground ([B#48](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/48)).
  - PHPStan and a REST example, v2.0.4 ([B#51](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/51)).
  - Screenshots and an Interactivity API block, v2.0.5 ([B#58](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/58)).

### Stage 9. Its own repo, and an outside review (14 November 2026, evening)

- **Problem:** I wanted any Claude user to be able to install the skill, without a team plan or a copy in every repo. I also wanted an independent opinion of the boilerplate.
- **Decisions and why:**
  - **A separate repo, and one repo per skill.**
  - **The name `wp-repo-standard`**, picked from a comparison of several names.
  - **Check every claim in the outside review first.** I had ChatGPT review the boilerplate. About two-thirds of its points held up. The rest would have turned the boilerplate into a generator product, so I declined them.
- **What changed:**
  - wp-repo-standard v1.0.0, and the plugin removed from the boilerplate ([B#70](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/70)).
  - **First batch, v2.0.6 ([B#71](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/71)):** the rename script wrote a wrong file name, CI didn't block merges, release lookups hid errors, uninstall left data behind, multisite was incomplete, and "Load more" failed on cached pages. Matching fixes went into the plugin as v1.0.1 ([S#7](https://github.com/wpgenius/wp-repo-standard/issues/7)).
  - **Second batch, v2.0.7 ([B#82](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/82)):** a required capability check, integration tests in a real WordPress, a ten-minute walkthrough, and the linked-issue rule as a choice.
  - `rename.sh --minimal`, v2.0.8 ([B#83](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/83)).

### Stage 10. First directory submission (14–15 November 2026, night)

- **Problem:** the Claude plugin directory first held the plugin because its scripts ran downloaded code and used the GitHub login. It then refused v1.0.2, because only Verified organisations may ship script files.
- **Decision and why:** remove every script instead of waiting for verification, because that could go live without depending on someone else's timeline.
- **What changed:**
  - Scripts that used no login, v1.0.2 ([S#10](https://github.com/wpgenius/wp-repo-standard/issues/10)), and a "Data and network use" section in the README ([S#12](https://github.com/wpgenius/wp-repo-standard/issues/12)).
  - All scripts turned into written steps, and the plugin moved into its own subfolder, **v1.1.0** ([S#15](https://github.com/wpgenius/wp-repo-standard/issues/15)). I submitted it again.
  - A pointer in the boilerplate's README, because I was worried people wouldn't find the new repo ([B#86](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/86)).

### Stage 11. Real runs find the real bugs (15–16 November 2026)

- **Problem:** `adopt` hadn't been run from start to finish on a real repo since the scripts were removed.
- **Decisions and why:**
  - **Run it on real plugins and fix what breaks.**
  - **`adopt` only proposes code restructuring and never does it unasked.** I questioned this after a run left old code as it was, then decided to leave it for now.
- **What changed:**
  - A test run found 3 bugs, v1.1.2 ([S#22](https://github.com/wpgenius/wp-repo-standard/issues/22)).
  - Two real plugins found 7 more, v1.1.3 ([S#30](https://github.com/wpgenius/wp-repo-standard/issues/30)), and 5 more, v1.1.4 ([S#36](https://github.com/wpgenius/wp-repo-standard/issues/36)).
  - Two boilerplate bugs were fixed as well: a duplicated changelog entry, and PHPCS scanning other worktrees ([B#93](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/93)).
  - A new "stacked layers" icon, v1.1.5 ([S#38](https://github.com/wpgenius/wp-repo-standard/issues/38)), and checks on the Playground demo and Plugin URI, v1.1.6 ([S#41](https://github.com/wpgenius/wp-repo-standard/issues/41)).

### Stage 12. Ideas put aside for later (17 November 2026)

- **Problem:** Anand Upadhye gave me four ideas: security during development, a requirements file and `CLAUDE.md` in every repo, reporting problems back, and a security review agent.
- **Decision and why:** record them as issues and pick them up after WordCamp Bengaluru ([S#42](https://github.com/wpgenius/wp-repo-standard/issues/42) to [S#45](https://github.com/wpgenius/wp-repo-standard/issues/45)).
- **What changed:** problem reporting was built in stage 13. The other three are still open.

### Stage 13. WordPress.org submissions, and the directory again (25–27 November 2026)

- **Problem:**
  - WordPress.org reviews of my own plugins showed what a submission needs.
  - The Claude directory held v1.1.6 for a command that downloads and runs code, refused v1.1.7 and v1.1.9 for downloading the boilerplate unpinned, and refused v1.1.10 over the icon.
- **Decisions and why:**
  - **Apply for organisation verification** (by 25 November).
  - **A `submit` command.** It isn't called "release", because releases are automatic.
  - **Pin the boilerplate to one checked commit.** The directory asked for this. The cost is that a boilerplate improvement reaches users only through a new plugin release, so a weekly workflow proposes the update.
  - **Take the icon out until the organisation is verified** ([S#59](https://github.com/wpgenius/wp-repo-standard/issues/59) tracked putting it back).
  - **Report problems by who found them.** Everyone else is offered a GitHub issue. My own runs report to my maintenance session.
- **What changed:**
  - No download-and-run command, v1.1.7 ([S#49](https://github.com/wpgenius/wp-repo-standard/issues/49)).
  - `submit`, plus two WordPress skills added to every repo by default, v1.1.8 ([S#52](https://github.com/wpgenius/wp-repo-standard/issues/52)).
  - A submission-ready boilerplate, v2.0.9 ([B#107](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/107)), and a pre-submission check that works for any plugin, v2.0.10 ([B#112](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/112)).
  - The pinned standard, v1.1.10 ([S#57](https://github.com/wpgenius/wp-repo-standard/issues/57)), and the icon removed, v1.1.11 ([S#60](https://github.com/wpgenius/wp-repo-standard/issues/60)). That version passed the scan and I asked for it to be published.
  - Problem reporting, v1.1.14 ([S#65](https://github.com/wpgenius/wp-repo-standard/issues/65)).
- **What went wrong:** PHPCS reported success in Claude Code worktrees after checking **zero files**, because an exclude rule matched the worktree's own path. It was fixed in [B#114](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/114), and `adopt` now checks that files were scanned ([S#67](https://github.com/wpgenius/wp-repo-standard/issues/67)).

### Stage 14. Living with the standard (27–30 November 2026)

- **Problem:** running `adopt` again couldn't tell my own changes from updates to the standard. Several merges in a row each caused a deploy. A readme-only change still shipped a version.
- **Decisions and why:**
  - **Record which standard a repo uses**, in `.github/standard-version`.
  - **Deploy only the newest release.** Each merge still makes its own release, but a deploy waits 15 minutes and gives way to a newer one.
  - **Add `release:skip`**, and give changelogs dates and type prefixes. This began with [S#82](https://github.com/wpgenius/wp-repo-standard/issues/82) from Satyam Vishwakarma, and I added ideas of my own.
- **What changed:**
  - Update runs, v1.1.17 ([S#72](https://github.com/wpgenius/wp-repo-standard/issues/72)).
  - Go-live steps and the `assets` command, v1.1.19 ([S#79](https://github.com/wpgenius/wp-repo-standard/issues/79)).
  - Strict pre-submission checks in CI ([B#121](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/121)) and newest-only deploys ([B#123](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/123)).
  - README badges, v1.1.21 ([S#85](https://github.com/wpgenius/wp-repo-standard/issues/85)), and the changelog style, v1.1.22 ([B#129](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/129), [S#83](https://github.com/wpgenius/wp-repo-standard/issues/83)).
  - A fix for `release:skip`, which an earlier `.distignore`-only commit could override ([B#131](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/131), v1.1.23).

### Stage 15. Names and warnings (6–7 December 2026)

- **Problem:** a plugin whose brand name starts with "wp" always gets a Plugin Check warning, although WordPress.org allows such names. The strict check could therefore never pass.
- **Decision and why:** list accepted warnings in a file that belongs to each plugin. Editing the shared script would be undone by the next `adopt`.
- **What changed:**
  - Accepted warnings ([B#135](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/135), v1.1.25), and steps for renaming a plugin before approval, v1.1.24 ([S#92](https://github.com/wpgenius/wp-repo-standard/issues/92)).
  - Lokesh Budhrani opened [S#94](https://github.com/wpgenius/wp-repo-standard/issues/94) (outdated docs) and [S#96](https://github.com/wpgenius/wp-repo-standard/issues/96) (support for other coding agents), with pull requests.

### Stage 16. When should WordPress.org get a release? (10–13 December 2026)

- **Problem:** every merge that changes the zip can reach every site as an update. WordPress.org guideline 14 asks plugins to avoid frequent commits.
- **Decision and why:**
  - Satyam proposed that WordPress.org deploys happen only when the developer asks ([S#98](https://github.com/wpgenius/wp-repo-standard/issues/98), [B#138](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/138)). I accepted the boilerplate part on 26 December.
  - The wider question of batching deploys was written up with options in [S#101](https://github.com/wpgenius/wp-repo-standard/issues/101). It is **still open**.
- **What changed:** nothing was merged in these days.

### Stage 17. Themes (13–17 December 2026)

- **Problem:** the commands were built around plugins, but my standard was meant for themes too. Separately, a WordPress.org reviewer rejected a plugin built on the boilerplate, because its zip held only minified block code (guideline 4).
- **Decisions and why:**
  - **Two separate starter repos, one for classic themes and one for block themes**, instead of one repo with two variants. The release scripts need the theme at the repo root.
  - **Ship the readable block sources** next to the compiled ones.
  - **Check a plugin's name before submitting it**, so that a naming problem shows up before review.
- **What changed:**
  - Both theme starters created on 15 December.
  - Tested up to 7.2, v2.0.11 ([B#143](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/143)). Block sources shipped, v2.0.12 ([B#145](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/145)).
  - The name check ([B#141](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/141), v1.1.27).
  - Theme submissions in `submit`, v1.1.29 ([S#110](https://github.com/wpgenius/wp-repo-standard/issues/110)), extended after auditing a real block theme, v1.1.30 ([S#112](https://github.com/wpgenius/wp-repo-standard/issues/112)). Everything found in that audit had passed Theme Check.
  - Support for the classic starter's structure, v1.1.31 ([S#114](https://github.com/wpgenius/wp-repo-standard/issues/114)).
  - Directory images taken from `main`, and an images-only deploy ([B#151](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/151), v1.1.32). Before this, images merged after a release never reached WordPress.org.

### Stage 18. Public in the directory (26 December 2026)

- **Problem:** a reviewer had put one of my plugins on hold over an unneeded WordPress core include. Meanwhile the plugin had become public, and its docs didn't mention themes.
- **Decisions and why:**
  - **One larger release instead of several small ones**, because every merge makes a version.
  - **Test everything before merging.**
  - **Accept Satyam's two boilerplate changes** and include them in the same plugin release.
  - **Put the icon back**, since the listing now showed the Verified badge.
- **What changed:**
  - Checks for core includes ([B#153](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/153)) and for readme claims that disagree, v1.1.33 ([S#119](https://github.com/wpgenius/wp-repo-standard/issues/119)).
  - Rename fixes, v2.0.13 ([B#158](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/158)).
  - Clearer commit messages on WordPress.org ([B#137](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/137)), and WordPress.org deploys only on request unless `WPORG_AUTO_DEPLOY=true` ([B#139](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/139)).
  - Theme support in `new`, `adopt` and `assets`, the directory link and the icon, **v1.1.34** ([S#121](https://github.com/wpgenius/wp-repo-standard/issues/121)).
- **What went wrong:** [B#137](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/137) gave images-only deploys the wrong commit message, fixed the same day ([B#160](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/160)). The new name check called a name clear when its searches had simply found nothing, fixed in [B#162](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/162).

### Stage 19. After the launch (27–29 December 2026)

- **Problem:** v1.1.34 went live with scanner warnings, and the README didn't say that protecting `main` on a private repo needs a paid GitHub plan.
- **Decision and why:** leave the code alone. The warnings look like false alarms, because nothing in the plugin runs the file they mention. This is a judgement, not something the directory confirmed.
- **What changed:** the README note and the classic starter's new version, **v1.1.35** ([S#128](https://github.com/wpgenius/wp-repo-standard/issues/128)).
- **Open pull requests:** I had [S#97](https://github.com/wpgenius/wp-repo-standard/issues/97) and [S#99](https://github.com/wpgenius/wp-repo-standard/issues/99) reviewed, brought up to date with `main`, and a list of improvements posted on each. I decided to wait for their authors, so neither is merged.
- **This history** was written on 28 December to be kept in the repo ([S#129](https://github.com/wpgenius/wp-repo-standard/issues/129)).

### Stage 20. The backlog: security and requirements (29 December 2026)

- **Problem:** three of Anand's November ideas were one-line notes: security during development ([S#42](https://github.com/wpgenius/wp-repo-standard/issues/42)), a requirements file and `CLAUDE.md` ([S#43](https://github.com/wpgenius/wp-repo-standard/issues/43)), and a security review agent ([S#45](https://github.com/wpgenius/wp-repo-standard/issues/45)).
- **Decisions and why:**
  - I stopped the first attempt to build straight from those lines and had the plan discussed first.
  - The review is a command, not an agent, because I didn't want it to depend on what a Claude plan offers. `submit` runs the same checklist. A subagent is only offered, for large code bases.
  - CI blocks security errors only on the lines a pull request changes. I wanted nobody to get stuck or confused while adopting the standard, and older plugins have older findings.
  - In a public repo, serious findings go to the user and to GitHub's private advisories, never into issues.
  - `AGENTS.md` holds the instructions and `CLAUDE.md` imports it, so one text serves Claude Code and other agents. [S#43](https://github.com/wpgenius/wp-repo-standard/issues/43) was therefore built together with [S#96](https://github.com/wpgenius/wp-repo-standard/issues/96), on Lokesh's work in [S#97](https://github.com/wpgenius/wp-repo-standard/issues/97).
  - Existing plugins get a draft from their code, and questions only where it needs correcting. New ones get the questions first.
- **What changed:**
  - All three starters: a Security job, `REQUIREMENTS.md`, `AGENTS.md` and `CLAUDE.md` ([B#165](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/165) and the same change in both theme starters).
  - Boilerplate **v2.0.14**: two small hardening fixes that the new review found in its own code ([B#168](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/168)).
  - Plugin **v1.2.0**: `/wp-repo-standard:security`, and security steps in `adopt`, `new` and `submit` ([S#131](https://github.com/wpgenius/wp-repo-standard/issues/131)).
  - Plugin **v1.3.0**: requirements and agent files, and an `AGENTS.md` that lets other coding agents run the commands ([S#132](https://github.com/wpgenius/wp-repo-standard/issues/132)).
  - All three starters: the linked-issue check no longer accepts an issue number that doesn't exist ([B#170](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/170), [classic theme #26](https://github.com/wpgenius/wordpress-classic-theme-boilerplate/pull/26), [block theme #18](https://github.com/wpgenius/wordpress-block-theme-boilerplate/pull/18)). CI only, so no release.
- **What went wrong:**
  - The first version of the CI script passed while a new hole was in the change, in two cases, although its own tests and CI were green. The first fix then blocked very large clean changes. Both were found by testing it separately, before the merge.
  - The linked-issue check passed for a pull request that only named a missing issue. `gh api` prints the "not found" error where the script expected an issue title, so the error counted as an issue. It was found while turning the check into a shared action ([S#137](https://github.com/wpgenius/wp-repo-standard/issues/137)).
  - The co-author line for Lokesh in [S#132](https://github.com/wpgenius/wp-repo-standard/issues/132) didn't work: GitHub wrapped the long line in the squash commit, so it isn't recognised. The credit was added with the next change to this file.
- **Not tested:** no command has been run in another coding agent yet. The README says so.

### Stage 21. A link back to the standard (29–30 December 2026)

- **Problem:** repos set up with `new` or `adopt` keep no link to this one, so nobody there hears when the standard changes. I also wanted GitHub's "Used by" list to show who uses it.
- **Decisions and why:**
  - The dependency must do real work, not only raise a count. The linked-issue check becomes a shared action in this repo, and Dependabot then announces new versions ([S#137](https://github.com/wpgenius/wp-repo-standard/issues/137)).
  - The copied files don't update by themselves. The repo's agent offers `adopt` again, and the changes arrive as a normal pull request. Nothing is merged automatically.
  - Each repo pins the action from the release of the plugin version that set it up, because that is the version that was reviewed. If the release can't be found, the repo keeps the copied check.
  - A change to the action alone now makes a release too, because Dependabot follows release tags.
  - The answers are stored in `.github/standard-version`, so nobody is asked twice and a removed badge stays removed.
  - Users are asked first, because a public repo's name can appear in the public list. A README badge is a second, separate choice ([S#138](https://github.com/wpgenius/wp-repo-standard/issues/138)).
- **What changed:**
  - The shared action in `linked-issue/` ([S#142](https://github.com/wpgenius/wp-repo-standard/issues/142)). A draft pull request in another public repo of mine used it: the check failed without a linked issue and passed with one.
  - Plugin **v1.4.0**: `new` and `adopt` offer the update notices and the badge; the pins move to the starters with the linked-issue fix; the plugin's `AGENTS.md` is now `other-agents.md`.
- **What went wrong:**
  - The first wording of the update notice in `AGENTS.md` didn't work: in a test, an agent given another task never mentioned the waiting update. It is now a check to run in every session. In five test sessions it spoke up in the three with an update and stayed quiet in the two without.
  - Turning the check into an action showed that it accepted issue numbers that don't exist (stage 20).
  - The plugin directory refused v1.3.0 on all three pushes with only "Review didn't finish", so v1.2.0 stayed the published version. v1.3.0 had added an `AGENTS.md` to the plugin folder, a file name the directory lists as one it doesn't normally accept. It was renamed. v1.4.0 then passed at the first try. Whether the rename was the reason is **unconfirmed**: the directory's note about files outside its allowed list is still there.
  - An earlier version of this section said v1.3.0 had passed on a second try. That was wrong: the version that went live was v1.2.0.

### Stage 22. Learning from the first real theme run (30 December 2026)

- **Problem:** the test runs of v1.4.0 and the first real `adopt` update of a block theme found two dozen small gaps ([S#146](https://github.com/wpgenius/wp-repo-standard/issues/146)). Adopt was written for plugins first, and it showed.
- **Decisions and why:**
  - The commands say which plugin version is running. The desktop app had loaded v1.2.0 from its own copy although v1.4.0 was installed too, and nothing noticed.
  - `.github/standard-version` also records which starter the commit came from. Older themes recorded a boilerplate commit, so the list of changes couldn't be made.
  - `adopt` doesn't add the monthly skills workflow. It needs a GitHub permission that many repos keep off, and each `adopt` run refreshes the skills anyway.
  - For a theme under review, `adopt` says whether the zip changes and offers to skip the release, so the latest release stays the one under review.
- **What changed:** plugin **v1.4.1**: fixes in `adopt`, `new`, `submit` and the rules. All three starters: a cleaner translation header after a rename, a script comment that a rename no longer changes, and a note about that GitHub permission ([B#174](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/174), [classic theme #30](https://github.com/wpgenius/wordpress-classic-theme-boilerplate/pull/30), [block theme #22](https://github.com/wpgenius/wordpress-block-theme-boilerplate/pull/22)).
### Stage 23. Deploys only on request (30 December 2026)

- **Problem:** the boilerplate had made WordPress.org deploys manual by default on 26 December ([B#139](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/139)), but the plugin's own instructions still told Claude to run deploys and switch them on with a general yes.
- **Decision and why:** I merged Satyam's [S#99](https://github.com/wpgenius/wp-repo-standard/issues/99) after bringing it up to date with `main`. A WordPress.org release reaches every site and can't be taken back, so only an explicit request, or a clear yes to a question that names the tag or the setting, counts. A yes to a plan or a merge doesn't. A dry run is still fine.
- **What changed:** a "Deploys only on request" rule; `assets` and `submit` offer deploys instead of running them, and switch on `DEPLOY_ENABLED` or `WPORG_AUTO_DEPLOY` only on request ([S#98](https://github.com/wpgenius/wp-repo-standard/issues/98)).

### Stage 24. Follow-up to the deploy rule (30 December 2026)

- **Problem:** two points of the review of [S#99](https://github.com/wpgenius/wp-repo-standard/issues/99) were missed at its merge.
  - `adopt` still took one answer for both switching deploys on and the first deploy, before the tag was known ([S#148](https://github.com/wpgenius/wp-repo-standard/issues/148)).
  - The squash commit credited an AI tool. The line came from a commit in the pull request, not from its description.
- **Decision and why:** I replaced the last two commits on `main` and moved the v1.4.2 tag to them. This is an exception to the rule against force-pushing. The files are identical, and no repo used that version yet.
- **What changed:** `adopt` asks again after the merge, naming the tag. The required check in this repo now fails a pull request that credits an AI tool ([S#149](https://github.com/wpgenius/wp-repo-standard/issues/149)).

### Stage 25. Props Bot (30 December 2026)

- **Problem:** outside contributors were credited by hand, and it was easy to miss someone who reviewed or reported the issue.
- **Decision and why:** I had raised WordPress's [Props Bot](https://github.com/WordPress/props-bot-action) on 29 December, and it was put off because there were few contributors and its only release is from February 2024. I decided to add it after all, in this repo only. It is pinned to a reviewed commit, because that release doesn't leave out AI tools.
- **What changed:** a workflow comments on each pull request with the people to credit. The lines are still pasted by hand ([S#151](https://github.com/wpgenius/wp-repo-standard/issues/151)).
- **Correction:** its first runs didn't start, because GitHub blocks the `pull_request_target` event on public repos by default. It now uses `pull_request`. On a pull request from a fork, the list comes with the first comment ([S#157](https://github.com/wpgenius/wp-repo-standard/issues/157)).

### Stage 26. The link to this repo is standard (30 December 2026)

- **Problem:** `new` and `adopt` asked whether a repo wants the update notices and the badge ([S#153](https://github.com/wpgenius/wp-repo-standard/issues/153)). And someone who continued a project on another computer didn't get the plugin, with nothing to tell them ([S#154](https://github.com/wpgenius/wp-repo-standard/issues/154)).
- **Decision and why:** I want an open community around the standard, so every repo gets the link and the badge without a question. The report and the pull request still say what was added. Someone who removes one keeps it removed.
- **What I learned:** a repo's settings can register the marketplace and turn the plugin on, but Claude Code doesn't install it from there. Each person installs it once per computer, so `AGENTS.md` makes the agent offer that.
- **What changed:** plugin **v1.5.0**: the shared check, the badge and the plugin in `.claude/settings.json` are always added. Offering Props Bot to public repos follows separately ([S#155](https://github.com/wpgenius/wp-repo-standard/issues/155)).

### Stage 27. Props Bot for others, and why to use this (30 December 2026)

- **Problem:** Props Bot helped only this repo, and the READMEs listed features without saying why someone should pick this.
- **Decision and why:** unlike the link and the badge, Props Bot is a question, and only for public repos: it sends contributors' GitHub usernames to WordPress.org, so the owner decides ([S#155](https://github.com/wpgenius/wp-repo-standard/issues/155)).
- **What changed:** plugin **v1.6.0**: `new` and `adopt` offer Props Bot, the three starters carry its workflow ([B#176](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/176), [classic theme #35](https://github.com/wpgenius/wordpress-classic-theme-boilerplate/pull/35), [block theme #25](https://github.com/wpgenius/wordpress-block-theme-boilerplate/pull/25)), update runs leave fewer leftovers ([S#159](https://github.com/wpgenius/wp-repo-standard/issues/159)), and both READMEs say at the top what you gain ([S#158](https://github.com/wpgenius/wp-repo-standard/issues/158)).

### Stage 28. Admin screens: PHP or React (30 December 2026)

- **Problem:** I had forked LUBUS's [WPUI](https://github.com/lubusIN/wpui), a set of admin layouts made from WordPress's React components, and wondered whether plugins made with `new` could use it to build admin screens faster.
- **What I learned:** the settings screen of a published gallery plugin was rebuilt with React as a local trial. It was better to use, but mostly because of its layout. React made no speed difference on WordPress 7.2 and was slower on 5.8.
- **Decision and why:** the layout and saving rules become a guide for every plugin. `new` asks which kind of screen is wanted, with PHP as the default. WPUI is a source of ideas, not a dependency. A ready-made React example waits until a real plugin needs it ([B#177](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/177)).
- **What changed:** plugin **v1.7.0**: `admin-screens.md` and the question ([S#161](https://github.com/wpgenius/wp-repo-standard/issues/161)), and small gaps in `new` ([S#162](https://github.com/wpgenius/wp-repo-standard/issues/162)).

### Stage 29. Forks don't release (30 December 2026)

- **Problem:** a contributor to a plugin on the standard reported that syncing `main` in a fork started the Release workflow there, and it failed. All three starters and this repo had the same gap.
- **Decision and why:** the Release job is skipped in forks. With more outside contributors, failed runs in every fork would look like broken projects. A fork that is a project of its own opts in with `RELEASE_ON_FORK=true`.
- **What changed:** plugin **v1.7.1**: `adopt` checks whether a repo is a fork and asks what it's for ([S#164](https://github.com/wpgenius/wp-repo-standard/issues/164)). The starters' release workflows got the same rule ([B#179](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/179), [classic theme #37](https://github.com/wpgenius/wordpress-classic-theme-boilerplate/pull/37), [block theme #27](https://github.com/wpgenius/wordpress-block-theme-boilerplate/pull/27)).

## 3. Every feature

### Boilerplate: the plugin code

- Namespaced classes, one per file, with a small autoloader that needs no Composer.
- `Api` base class: settings, request checks (nonce and a required capability), templates a theme can override, emails with placeholders, asset helpers.
- Settings page built from one array, with 12 field types cleaned by type and stored in one option. A saved password is never printed.
- Admin area: scripts and styles only on the plugin's own screens, a Settings link, and a "View details" popup filled from `readme.txt`.
- Front end: assets loaded only when used, a shortcode with "Load more", and overridable templates.
- REST endpoint with validated arguments and a response schema.
- Admin AJAX example that sends a test report.
- Daily report email by cron, scheduled on activation and removed on deactivation.
- Example post type with a category taxonomy and an image column.
- Two blocks: a dynamic "Latest items" block, and a live filter built with the Interactivity API.
- Installer with a database table and schema version, multisite support, and an uninstall that deletes data only when the user chose that.
- Late escaping of output, direct-access guards in built files, and a `.pot` translation file.
- Third-party notices, and readme sections for external services and source code.
- Requires WordPress 6.5 and PHP 7.4. Licensed GPL-3.0-or-later.

### Boilerplate: starting a new plugin

- `bin/rename.sh`: asks for the name and details, renames files and strings, resets the version to 1.0.0 and clears the changelog. `--minimal` leaves out the larger examples, and `--full` keeps them.
- `bin/setup-github.sh`: squash-only merges, labels, variables, the production environment, private vulnerability reporting and the "Protect main" ruleset.
- `REQUIREMENTS.md` to fill in, and `AGENTS.md` and `CLAUDE.md` for coding agents. They don't ship.
- Docker setup with configurable ports, and wp-env.
- A Playground demo that opens in the browser.
- A walkthrough: your first feature in 10 minutes.
- Two WordPress skills for Claude, copied from WordPress/agent-skills, with a monthly sync.

### Boilerplate: releases and deploys

- Automatic versions on merge, only when the zip changes. Labels choose a minor or major version.
- Changelog from closed issues, with dates and Security, Enhancement, Fix and Maintenance prefixes.
- `changelog:skip` hides a line. `release:skip` holds back a change that needn't ship alone.
- The version, stable tag and changelog are written back to `main`. An entry written by hand is kept.
- The release stops if a GitHub lookup fails.
- Deploy by FTPS, SSH or WordPress.org SVN, off until `DEPLOY_ENABLED=true`. A manual run can test the settings without uploading.
- Only the newest release deploys, after a wait that can be changed.
- WordPress.org deploys by hand by default. `WPORG_AUTO_DEPLOY=true` makes them automatic.
- Directory images come from `main`, with an images-only deploy.

### Boilerplate: quality checks

- PHP syntax and unit tests on PHP 7.4 to 8.5.
- PHPCS, PHPStan (level 5), and JS and CSS linting.
- A check that the compiled blocks are up to date.
- Integration tests on the oldest supported and the latest WordPress, single site and multisite.
- WordPress Plugin Check on the package as it ships.
- A test of the rename script, full and minimal.
- Pre-submission checks: activation, notices, inline code, leftovers after uninstall, core includes, accepted warnings, and a strict mode for CI.
- A plugin name check against WordPress.org naming rules and existing plugins.
- Security checks (escaping, input, nonces, SQL) that block only on the lines a change touches; `composer security` lists every finding.
- One required "CI" result, and a linked-issue check that can be switched off.
- Dependabot for actions, npm and Composer.
- Contributing guide, security policy, and issue and pull request templates.

### Plugin: the five commands

| Command | What it does |
|---|---|
| `new` | Asks plugin, classic theme or block theme, checks a plugin's name, renames the matching starter, creates and protects the repo, and pushes so the first release is v1.0.0. |
| `adopt` | Audits an existing repo, asks one round of questions, opens issues and one pull request with the standard files, and applies the GitHub settings. It only proposes code restructuring. A later run updates the repo to the current standard. |
| `submit` | Audits a plugin or theme against what WordPress.org reviewers flag, runs the checks, fixes the findings, drafts replies to reviewers, and covers renaming and going live. |
| `security` | Reviews a plugin or theme, or only the current branch, for security holes, and looks up known problems in bundled libraries. It fixes nothing without a yes. |
| `assets` | Makes the icon, banner and screenshots for a plugin, or the one screenshot for a theme, and ships them through a pull request. |

### Plugin: how it works

- Three starters, each pinned to a checked commit. A weekly workflow proposes a new boilerplate pin.
- Only text files and an icon: no scripts, and CI blocks other file types.
- Ignore files are merged with the repo's own rules, not replaced.
- A preview of exactly what the zip will contain.
- `REQUIREMENTS.md`, `AGENTS.md` and `CLAUDE.md` in every repo. Existing files are extended, never replaced.
- An `other-agents.md` in the plugin, so other coding agents can follow the commands.
- README badges after `new` and `adopt`, with an optional "Built with WP Repo Standard" one.
- Optional update notices: the linked-issue check as a shared action that Dependabot keeps current.
- Problem reports shown first and sent only after a yes, with project details left out.
- A README section on which outside services are contacted.

## 4. Who contributed

| Who | What |
|---|---|
| **Makarand Mane** (owner) | The idea, the decisions, and nearly all commits, issues and pull requests in both repos. |
| **Satyam Vishwakarma** (`askhellosatya`) | Two merged boilerplate changes: [B#137](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/137) and [B#139](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/139). One merged plugin change: [S#99](https://github.com/wpgenius/wp-repo-standard/issues/99). Issues [B#136](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/136) and [B#138](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/138), and [S#75](https://github.com/wpgenius/wp-repo-standard/issues/75), [S#82](https://github.com/wpgenius/wp-repo-standard/issues/82), [S#86](https://github.com/wpgenius/wp-repo-standard/issues/86), [S#87](https://github.com/wpgenius/wp-repo-standard/issues/87) and [S#98](https://github.com/wpgenius/wp-repo-standard/issues/98). |
| **Lokesh Budhrani** (`ledgerbylokesh`) | Issues [S#94](https://github.com/wpgenius/wp-repo-standard/issues/94) and [S#96](https://github.com/wpgenius/wp-repo-standard/issues/96). [S#95](https://github.com/wpgenius/wp-repo-standard/issues/95) was closed and its fixes included in [S#121](https://github.com/wpgenius/wp-repo-standard/issues/121). The commands for other coding agents ([S#97](https://github.com/wpgenius/wp-repo-standard/issues/97)), which [S#132](https://github.com/wpgenius/wp-repo-standard/issues/132) is built on. |
| **Anand Upadhye** | Four ideas ([S#42](https://github.com/wpgenius/wp-repo-standard/issues/42) to [S#45](https://github.com/wpgenius/wp-repo-standard/issues/45)). All four are built. |
| **WordPress/agent-skills** | The two WordPress skills bundled with the boilerplate (GPL-2.0-or-later). |
| **Bots** | The release bot (15 commits in the boilerplate, 41 in the plugin) and Dependabot (3 merged pull requests). |

**AI assistance**
- Claude Code did much of the building in the recorded sessions from 14 November 2026: code, issues, pull requests and testing, on my instructions. ChatGPT gave one outside review.
- Whether any AI tool was used before that date is **unconfirmed**.
- My rule is that commits carry no AI credits. Two squash commits on the boilerplate's `main` still have a Claude credit, `177b9d2` and `3cbdd8b`. They came in with the text of [B#137](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/137) and [B#139](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/139).

## 5. Lessons learned

**Testing**
1. **Real runs find what tests don't.** Every early `adopt` run on a real plugin found new bugs.
2. **A clean result can mean nothing was checked.** PHPCS passed with zero files scanned, and a name check passed because its searches were empty, and the linked-issue check took an error message for an issue. Check the count as well.
3. **Automatic checks aren't a review.** WordPress.org reviewers rejected or held plugins that had passed Plugin Check, and a theme that passed Theme Check still needed fixes.
4. **Test the renamed copy.** Several bugs appeared only after the boilerplate got a new name.
5. **Test someone else's tested script yourself.** The CI security script had passed all of its own tests and still missed new holes.

**Releases**

6. **Every merge is a release, so decide what to merge together.** This caused repeated deploys and led to the newest-only wait, `release:skip` and manual WordPress.org deploys.
7. **Compare the package, not the changed files**, to decide whether to release.
8. **Pull request text can have side effects.** One phrase in a description stopped a release.
9. **Start with risky things switched off.** Deploys are off until someone turns them on.

**Working with directories and reviewers**

10. **Read a directory's rules before designing for it.** Scripts, an unpinned download and an icon each cost a refusal or a new version.
11. **Pin what you download.** It is safer for users, but it means a release for each update.
12. **Ship readable sources** next to anything compiled.

**Working with AI and people**

13. **Put permanent rules in global settings.** Rules saved in one project aren't known in another.
14. **Don't rewrite a branch without asking.** I objected when branches were rebased and force-pushed. The rule now is to merge `main` in.
15. **Propose big changes, don't make them.** `adopt` never restructures code unasked.
16. **Check outside advice before acting.** About a third of the outside review wasn't worth doing.
17. **Review contributions for side effects too.** A small, useful change broke the message of another deploy mode.
18. **Shared files need a sync plan.** Three starters share the same workflows, so a fix in one has to reach the others.
19. **Discuss a one-line idea before building it.** The November notes needed decisions that weren't in them.

## 6. Still open

| Item | Subject |
|---|---|
| [S#132](https://github.com/wpgenius/wp-repo-standard/issues/132) | Trying a command in another coding agent |
| [S#101](https://github.com/wpgenius/wp-repo-standard/issues/101) | How to batch WordPress.org deploys |
| [S#137](https://github.com/wpgenius/wp-repo-standard/issues/137) | Whether Dependabot announces a new release to repos that use the shared action. GitHub does count them under "Used by": it listed two on 30 December |

## 7. What I couldn't confirm

- **Everything before 14 November 2026 beyond the commits.** No transcripts exist, so the reasons for stages 1 to 4 are unknown.
- **What "#1" meant in the 2022 commit.**
- **Two November sessions.** The session behind [B#19](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/19), [B#35](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/35) and [B#58](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/58), and the one behind [B#71](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/71) and [B#83](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/83), have no saved transcript here. Their story comes from the pull requests, memory notes and short reports they sent to other sessions, so some of my exact words and reasons are missing.
- **Original commits of 14 November.** `main` was rewritten that night, so the first versions of those commits are no longer in its history.
- **When the plugin became public.** I asked for v1.1.11 to be published on 26 November and noted that it was public on 26 December. The day in between isn't recorded.
- **When the organisation was verified.** I had applied by 25 November, and the badge was visible on 26 December.
- **Why the directory's review of v1.3.0 didn't finish, five times.** Its page gives no reason. v1.4.0 passed.
- **Which file causes the directory's "outside the allowed list" note.** It doesn't say. It accepts the file because the organisation is verified.
- **Why the scanner still warns about `audit.md`.** The directory hasn't explained it.
- **Whether every feature has run for real.** The records I read don't show a real run of newest-only deploys, images-only deploys or `new` for a theme from start to finish.
- **Use by others.** I found no install or usage figures for either project.

## Appendix A. Releases

Dates are in India time.

**Boilerplate (21)**

| Date | Releases |
|---|---|
| 23 Jun 2026 | v1.0.0, v1.0.1, v1.0.2, v1.0.3, v1.0.4 |
| 24 Jun 2026 | v1.0.5 |
| 14 Nov 2026 | v2.0.0, v2.0.1, v2.0.2, v2.0.3, v2.0.4, v2.0.5, v2.0.6, v2.0.7, v2.0.8 |
| 26 Nov 2026 | v2.0.9, v2.0.10 |
| 15 Dec 2026 | v2.0.11, v2.0.12 |
| 26 Dec 2026 | v2.0.13 |
| 29 Dec 2026 | v2.0.14 |

**Plugin (41)**

| Date | Releases |
|---|---|
| 14 Nov 2026 | v1.0.0, v1.0.1, v1.0.2, v1.1.0 |
| 15 Nov 2026 | v1.1.1, v1.1.2, v1.1.3, v1.1.4 |
| 16 Nov 2026 | v1.1.5, v1.1.6 |
| 26 Nov 2026 | v1.1.7, v1.1.8, v1.1.9, v1.1.10, v1.1.11, v1.1.12, v1.1.13, v1.1.14, v1.1.15 |
| 27 Nov 2026 | v1.1.16, v1.1.17, v1.1.18 |
| 28 Nov 2026 | v1.1.19, v1.1.20, v1.1.21 |
| 29 Nov 2026 | v1.1.22 |
| 30 Nov 2026 | v1.1.23 |
| 6 Dec 2026 | v1.1.24, v1.1.25 |
| 15 Dec 2026 | v1.1.26, v1.1.27, v1.1.28, v1.1.29, v1.1.30 |
| 17 Dec 2026 | v1.1.31, v1.1.32 |
| 26 Dec 2026 | v1.1.33, v1.1.34 |
| 28 Dec 2026 | v1.1.35 |
| 29 Dec 2026 | v1.2.0, v1.3.0 |
| 30 Dec 2026 | v1.4.0, v1.4.1, v1.4.2, v1.4.3, v1.5.0, v1.6.0, v1.7.0 |

## Appendix B. Every pull request

**Boilerplate**

| PR | Merged | By | Title |
|---|---|---|---|
| [B#2](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/2) | 14 Nov 2026 | Makarand | Fix repo hygiene and plugin bootstrap issues |
| [B#4](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/4) | 14 Nov 2026 | Makarand | Make Docker host ports configurable via .env |
| [B#10](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/10) | 14 Nov 2026 | Makarand | Add Composer, coding standards, i18n, JS/CSS linting and CI |
| [B#19](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/19) | 14 Nov 2026 | Makarand | Repo standard: automatic releases, deploys, linked issues and setup script |
| [B#34](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/34) | 14 Nov 2026 | Makarand | Release scripts: support WordPress themes |
| [B#35](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/35) | 14 Nov 2026 | Makarand | Rework plugin into a namespaced structure with working examples |
| [B#39](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/39) | 14 Nov 2026 | Makarand | Publish /repo-standard as a Claude Code plugin; README for adopting the standard |
| [B#46](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/46) | 14 Nov 2026 | Makarand | Release only on real package changes, Plugin Check, community files and rename script |
| [B#48](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/48) | 14 Nov 2026 | Makarand | Try it in your browser with WordPress Playground |
| [B#51](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/51) | 14 Nov 2026 | Makarand | PHPStan static analysis and a REST API example |
| [B#58](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/58) | 14 Nov 2026 | Makarand | README screenshots, Interactivity API block and repo-standard skill updates |
| [B#70](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/70) | 14 Nov 2026 | Makarand | Move the Claude Code plugin to wpgenius/wp-repo-standard |
| [B#71](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/71) | 14 Nov 2026 | Makarand | Fix rename, CI gate, release lookups, uninstall, multisite and REST issues |
| [B#82](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/82) | 14 Nov 2026 | Makarand | Capability check, release guard, integration tests, walkthrough and tooling updates |
| [B#83](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/83) | 14 Nov 2026 | Makarand | rename.sh --minimal: start without the example features |
| [B#84](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/84) | 15 Nov 2026 | Dependabot | build: bump the npm group with 8 updates |
| [B#86](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/86) | 15 Nov 2026 | Makarand | README: point to the wp-repo-standard Claude Code plugin near the top |
| [B#90](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/90) | 15 Nov 2026 | Makarand | README: requirements, repeated block example, .distignore wording |
| [B#93](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/93) | 15 Nov 2026 | Makarand | Keep an existing changelog entry on release; PHPCS skips .claude |
| [B#107](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/107) | 26 Nov 2026 | Makarand | Submission-ready: WordPress skills, late escaping, translations, pre-submission checks |
| [B#112](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/112) | 26 Nov 2026 | Makarand | Generic pre-submission runtime check; templates read $args instead of extract() |
| [B#114](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/114) | 26 Nov 2026 | Makarand | PHPCS: anchor folder excludes to the repo root so worktrees are checked |
| [B#116](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/116) | 27 Nov 2026 | Makarand | Pre-submission runtime check: setup results, the plugin's own screen, admin-only hooks |
| [B#121](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/121) | 28 Nov 2026 | Makarand | Strict pre-submission checks in CI; SVN check, blueprint and readme changelog fixes |
| [B#123](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/123) | 28 Nov 2026 | Makarand | Deploy only the newest release when several merge in a row |
| [B#129](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/129) | 28 Nov 2026 | Makarand | Changelog: dated version headings, type prefixes from labels, release:skip |
| [B#131](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/131) | 30 Nov 2026 | Makarand | release:skip no longer overridden by a .distignore-only commit that didn't change the package |
| [B#132](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/132) | 26 Dec 2026 | Dependabot | build: bump brain/monkey from 2.7.0 to 2.8.0 in the composer group |
| [B#133](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/133) | 26 Dec 2026 | Dependabot | build: bump the npm group with 8 updates |
| [B#135](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/135) | 6 Dec 2026 | Makarand | Pre-submission --strict: accept known Plugin Check warnings per plugin |
| [B#137](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/137) | 26 Dec 2026 | Satyam | WordPress.org deploy: descriptive SVN commit messages, and guideline 14 in the README |
| [B#139](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/139) | 26 Dec 2026 | Satyam | WordPress.org: deploy only when the developer asks; WPORG_AUTO_DEPLOY opts in |
| [B#141](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/141) | 15 Dec 2026 | Makarand | Pre-submission: plugin name check |
| [B#143](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/143) | 15 Dec 2026 | Makarand | Bump Tested up to 7.2 |
| [B#145](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/145) | 15 Dec 2026 | Makarand | Ship the readable block sources with the built blocks |
| [B#149](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/149) | 15 Dec 2026 | Makarand | Sync presubmit run.sh and deploy.yml with the theme boilerplates |
| [B#151](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/151) | 17 Dec 2026 | Makarand | Deploy: send WordPress.org directory images from main, and add an images-only run |
| [B#153](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/153) | 26 Dec 2026 | Makarand | Pre-submission: list core file includes for review |
| [B#155](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/155) | 26 Dec 2026 | Makarand | README: update the wp-repo-standard Claude Code plugin notes |
| [B#158](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/158) | 26 Dec 2026 | Makarand | Rename: update package-lock.json and keep JS lint clean with an underscore prefix |
| [B#160](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/160) | 26 Dec 2026 | Makarand | Deploy: images-only WordPress.org runs keep their own commit message |
| [B#162](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/162) | 26 Dec 2026 | Makarand | Name check: search the descriptive part, and review when nothing is found |
| [B#165](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/165) | 29 Dec 2026 | Makarand | Security check on changed lines; REQUIREMENTS.md, AGENTS.md and CLAUDE.md |
| [B#168](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/168) | 29 Dec 2026 | Makarand | Security hardening: filter Load more items; password fields keep the saved value out of the page |
| [B#170](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/170) | 29 Dec 2026 | Makarand | Linked issue check: fail when the referenced issue doesn't exist |
| [B#174](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/174) | 30 Dec 2026 | Makarand | Starter sync fixes: neutral stamp-version.sh example, Actions PR note, renamed .pot header |
| [B#176](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/176) | 30 Dec 2026 | Makarand | Add the Props Bot workflow to credit contributors |
| [B#179](https://github.com/wpgenius/wordpress-plugin-boilerplate/issues/179) | 30 Dec 2026 | Makarand | Release workflow: don't run in forks |

**Plugin**

| PR | Merged | By | Title |
|---|---|---|---|
| [S#2](https://github.com/wpgenius/wp-repo-standard/issues/2) | 14 Nov 2026 | Makarand | CI: fix ShellCheck warning in release-plan.sh |
| [S#7](https://github.com/wpgenius/wp-repo-standard/issues/7) | 14 Nov 2026 | Makarand | Required CI, strict release lookups, bot-only release guard, private repo warning |
| [S#10](https://github.com/wpgenius/wp-repo-standard/issues/10) | 14 Nov 2026 | Makarand | Directory review: self-contained scripts with no logins |
| [S#12](https://github.com/wpgenius/wp-repo-standard/issues/12) | 14 Nov 2026 | Makarand | README: data and network use |
| [S#15](https://github.com/wpgenius/wp-repo-standard/issues/15) | 14 Nov 2026 | Makarand | Plugin in its own folder, with no script files |
| [S#18](https://github.com/wpgenius/wp-repo-standard/issues/18) | 15 Nov 2026 | Makarand | Linked-issue switch; Contributors and minimal examples in new |
| [S#22](https://github.com/wpgenius/wp-repo-standard/issues/22) | 15 Nov 2026 | Makarand | Fixes from a test run of adopt |
| [S#30](https://github.com/wpgenius/wp-repo-standard/issues/30) | 15 Nov 2026 | Makarand | adopt fixes from a real run on a non-boilerplate plugin |
| [S#36](https://github.com/wpgenius/wp-repo-standard/issues/36) | 15 Nov 2026 | Makarand | adopt fixes from a second real run |
| [S#38](https://github.com/wpgenius/wp-repo-standard/issues/38) | 16 Nov 2026 | Makarand | Replace the plugin icon with the stacked-layers design |
| [S#41](https://github.com/wpgenius/wp-repo-standard/issues/41) | 16 Nov 2026 | Makarand | Playground blueprint and Plugin URI checks |
| [S#47](https://github.com/wpgenius/wp-repo-standard/issues/47) | 26 Nov 2026 | Makarand | Icon at the repo root for the plugin directory |
| [S#49](https://github.com/wpgenius/wp-repo-standard/issues/49) | 26 Nov 2026 | Makarand | Remove the download-and-run Node command from adopt |
| [S#52](https://github.com/wpgenius/wp-repo-standard/issues/52) | 26 Nov 2026 | Makarand | Add the submit skill; adopt and new add the WordPress skills |
| [S#54](https://github.com/wpgenius/wp-repo-standard/issues/54) | 26 Nov 2026 | Makarand | Use the boilerplate's pre-submission scripts and asset guard |
| [S#57](https://github.com/wpgenius/wp-repo-standard/issues/57) | 26 Nov 2026 | Makarand | Pin the downloaded standard to a checked commit |
| [S#60](https://github.com/wpgenius/wp-repo-standard/issues/60) | 26 Nov 2026 | Makarand | Remove the icon from the plugin folder until the organisation is verified |
| [S#62](https://github.com/wpgenius/wp-repo-standard/issues/62) | 26 Nov 2026 | Makarand | Adapt the pre-submission scripts and check unguarded asset files |
| [S#64](https://github.com/wpgenius/wp-repo-standard/issues/64) | 26 Nov 2026 | Makarand | Pin the standard to boilerplate main after v2.0.10 |
| [S#65](https://github.com/wpgenius/wp-repo-standard/issues/65) | 26 Nov 2026 | Makarand | Report adopt, new and submit problems back to wp-repo-standard |
| [S#67](https://github.com/wpgenius/wp-repo-standard/issues/67) | 26 Nov 2026 | Makarand | Check that PHPCS scanned files |
| [S#69](https://github.com/wpgenius/wp-repo-standard/issues/69) | 27 Nov 2026 | Makarand | Pin the standard to boilerplate main after the PHPCS excludes fix |
| [S#72](https://github.com/wpgenius/wp-repo-standard/issues/72) | 27 Nov 2026 | Makarand | Adopt update runs: recorded standard, tooling comparison, Dependabot merge |
| [S#74](https://github.com/wpgenius/wp-repo-standard/issues/74) | 27 Nov 2026 | Makarand | Pin the standard to boilerplate main after the runtime check update |
| [S#79](https://github.com/wpgenius/wp-repo-standard/issues/79) | 28 Nov 2026 | Makarand | Go-live steps after approval, Elementor blueprint note, /wp-repo-standard:assets |
| [S#81](https://github.com/wpgenius/wp-repo-standard/issues/81) | 28 Nov 2026 | Makarand | Pin the standard to boilerplate main after the deploy-only-newest change |
| [S#83](https://github.com/wpgenius/wp-repo-standard/issues/83) | 29 Nov 2026 | Makarand | Changelog style: type labels and prefixes, dated headings, release:skip |
| [S#85](https://github.com/wpgenius/wp-repo-standard/issues/85) | 28 Nov 2026 | Makarand | README badges after adopt and new |
| [S#89](https://github.com/wpgenius/wp-repo-standard/issues/89) | 30 Nov 2026 | Makarand | Use the boilerplate's release:skip fix for .distignore-only commits |
| [S#92](https://github.com/wpgenius/wp-repo-standard/issues/92) | 6 Dec 2026 | Makarand | submit: steps for renaming a plugin before approval |
| [S#93](https://github.com/wpgenius/wp-repo-standard/issues/93) | 6 Dec 2026 | Makarand | Accept known Plugin Check warnings in strict pre-submission checks |
| [S#95](https://github.com/wpgenius/wp-repo-standard/issues/95) | closed, not merged | Lokesh | Update docs and PR template for the plugin subfolder and all four commands |
| [S#97](https://github.com/wpgenius/wp-repo-standard/issues/97) | closed, its work merged in [S#132](https://github.com/wpgenius/wp-repo-standard/issues/132) | Lokesh | Make the commands usable from other coding agents |
| [S#99](https://github.com/wpgenius/wp-repo-standard/issues/99) | 30 Dec 2026 | Satyam | Deploy to WordPress.org only when the developer explicitly asks |
| [S#104](https://github.com/wpgenius/wp-repo-standard/issues/104) | 15 Dec 2026 | Makarand | submit: check that readable sources ship with compiled files |
| [S#105](https://github.com/wpgenius/wp-repo-standard/issues/105) | 15 Dec 2026 | Makarand | Check the plugin name against WordPress.org naming rules before submission |
| [S#108](https://github.com/wpgenius/wp-repo-standard/issues/108) | 15 Dec 2026 | Makarand | Pin the standard to boilerplate e741680 |
| [S#110](https://github.com/wpgenius/wp-repo-standard/issues/110) | 15 Dec 2026 | Makarand | submit: prepare and see through a WordPress.org theme submission |
| [S#112](https://github.com/wpgenius/wp-repo-standard/issues/112) | 15 Dec 2026 | Makarand | submit: add what a real block theme review audit found to the theme path |
| [S#114](https://github.com/wpgenius/wp-repo-standard/issues/114) | 17 Dec 2026 | Makarand | Themes: fit the classic theme starter's checks and structure into submit, adopt and new |
| [S#116](https://github.com/wpgenius/wp-repo-standard/issues/116) | 17 Dec 2026 | Makarand | assets/submit: images-only deploy and images from main; Playground CLI on Node 24 |
| [S#119](https://github.com/wpgenius/wp-repo-standard/issues/119) | 26 Dec 2026 | Makarand | submit: readme claims agree; catch unneeded core file includes |
| [S#121](https://github.com/wpgenius/wp-repo-standard/issues/121) | 26 Dec 2026 | Makarand | Theme support across new, adopt and assets; directory link, icon and doc fixes |
| [S#128](https://github.com/wpgenius/wp-repo-standard/issues/128) | 28 Dec 2026 | Makarand | README: protecting main on a private repo needs a paid GitHub plan; pin classic starter v1.1.1 |
| [S#130](https://github.com/wpgenius/wp-repo-standard/issues/130) | 29 Dec 2026 | Makarand | Add HISTORY.md: how the boilerplate and this plugin were built |
| [S#131](https://github.com/wpgenius/wp-repo-standard/issues/131) | 29 Dec 2026 | Makarand | Security review command, and security checks in adopt, new and submit |
| [S#132](https://github.com/wpgenius/wp-repo-standard/issues/132) | 29 Dec 2026 | Makarand | Requirements and agent files in every repo; commands usable from other coding agents |
| [S#135](https://github.com/wpgenius/wp-repo-standard/issues/135) | 29 Dec 2026 | Makarand, Lokesh | HISTORY.md: close Lokesh's pull request and add the missed credit |
| [S#140](https://github.com/wpgenius/wp-repo-standard/issues/140) | 30 Dec 2026 | Makarand | HISTORY.md: add the linked-issue check fix, and update the file with every merge |
| [S#142](https://github.com/wpgenius/wp-repo-standard/issues/142) | 30 Dec 2026 | Makarand | Offer the linked-issue check as a shared GitHub Action |
| [S#145](https://github.com/wpgenius/wp-repo-standard/issues/145) | 30 Dec 2026 | Makarand | Update notices and badge for repos on the standard; fix the plugin directory refusal |
| [S#147](https://github.com/wpgenius/wp-repo-standard/issues/147) | 30 Dec 2026 | Makarand | Small fixes for adopt, new and submit, and better support for block themes |
| [S#150](https://github.com/wpgenius/wp-repo-standard/issues/150) | 30 Dec 2026 | Makarand | Ask before the first WordPress.org deploy, and block credits to AI tools |
| [S#152](https://github.com/wpgenius/wp-repo-standard/issues/152) | 30 Dec 2026 | Makarand | List everyone to credit on each pull request with Props Bot |
| [S#156](https://github.com/wpgenius/wp-repo-standard/issues/156) | 30 Dec 2026 | Makarand | Every repo gets the link to WP Repo Standard, the badge and the plugin |
| [S#160](https://github.com/wpgenius/wp-repo-standard/issues/160) | 30 Dec 2026 | Makarand | Offer Props Bot to public repos, and say why to use WP Repo Standard |
| [S#163](https://github.com/wpgenius/wp-repo-standard/issues/163) | 30 Dec 2026 | Makarand | Admin screen guide, and a choice between PHP and React in new |
| [S#165](https://github.com/wpgenius/wp-repo-standard/issues/165) | 30 Dec 2026 | Makarand | Releases don't run in forks |
