# Changelog

Written by the release workflow: one entry per release, one line per issue it closed.

## 1.7.1 (2026-12-30)

* Releases also run in forks (#164)

## 1.7.0 (2026-12-30)

* new: an admin screen guide, and a choice between a PHP and a React screen (#161)
* new: small gaps for plugins (#162)

## 1.6.0 (2026-12-30)

* new and adopt: offer Props Bot for public repos (#155)
* READMEs: say at the top why to use WP Repo Standard (#158)
* adopt: small gaps on update runs (#159)

## 1.5.0 (2026-12-30)

* new and adopt: always link the repo to WP Repo Standard, without asking (#153)
* Repos on the standard should bring the plugin along to a new machine (#154)
* Props Bot doesn't start: GitHub blocks pull_request_target on public repos (#157)

## 1.4.3 (2026-12-29)

* adopt: ask again, naming the version, before the first WordPress.org deploy (#148)
* CI: fail pull requests that credit an AI tool (#149)

## 1.4.2 (2026-12-29)

* Deploy to WordPress.org only when the developer explicitly asks (#98)

## 1.4.1 (2026-12-29)

* Small fixes for adopt and new found while testing v1.4.0 (#146)

## 1.4.0 (2026-12-29)

* Offer the linked-issue check as a shared GitHub Action (#141)
* New and adopt can add a dependency on this repo, so repos hear about updates to the standard (#137)
* New and adopt can add a "Built with WP Repo Standard" README badge (#138)
* Plugin directory: move the agent instructions out of AGENTS.md, which it doesn't normally accept (#143)
* New and adopt copy a linked-issue check that accepts issues that don't exist (#144)

## 1.3.0 (2026-12-29)

* Every repo gets REQUIREMENTS.md, AGENTS.md and CLAUDE.md, drafted from its code or your answers (#43)
* Make the commands usable from other coding agents, not only Claude Code (#96)
* Adopt keeps a plugin's blocks in the zip, and new passes the plugin URI and clears leftovers of the removed examples (#133)

## 1.2.0 (2026-12-29)

* Security checks while a plugin or theme is being developed, in CI and in adopt, new and submit (#42)
* New /wp-repo-standard:security command reviews a plugin or theme for security holes (#45)

## 1.1.35 (2026-12-28)

* README: say that protecting main on a private repo needs a paid GitHub plan (#126)
* Pin the classic theme starter to v1.1.1 (#127)

## 1.1.34 (2026-12-26)

* Restore the plugin icon after organisation verification (#59)
* adopt: old WordPress.org sync workflow and header "Tested up to" not handled (#75)
* new: rename.sh leaves the old package name in package-lock.json (#86)
* new: --minimal with an underscore prefix leaves JS lint errors (#87)
* Docs and PR template still describe the plugin before the subfolder move and the submit/assets commands (#94)
* Support classic and block themes in new, adopt, submit and assets (#102)
* README: install from the Claude plugin directory (#120)
* new: ask plugin, classic theme or block theme, and start from the matching starter (#122)
* Docs: say the plugin supports classic and block themes everywhere (#123)
* WordPress.org deploys: WPORG_AUTO_DEPLOY opt-in and guideline 14 (boilerplate #137, #139) (#124)
* Name check: an invented leading word hides descriptive matches (#125)

## 1.1.33 (2026-12-26)

* submit: check that the readme's claims agree with each other and with the code (#117)
* submit: catch unneeded core file includes (wp-admin/includes/*) (#118)

## 1.1.32 (2026-12-17)

* assets/submit: directory images merged after a release never reach WordPress.org (#115)

## 1.1.31 (2026-12-17)

* Themes: fit the classic theme starter's own checks and class structure into submit, adopt and new (#113)

## 1.1.30 (2026-12-15)

* submit: add what a real block theme review audit found to the theme path (#111)

## 1.1.29 (2026-12-15)

* submit: prepare and see through a WordPress.org theme submission (#109)

## 1.1.28 (2026-12-15)

* Pin the standard to boilerplate main after PR #149 (#107)

## 1.1.27 (2026-12-15)

* Check the plugin name against WordPress.org naming rules before submission (#100)
* Use the boilerplate that ships readable block sources (#106)

## 1.1.26 (2026-12-15)

* submit: standard .distignore drops block sources; WordPress.org rejects minified block build (guideline 4) (#103)

## 1.1.25 (2026-12-06)

* submit: strict pre-submission checks can't accept a known Plugin Check warning; no rename-before-approval steps (#90)

## 1.1.24 (2026-12-06)

* submit: steps for renaming a plugin before approval (#91)

## 1.1.23 (2026-11-29)

* Use the boilerplate's release:skip fix for .distignore-only commits (#88)

## 1.1.22 (2026-11-29)

* release: changelog:skip still ships a version, and issue numbers can't be left out (#82)

## 1.1.21 (2026-11-28)

* README badges after adopt and new (#84)

## 1.1.20 (2026-11-28)

* Pin the standard to boilerplate main after #121 and #123 (#80)

## 1.1.19 (2026-11-28)

* submit: go-live steps after WordPress.org approval (#76)
* adopt: Playground blueprint with Elementor (#77)
* Add /wp-repo-standard:assets for directory images and screenshots (#78)

## 1.1.18 (2026-11-27)

* Pin the standard to boilerplate main after #116 (#73)

## 1.1.17 (2026-11-27)

* adopt: re-run can't tell fitted tooling files from upstream changes; presubmit plugin.php gaps (#70)
* adopt: keep repo-specific Dependabot groups (#71)

## 1.1.16 (2026-11-26)

* Pin the standard to boilerplate main after #114 (#68)

## 1.1.15 (2026-11-26)

* Check that PHPCS scanned files (#66)

## 1.1.14 (2026-11-26)

* Report adopt/new problems back to wp-repo-standard (#44)

## 1.1.13 (2026-11-26)

* Pin the standard to boilerplate main after v2.0.10 (#63)

## 1.1.12 (2026-11-26)

* Adapt the pre-submission scripts and check unguarded asset files (#61)

## 1.1.11 (2026-11-26)

* Remove the icon from the plugin folder until the organisation is verified (#58)

## 1.1.10 (2026-11-26)

* Pin the downloaded standard to a checked commit (#55)
* Reword the remaining download-and-run lines in adopt (#56)

## 1.1.9 (2026-11-26)

* Use the boilerplate's pre-submission scripts and asset guard (#53)

## 1.1.8 (2026-11-26)

* Adopt and new add the WordPress agent skills (#50)
* Add /wp-repo-standard:submit for WordPress.org submissions (#51)

## 1.1.7 (2026-11-26)

* Remove the download-and-run Node command from adopt (#48)

## 1.1.6 (2026-11-15)

* Playground blueprint: no core-file sample content, run it once before the PR (#39)
* Check that Plugin URI differs from Author URI (#40)

## 1.1.5 (2026-11-15)

* Replace the plugin icon with the stacked-layers design (#37)

## 1.1.4 (2026-11-15)

* adopt: fit the tooling to plugins without unit tests (#31)
* adopt: spell out how to fit phpcs.xml.dist (#32)
* adopt: exact command to run npm under a newer Node (#33)
* adopt: Playground blueprint content is boilerplate-specific (#34)
* adopt: say how the first release treats an existing changelog entry (#35)

## 1.1.3 (2026-11-15)

* adopt: fit the tooling ci.yml and package.json to the plugin (#23)
* adopt: plain-JS blocks are excluded by the standard .distignore (#24)
* audit: catch ignored files the plugin needs at runtime (#25)
* Check gh scopes and HTTPS push credentials before any work (#26)
* adopt: check the Node version before npm lint (#27)
* adopt: PHPStan stubs for plugins that extend other plugins (#28)
* adopt: question round doesn't fit a 4-question tool (#29)

## 1.1.2 (2026-11-14)

* Ignore-file merge leaves no .distignore when the repo has none (#19)
* Audit: branch protection check prints a GitHub error (#20)
* adopt: ask for readme.txt details when creating one (#21)

## 1.1.1 (2026-11-14)

* Support the boilerplate's linked-issue on/off switch (#16)
* new: ask for Contributors and minimal or full examples (#17)

## 1.1.0 (2026-11-14)

* Directory refused v1.0.2: the plugin ships script files (#13)
* Put the plugin in its own subfolder (#14)

## 1.0.2 (2026-11-14)

* Directory review: scripts run code from the downloaded standard (#8)
* Directory review: scripts use the user's GitHub login (#9)

## 1.0.1 (2026-11-14)

* Require CI to pass before a PR can merge (#3)
* Fail the release when GitHub lookups fail (#4)
* Release guard skips any commit titled "Release v…" (#5)
* Skills: warn that private repos need a paid plan for rulesets (#6)

## 1.0.0 (2026-11-14)

* Initial release.
