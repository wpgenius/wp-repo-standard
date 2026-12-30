# Admin screens

How to build a plugin's admin screens. Used by `new` (the choice), `adopt` (suggestions only) and whenever a user of this plugin asks for a settings screen. For the security basics, follow the `wp-plugin-development` skill in the repo.

## PHP or React
**Regular admin page (PHP, Settings API): the default.** It has no build step and looks the same on every WordPress version. Right for a plain form, even a long one.

**React, with WordPress's own components,** when the screen has:
- a live preview,
- options that depend on each other, or
- lists to edit and reorder, or a setup wizard.

React doesn't make a screen load faster. On current WordPress it costs nothing extra, because the admin loads React anyway; on old versions it adds a few hundred KB. A PHP screen that already does this well, for example with a working live preview, isn't worth rewriting. What users notice is no reload on save. A better layout helps more than either choice.

## Layout, for both
- **Few tabs**, grouped by what people are doing, not by how the code is organised. Three is better than five.
- **Save always in view**, in one place, with a clear state: unsaved, saving, saved, failed. It must not cover the settings.
- **Hide options that don't apply** (no border width without a border).
- **Settings beside the preview**, stacked on narrow screens. Check at 390 px wide.
- **Rare actions** (clear cache, run setup again) go in an Advanced tab, not next to Save.
- **WordPress's own look:** its colours, spacing and controls, so the screen fits the admin.
- Every control has a visible label, and everything works by keyboard.

## Saving, for both
- Check `manage_options` (or the plugin's own capability), sanitize every value, and keep one sanitizing function for every way in.
- **On an error, save nothing.** Tell the user, keep what they typed, and never replace a saved value with an empty one.
- Keep keys in the saved option that this screen doesn't know.

## PHP
In a plugin made from the boilerplate, add the option to `fields()` in `src/Admin/Settings.php`: it is then registered, sanitized and shown. Load the screen's CSS and JS only on that screen.

## React
**Setup**
- Build with `@wordpress/scripts`. It leaves out the packages WordPress ships (`wp-element`, `wp-components`, `wp-api-fetch`, `wp-i18n`) and lists them in `index.asset.php`; enqueue the script with those dependencies, and its CSS with `wp-components`, only on that screen.
- Keep the sources in their own folder (for example `admin-app/`), leave it out of the zip in `.distignore`, and commit the built files: the release workflow doesn't build. In the boilerplate, `build/` belongs to the blocks: build into `build/admin/` after the blocks, in the same `build` script, then check that both are there.
- Use stable components. Avoid `__experimental` ones, which change without notice.

**Saving and loading**
- One REST route for saving, with the capability check in `permission_callback` and the same sanitizing function as before. `wp.apiFetch` sends the nonce.
- Print the saved settings in the page with `wp_add_inline_script()` and `wp_json_encode()`, so the form needs no loading state. Never print secrets such as API keys. Fetch slow things (a remote profile, a preview) afterwards.
- In `<noscript>`, say that the screen needs JavaScript.

**Pitfalls**
- **JSX:** the default build needs `react-jsx-runtime`, which WordPress ships since 6.6. For older versions, compile JSX to `wp.element.createElement` in `babel.config.js`, or raise the minimum version.
- **`createRoot`** exists since WordPress 6.2. Fall back to `render` below that.
- **Look and markup differ per version.** Test the lowest supported WordPress and the latest.
- **CSS:** never style core classes such as `.components-base-control` broadly: controls nest, and a rule can break one version only.
- **Focus:** don't disable Save after saving, or keyboard users lose their place.
- **Choices in a row:** there is no stable segmented control. Use native radio buttons with CSS.

**Lists**
- Short lists: the basic components are enough.
- Long lists with search, filters and bulk actions: `@wordpress/dataviews` (import from `@wordpress/dataviews/wp`). It is bundled into the plugin, so measure what it adds to the zip first.

**Layout ideas:** [WPUI](https://github.com/lubusIN/wpui) by LUBUS (MIT) shows settings pages, sidebars, stats and empty states made from these components. Use it for ideas, not as a dependency: it was written for an older version, uses experimental components nearly everywhere, and its texts and buttons are demos. If code is copied, keep the MIT notice and credit LUBUS in `readme.txt`.
