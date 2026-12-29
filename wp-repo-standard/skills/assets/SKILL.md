---
name: assets
description: Make or refresh a WordPress plugin's directory images in .wordpress-org/ - the icon, the banner and the screenshots that match readme.txt's captions - from a local site and headless Chrome, then ship them through an issue and PR. For a theme, makes its one directory image, screenshot.png (1200 × 900). Use when the user runs /wp-repo-standard:assets, or asks for WordPress.org icons, banners, screenshots or a theme screenshot, at launch or after a UI change.
argument-hint: "[icon | banner | screenshots, default: all; path to repo]"
---

# /wp-repo-standard:assets

First read `rules.md` in this plugin's folder, and follow it throughout. The plugin folder is `${CLAUDE_PLUGIN_ROOT}` in Claude Code; in another coding agent it's the folder that holds `rules.md` and `other-agents.md`, two levels above this file.

Work in the repo given as `$ARGUMENTS`, or in the current folder. Make what the arguments name (`icon`, `banner`, `screenshots`), or all three. Everything you draw is a **draft**: show it to the user and change it until they approve; never ship images they haven't seen.

## 1. What's needed
Files in `.wordpress-org/` (the repo's deploy uploads them to the WordPress.org SVN `assets/` folder; `.distignore` keeps them out of the zip):

| File | Size | Notes |
|---|---|---|
| `icon-128x128.png`, `icon-256x256.png` | square | The same design at both sizes; readable at 32px. |
| `banner-772x250.png`, `banner-1544x500.png` | 772×250 and 1544×500 | Text and key art away from the bottom-left corner, where the directory overlays the plugin name. |
| `screenshot-1.png`, `screenshot-2.png`, … | any size, same width throughout | One per caption under `== Screenshots ==` in `readme.txt`, in the same order. |

List what exists, what's missing, and which screenshots no longer match the plugin (after a UI change). Original artwork only: never another product's logo, the WordPress logo or a trademark.

## 2. Icon and banner
Draw them as SVG, simple and flat, in the plugin's colours if it has them. Render each to the exact PNG size with the installed Chrome in headless mode (no browser download): put the SVG in an HTML page sized to the image, then screenshot it at that window size, for example on macOS:
```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --hide-scrollbars \
  --default-background-color=00000000 --window-size=256,256 --screenshot="$OUT/icon-256x256.png" "file://$PAGE"
```
(`google-chrome` or `chromium` on Linux.) Write the pages and drafts to the scratchpad, not the repo, until approved. Check each PNG's size with `sips -g pixelWidth -g pixelHeight` (macOS) or `file`.

## 3. Screenshots
1. **A site that shows the plugin:** start the repo's local environment the way its README says (its Docker setup, or WordPress Playground with the demo blueprint, following Playground's own documentation). The current Playground CLI needs Node 24.18 or later; on an older Node run it as `npx -y -p node@24 -p @wp-playground/cli@latest -c "wp-playground-cli server --port=9400 --blueprint=<file> --login"`. Mount a mu-plugin as a single file (`--mount=<file>.php:/wordpress/wp-content/mu-plugins/<file>.php`): a mounted folder under `mu-plugins/` isn't loaded. The blueprint's sample content makes the shots realistic; use placeholder names, never client data.
2. **Clean up the page before each shot**, with a small local-only mu-plugin in that site (never in the repo):
   - **Admin bar:** Playground's `login: true` logs in every visitor, so front-end shots show the admin bar: `add_filter( 'show_admin_bar', '__return_false' );`. A lightbox or full-screen view can still leave a 32px strip from the `admin-bar` body class; remove it there too.
   - **Block editor welcome guide:** dismiss it with `wp.data.dispatch( 'core/preferences' ).set( 'core/edit-post', 'welcomeGuide', false )`, added to the block editor with `wp_add_inline_script()`. To show a block's settings, select it the same way: `wp.data.dispatch( 'core/block-editor' ).selectBlock( clientId )`.
   - **Elementor:** close its promo dialogs and the Structure panel before an editor shot.
3. **Take each shot** with headless Chrome, as for the icon (`--window-size=1400,1100 --virtual-time-budget=9000` lets scripts and animations settle), one per caption, in caption order. Crop with `sips --cropToHeightWidth` if needed. Headless Chrome won't go narrower than about 500px, so check mobile views in a real browser instead.
4. **Check them against the captions:** each shows what its caption says, with no debug output, notices or personal data, and readable text.

## 4. Ship them
With the user's yes:
1. One issue, created with `--label maintenance --label changelog:skip` (images aren't a user-facing change), titled for example "Update the WordPress.org directory images".
2. A branch and PR with the files in `.wordpress-org/`, closing it. Merge only when the user asks.
3. **After the merge:** `.wordpress-org/` isn't in the zip, so the merge makes no release and no deploy. If WordPress.org deploys are on (`DEPLOY_ENABLED=true`, `DEPLOY_METHOD=wporg`), offer to run the Deploy workflow by hand with "assets_only" and "deploy" ticked, to upload them now, and run it only on the user's clear yes ("Deploys only on request" in the rules): it commits only SVN `assets/`, taken from the default branch, so it works after that version was already deployed. Deploys take `.wordpress-org/` from the default branch, so without that run the images go out with the next release's deploy; tell the user so. If it runs, check it once and report it. A repo whose `deploy.yml` has no `assets_only` input (an older standard) uploads images from the release tag and can't redeploy a version: update its workflow from the standard first, through its own issue.

## Themes
A theme (`style.css` has `Theme Name:`) has no icon, banner or screenshot set: the directory shows only `screenshot.png` from the theme's zip. So:
- **Make `screenshot.png`:** 1200 × 900 (4:3), in the theme root. Either render the theme's own artwork with the starter's `bin/screenshot.sh` (from `.wordpress-org/screenshot.svg`, or `bin/screenshot.sh path/to/artwork.svg`), or capture the theme's front page on a local site with headless Chrome (`--window-size=1200,900`) after activation, with ordinary content. It shows the theme, not an advert: no sales text, no logos you don't own, no customised header art. Every image in it is the theme's own work or GPL-compatible, and is listed under `== Resources ==` in `readme.txt`.
- **Ship it:** one issue (`--label maintenance`), a branch and PR. `screenshot.png` is in the zip, so the merge makes a release: the new screenshot reaches WordPress.org when the user uploads that release's zip (`/wp-repo-standard:submit`, "After approval" in its theme guide).

## Last: report problems with this plugin
If this run hit problems in the plugin or the standard (not in the repo), follow "Report problems with this plugin" in the rules.
