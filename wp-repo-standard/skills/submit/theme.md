# Submitting a theme to WordPress.org

SKILL.md sends you here when the repo is a theme (`style.css` has `Theme Name:`). Its intro, step 1 (stages) and step 4 (fix through issues and one PR) still apply. This file replaces steps 2, 3, 5 and 6. The sources, read December 2026:
- Review process: https://make.wordpress.org/themes/handbook/review/
- Required items: https://make.wordpress.org/themes/handbook/review/required/ (and its theme-tags subpage)
- Accessibility-ready: https://make.wordpress.org/themes/handbook/review/accessibility/ and `.../accessibility/required/`
- Theme unit test: https://make.wordpress.org/themes/handbook/review/theme-unit-test/ (the old codex page now points here)
- Theme Handbook: https://developer.wordpress.org/themes/ ("Releasing your theme", the `style.css` header, testing)

When a point here may be out of date, read that source again rather than guessing; the required-items page is the one reviewers use.

## How the theme review works
Tell the user this before the first upload, because it differs from plugins:
- The upload makes a **Trac ticket** in the new-theme queue (https://themes.trac.wordpress.org/report/2). A reviewer takes it, posts the review on the ticket, and the author answers there, not by email. When every required item passes, it moves to a final review, then goes live.
- **One theme in the queue at a time** per person, across all their accounts. A second ticket closes all of them and can bring an upload ban.
- **Three or more distinct issues** can close the ticket as not-approved. The theme can be resubmitted, but goes to the back of the queue. So the audit below has to be complete before the first upload.
- **7 days** without a reply from the author can close the ticket. If no reviewer has written within 48 hours of taking it, the author may ask for it to go back to the queue.
- There's no set waiting time.

## Name and slug
Theme names follow their own rules, and the plugin name script (`name-check.sh`) doesn't cover them. Check by hand:
- The name doesn't contain "WordPress", "Theme" or "Twenty", and isn't a trademark or close to an existing theme's name. The starters' own names ("WordPress Block Theme Boilerplate") fail this, so a theme made from one must have been renamed.
- The slug is free: `https://wordpress.org/themes/<slug>/` is a 404, and `curl -s "https://api.wordpress.org/themes/info/1.2/?action=theme_information&request%5Bslug%5D=<slug>"` returns `{"error":"Theme not found"}`. For similar names, `?action=query_themes&request%5Bsearch%5D=<name>` lists matching themes (read `info.results` and the slugs).
- The slug, the theme's folder in the zip, and `Text Domain:` are the same.
Then use the judgment, verdict and alternatives steps of "Name check" in the rules. Say plainly that a free slug can still be taken before approval and that reviewers can still object on trademark grounds, so submit soon after choosing. Settle the name before the audit.

## Audit
Read every file that ships the way a reviewer would: `style.css`, `readme.txt`, `theme.json`, `functions.php` and every PHP file, every template, part and pattern, `styles/*.json`, and the JS and CSS. Report each finding with file and line. Theme Check passing doesn't mean the theme is ready: every item under "What Theme Check misses" below passed it on a real theme and still needed fixing.

**Required files**
- Block theme: `style.css`, `readme.txt`, `theme.json`, `templates/index.html`, `screenshot.png`. Classic theme: `style.css`, `readme.txt`, `index.php`, `comments.php`, `screenshot.png`.
- Every block template, part and pattern is complete: no missing or wrong closing block comments.
- No empty folder ships (for example `styles/` when its only file is a README that `.distignore` drops): remove it or put something in it.

**`style.css` header**
- Required: `Theme Name`, `Author` (ideally the WordPress.org username), `Description`, `Version` (X.X or X.X.X), `Requires at least` (X.X), `Tested up to` (number only, the current WordPress version: check https://api.wordpress.org/core/version-check/1.7/), `Requires PHP` (X.X), `License`, `License URI`, `Text Domain` (= the slug).
- Optional: `Theme URI` (about this theme only; a wordpress.org Theme URI is reserved for the Twenty themes), `Author URI`, `Tags`, `Domain Path`.
- The theme's copyright line is in the header comment.
- `style.css` may hold only the header, with the CSS in another file that the theme enqueues (the classic starter uses `assets/css/style.css`). Check the stylesheet the theme enqueues, not CSS in the root `style.css`.

**`readme.txt`**
- The plugin-readme format: `=== Name ===`, then `Contributors` (a real WordPress.org username), `Requires at least`, `Tested up to`, `Requires PHP`, `License`, `License URI`, a short description of 150 characters at most, `== Description ==`, `== Frequently Asked Questions ==`, `== Changelog ==`, then `== Copyright ==` and `== Resources ==`. `Requires at least` and `Requires PHP` are read from `style.css`, so the two must agree.
- **Resources** lists every bundled image, font, icon and library: its name, copyright holder, licence with its URL, and source URL. The screenshot and any images in patterns count, and so do SVG icons: icons copied from core (for example from the Social Icons block) are listed with their source URL, "(C) WordPress contributors", GPLv2 or later and a note that the logos are their owners' trademarks; the theme's own icons are listed as its own work. Everything must be GPL-compatible (CC0 and the SIL Open Font License are). Stock photos need a licence that allows redistribution.
- Documentation for anything a user wouldn't find alone: setup steps, design limits. A FAQ is the place: how menus fall back, which links get icons automatically, which placeholder links and addresses the patterns use and how to change them.
- **Claims agree:** the `style.css` `Description`, the readme's short and long descriptions and every FAQ answer say the same thing, and the theme does what they say. List each factual claim with the file or line behind it and reword any that's stronger than the theme or contradicts another part (as in SKILL.md step 2).
- Any data collection is described, and is opt-in. Say what is stored in the browser too (for example "the colour choice is kept in localStorage and never sent to the server").

**Screenshot**
- `screenshot.png` (or `.jpg`) in the theme root, 1200 × 900 (4:3). It shows the theme as it looks after activation with ordinary content, not an advert: no sales text, no logos you don't own, no customised header art or colours.

**Tags**
- Only tags from the official list (https://api.wordpress.org/themes/info/1.1/?action=feature_list), and only for what the theme really does. At most three subject tags (blog, e-commerce, education, entertainment, food-and-drink, holiday, news, photography, portfolio).
- `translation-ready` needs every string translatable. `wide-blocks` needs `.alignwide`/`.alignfull` support. `style-variations` needs `styles/*.json`. `block-patterns` needs patterns. `template-editing` and `full-site-editing` suit block themes.
- `accessibility-ready` brings a manual accessibility audit (below). Add it only if the theme meets all of it; a theme that fails can't go live until the tag is removed.

**Code**
- No PHP or JS errors, warnings, notices, or deprecated functions.
- Input sanitized and validated, output escaped. Do the full review in `/wp-repo-standard:security`, steps 1–3, and handle its findings as its step 4 says.
- Everything in the public namespace is prefixed with the theme's slug or a unique prefix of at least four letters: functions, classes, constants, globals, options, post meta, script and style handles, image sizes, block style names, pattern category slugs. Third-party handles, menu locations and sidebar IDs are exempt.
- In a block theme, strings in PHP and in `patterns/*.php` use the theme's text domain. Text in `templates/*.html` and `parts/*.html` can't be translated, so put translatable text in patterns and reference them from templates.
- At most two text domains (the theme's and one framework's).

**What a theme may not do**
- No plugin territory: custom post types, taxonomies, custom blocks, shortcodes, custom roles, custom user contact methods, mime types, analytics or tracking, SEO, contact forms, social share or follow buttons, caching, non-design meta boxes. Anything that would vanish on a theme switch belongs in a plugin.
- No bundled plugins or plugin zips, and no automatic plugin installs. Recommend only plugins hosted on WordPress.org, installed by the user.
- No remote resources: fonts, scripts, images and CSS ship in the theme (Google Fonts is the one exception allowed, but bundling them in `assets/fonts/` with `theme.json` `fontFace` is safer for privacy). No external calls, demo importers, or tracking or affiliate links in admin or onboarding.
- Don't bundle what WordPress already ships (jQuery and others). Every minified file has its readable source in the zip.
- No activation redirect, no popups. Admin notices use `admin_notices`, follow core's look and can be dismissed for good.
- Don't remove core's non-presentational hooks (`wp_generator`, `feed_links`, `rel_canonical` and so on), hide the admin bar, or paywall a WordPress feature.
- Settings: one option, prefixed with the slug, through the Settings API, with sanitization. An admin page goes under Appearance, uses core UI, and loads its assets only on its own screen.
- Credits: at most one front-end credit link (to the Theme URI or Author URI), plus one to WordPress.org. The front-end copyright line belongs to the site owner, not the theme author. No upsells on the front end, and none that get in the way in admin. Affiliates are disclosed. No keyword stuffing in the description, tags, readme, starter content or translations.
- Images: no hate or violence, no recognisable children.

**What Theme Check misses**
- **Comments on pages:** every single and page template (`page.html`, wide and custom page templates) includes the comments block or pattern, or the unit test's "Page with comments" shows nothing. With comments closed and none left it prints nothing, so it's safe everywhere.
- **Heading order:** one `h1` per page and no skipped levels. Lists of post titles in sidebars and footers (a query loop) use post title `"level":0` (a `<p>`) so they don't put dozens of headings before the `h1`.
- **Contrast:** work out the ratio for every text colour against every background it can sit on (base, sidebar, accent, dark variation), not only the base: 4.5:1 for text, 3:1 for large text and controls. A muted grey that passes on white often fails on a tinted panel; a tiny darkening fixes it.
- **RTL:** if the theme claims `rtl-language-support`, grep `theme.json`, the CSS and the pattern markup for `left`/`right` (`border.left`, `padding.left`, inline `padding-left`, `box-shadow: inset 2px 0 …`, `padding: 0 0 0 x`). These stay physical in RTL: use logical properties (`padding-inline-start`, `border-inline-start`) or an `.rtl` override. Test on a Hebrew (`he_IL`) site.
- **Navigation landmark:** each Navigation block has an `ariaLabel` (WordPress 6.5+; it becomes the `<nav>` label), translatable with `esc_attr_x()` in a pattern. Run `composer make-pot` again after adding strings.
- **Toggle buttons:** a toggle has one constant accessible name and `aria-pressed` for its state; a name that flips with the state ("Switch to light mode", pressed) contradicts itself. When a dark mode follows the system until the visitor chooses, the toggle's icon follows the system too (`:root:not([data-theme])` inside the `prefers-color-scheme` query).
- **Placeholder links:** no `href="#"` in patterns (Theme Check only reports it as INFO), and no `"url":"#"` in block attributes, which is the only place `wp:social-link` keeps its link: `grep -rnE 'href="#"|"url":"#"' patterns parts templates`. Use a `mailto:` with the theme's placeholder address, `home_url( '/…/' )` for a page a bundled pattern creates, the posts page (`get_option( 'page_for_posts' )` then `get_permalink()`, else `home_url( '/' )`), or plain text for demo items, and list the placeholders in the readme FAQ.

**Accessibility (every theme)**
- A skip link to the main content where there's something to skip (block themes get it for `<main>` from core, so the main content must be a `main` group).
- A visible keyboard focus on links, menus, form fields and buttons.
- Every control reachable by keyboard, mobile menus too.
- With `accessibility-ready`, also the full list at https://wpaccessibility.org/docs/topics/theme-guidelines/: landmarks, labelled forms, heading structure, underlined links in text, no ambiguous link text, colour contrast, alt text, reflow and text spacing, no unexpected context changes, no unwarned new windows, an accessibility statement, and screen-reader text.

**Package**
Run "Preview the package" from the rules on the latest release's contents. Then check:
- The zip's top folder is the slug.
- These are in the zip: `style.css`, `readme.txt`, `theme.json`, `templates/`, `parts/`, `patterns/`, `styles/`, `assets/`, `functions.php`, `screenshot.png` and `languages/`, each where the theme has it, and `LICENSE` if the repo has one (not required: the licence in `style.css` and `readme.txt` is enough).
- None of these are in it: `.git` or other VCS folders, hidden files, zips, `.sh`, `.sql`, `.xml` (except `wpml-config.xml`, `loco.xml` and `phpcs.xml`), `thumbs.db`, `desktop.ini`, `__MACOSX`, `php.ini`, `error_log`, `favicon.ico`, or anything else dev-only.
- Each file uses one kind of line ending.

## Checks
- **Theme Check and runtime:** `bin/presubmit/run.sh` finds `Theme Name:` and runs the theme checks on the packaged zip (built with `.distignore`), never on the working tree:
  - Theme Check, the same plugin the review uses, on the packaged files. Its REQUIRED results fail `--strict`. WARNING and RECOMMENDED results fail too unless `bin/presubmit/accepted-warnings.txt` matches them.
  - A `WP_DEBUG` run on the lowest and newest PHP. It activates the theme, checks every block and pattern it uses exists, and renders home, single, page, archive, search and 404.
  - A classic theme made from the classic theme starter (https://github.com/wpgenius/wordpress-classic-theme-boilerplate) has that starter's own `run.sh`, not the standard's. `run.sh themecheck` runs Theme Check alone and `run.sh runtime` the `WP_DEBUG` runs. Its runtime opens the home page, a single post and its second page, a page, a category, a tag, an author archive, search results with and without matches, a 404 and the feed over HTTP. Each must answer with the right status, load the theme's stylesheet, the skip link and `<main id="primary">` (not the feed), and show no PHP error. Its PHP files are `theme-check.php`, `activate.php` and `content.php` (the content it opens, per theme).

  Read its header comment, say what it needs (Node and a network connection), then read the result files in `release/presubmit/`. Report the numbers (tests run, REQUIRED, WARNING, RECOMMENDED, INFO). Call INFO results INFO, not warnings; the usual ones (an example.com link, one text domain) don't block. Whether this applies: the repo has `bin/presubmit/run.sh`, and its header either mentions themes ("A theme (style.css with \"Theme Name:\") gets the theme checks") or lists a `themecheck` argument (the classic starter's script). A repo without it gets the scripts from the theme starter through its own issue; until then, run Theme Check yourself in Playground (below) and say so in the report.
- **PHPCS:** as in SKILL.md step 3. It must have scanned the theme's PHP files.
- **Theme Unit Test:** this content test is what reviewers use. Run it on the packaged zip, on a local site (the repo's Docker setup, `wp-env`) or in WordPress Playground, with `WP_DEBUG` on.
  1. Import https://raw.githubusercontent.com/WordPress/theme-test-data/master/themeunittestdata.wordpress.xml (the old WPTT address redirects there): with Tools > Import > WordPress, ticking "Download and import file attachments", running it again until it says "All done"; or in Playground with a blueprint (below).
  2. Settings: a long site title and a longer tagline; 5 posts per page; threaded comments 3 levels deep; comments in pages of 5; a permalink structure other than plain. Create a "Long Menu" with every page and a "Short Menu" with 2–3 pages.
  3. Check:
     - **Blog and archives:** the sticky post shows as sticky; pagination works; the more tag works; drafts and scheduled posts don't show.
     - **Awkward posts:** a post with no title still links to itself, a post with no body doesn't break the layout, and very long titles and unbroken words don't overflow. Many categories and tags don't break the layout. Password-protected posts hide their content and comments until unlocked.
     - **Markup and media:** the HTML elements test is styled (headings, lists, tables, blockquote, code and pre, inline elements). Image alignments and captions work, wide images don't overflow, floats clear, and galleries and video embeds work. Aligned wide and full blocks work.
     - **Comments:** threaded and paged comments, the post author's comments styled, the form works for logged-in and logged-out users, and pages with comments off show no form.
     - **Templates:** single and page templates, search results showing the query, and a 404 with something useful (a search form, recent posts). Long and nested menus work, including the mobile menu.
     - **Editor and browsers:** the Site Editor and post editor match the front end. Mobile and desktop widths look right in current browsers, the browser console is clean, and the debug log stays empty.

     - **Pages worth opening one by one:** "Page with comments", "Template: Comments" (threading and paging), the password-protected post (a labelled form, no comments leaking), the sticky post, "Block: Quote" (which side the bar is on in RTL), the Level 1/2/3 pages (submenu indents), the long-title and long-word posts, and the classic-content posts.
     - **Also:** a static front page with a separate posts page, and a `he_IL` site for RTL.

     Take screenshots of anything wrong and make each one an issue.

  Never import the test data into a live site.
- **Test every URL, not a sample:**
  - **PHP notices:** take every post, page, category and tag URL from the REST API, plus home, a search, an empty search, an author, a date archive and a 404. Fetch each and grep the response for `<b>(Fatal error|Warning|Notice|Deprecated)</b>`.
  - **Overflow:** render each URL at 375, 768 and 1280 px wide and flag any where `document.documentElement.scrollWidth > clientWidth`. The `postMessage` mu-plugin (below) makes hundreds of renders practical.
  - **Accessibility scan, per page type:** one `h1` and no skipped heading levels; one `main`, `header` and `footer`; the skip link first in tab order; no `img` without `alt`; no link, button or field without a name; no duplicate IDs; a `:focus-visible` outline on everything focusable.
- **Playground:** a blueprint with `login`; `defineWpConfigConsts` for `WP_DEBUG`, `WP_DEBUG_LOG` and `WP_DEBUG_DISPLAY`; `installTheme`; `importWxr` with the test data URL; `installPlugin` for `theme-check`; `setSiteOptions` (`posts_per_page` 5, `thread_comments` 1, `thread_comments_depth` 5, `page_comments` 1, `comments_per_page` 5); and `setSiteLanguage` for the RTL site. Things that trip it up:
  - The hosted Playground can't download a zip from `http://127.0.0.1`. To test the exact package without pushing it, serve a local page from localhost that imports `https://playground.wordpress.net/client/index.js` and calls `startPlaygroundWeb` with `installTheme` and `themeData: { resource: 'literal', name: '<slug>.zip', contents: <Uint8Array> }` (a `File` object fails validation); then drive it with `client.request()`, `client.writeFile()` and `client.goTo()`.
  - **Theme Check without clicking:** `installPlugin` `theme-check`, then with `client.request()` GET `/wp-admin/themes.php?page=themecheck`, take the form's `_wpnonce`, and POST `themename=<slug>`, `_wpnonce` and `_wp_http_referer` to the same page. Read the counts from the response.
  - **Layout data:** the Playground iframe is cross-origin from the host page, so the host can't read computed styles. A mu-plugin written with `client.writeFile()` sends what's needed (overflow, the heading list, focus outlines) to `window.top` with `postMessage`.
  - A blueprint in the URL hash doesn't reload in an open tab: open a new tab for each site.
  - When the hosted service won't start, render the patterns with PHP CLI and small stand-ins for the WordPress functions they call (`esc_url`, `home_url`, `get_option`, `__`) to check their links, and say in the PR that Playground wasn't available.
- **Don't assume CI covers it:** read `ci.yml` before saying CI lints JS or CSS. `wp-scripts lint-js` needs Node 22.12 or later (`ERR_REQUIRE_ESM` before that).

**The report.** Keep automated results apart from what was inspected by hand, and mark each required item PASS, FAIL, NEEDS MANUAL VERIFICATION or N/A. Until a screen reader, forced colours, 200% zoom and a real phone have been tried, the verdict is "ready after manual verification", not "ready". Never say the theme will be approved.

## Submit or reply
- **Upload:** the `<slug>.zip` from the latest GitHub release, never one built by hand. The user uploads it at https://wordpress.org/themes/upload/ while logged in. Only one new theme may be in the queue: check the user has no open ticket.
- **Review replies:** the review arrives as comments on the Trac ticket, with each required item marked. Make each point an issue (SKILL.md step 4), fix them all in one PR, let the release make the new zip, run the checks again, and the user uploads it on the same upload page. The `Version` must go up: the release workflow does this. Then draft a short ticket comment for the user to post: the version uploaded, each point and what changed, and the checks run. Reply within the 7 days, even if only to say a fix is under way.
- **Renaming before approval:** a requested rename changes the slug and the text domain everywhere. The steps are the same as for plugins (SKILL.md step 5): the `style.css` `Theme Name` and `Text Domain`, the readme title, every translation call and pattern, the `.pot` file, PHPCS's `text_domain` and the `PLUGIN_SLUG` variable. A new name may need a new upload; ask on the ticket.

## After approval
There's no SVN commit access for themes. Every update is a new zip uploaded at https://wordpress.org/themes/upload/ with a higher `Version`. It's checked automatically (Theme Check) and usually goes live without a new manual review; if not, it waits in the update queue on Trac. Updates don't count against the one-theme queue limit.
- The deploy workflow refuses `DEPLOY_METHOD=wporg` for a theme. Leave `DEPLOY_ENABLED` off for WordPress.org, or use `ftps`/`ssh` for the user's own sites.
- After each release, tell the user which zip to upload (the release's `<slug>.zip`), and run the checks on it first.
- Directory images: themes have no icon or banner. The directory shows `screenshot.png` from the zip, so a screenshot change needs a release; `/wp-repo-standard:assets` makes a new one.
- The theme's page is `https://wordpress.org/themes/<slug>/`. Once it's live, add the WordPress.org badges to the README ("README badges" in the rules), through an issue labelled `maintenance` and `changelog:skip`.
- Updates must still meet every required item, and adding `accessibility-ready` to a live theme needs a review request first (https://make.wordpress.org/accessibility/request-an-accessibility-ready-review/), never just the tag.
