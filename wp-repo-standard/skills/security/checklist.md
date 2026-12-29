# Security checklist

Used by `/wp-repo-standard:security`, and by submit and adopt. Coding-standard tools find missing escaping and nonces. They can't tell whether the *right* person is allowed to do something, so read the code; don't rely on a clean PHPCS run.

## 1. List the entry points
Every place where data comes in from a request, a user, a file or another server. Run these from the repo root, leaving out `vendor/`, `node_modules/`, `tests/` and `build/`:
```bash
look() { grep -rnE --include='*.php' --exclude-dir=vendor --exclude-dir=node_modules --exclude-dir=tests --exclude-dir=build --exclude-dir=.git --exclude-dir=.claude --exclude-dir=release "$1" . || echo "(none)"; }
echo "== PHP files"; find . -name '*.php' -not -path './vendor/*' -not -path './node_modules/*' -not -path './tests/*' -not -path './build/*' -not -path './.claude/*' -not -path './release/*' | wc -l
echo "== Request data";    look '\$_(GET|POST|REQUEST|COOKIE|FILES|SERVER)|php://input|filter_input'
echo "== AJAX";            look 'wp_ajax_'
echo "== REST";            look 'register_rest_(route|field)|register_block_type|permission_callback'
echo "== Forms, actions";  look 'admin_post_|load-|admin_init|template_redirect|parse_request|add_rewrite_'
echo "== Shortcodes";      look 'add_shortcode|render_callback'
echo "== Settings, meta";  look 'register_setting|register_(post_|term_)?meta|update_(option|post_meta|user_meta|term_meta|site_option)'
echo "== Database";        look '\$wpdb->|posts_(where|join|orderby|clauses)'
echo "== Files, uploads";  look 'wp_handle_upload|media_handle|move_uploaded_file|file_(get|put)_contents|fopen|unlink|WP_Filesystem|unzip_file|(include|require)(_once)?[ (]+[^;]*\$'
echo "== Other servers";   look 'wp_(safe_)?remote_|curl_|download_url'
echo "== Dangerous";       look '(^|[^a-z_>])(eval|assert|create_function|extract|(maybe_)?unserialize|call_user_func(_array)?|exec|shell_exec|system|passthru|popen|proc_open)[ ]*\('
echo "== Users, access";   look 'current_user_can|wp_verify_nonce|check_(ajax|admin)_referer|wp_set_(auth_cookie|current_user|password)|wp_(insert|update|create)_user|add_(role|cap)'
echo "== Cron, CLI";       look 'wp_schedule_|WP_CLI'
```
A class may register these through a wrapper (`$this->ajax( … )`, an array of hooks): search for the wrapper's name too. Write down the count per kind; the report needs it.

## 2. Follow each one
For every entry point, trace the request to where it's used and stored. Open the file; don't judge from the grep line.

**Is this person allowed?** The most common serious hole, and tools don't see it.
- Every action that changes something, or shows something private, checks `current_user_can()` for the *right* capability. `is_admin()` only means "an admin screen is open", not "an administrator": `admin-ajax.php` and `admin-post.php` make it true for every visitor.
- `wp_ajax_…` runs for every logged-in account, a subscriber too. `wp_ajax_nopriv_…` and `admin_post_nopriv_…` run for anyone.
- `admin_init` also runs on `admin-ajax.php` and `admin-post.php`, so anyone can trigger what is hooked there.
- **A specific item:** with an ID from the request, check that item, `current_user_can( 'edit_post', $id )`, not only `edit_posts`. For orders, bookings, files and messages, check that they belong to this user.
- **REST:** every route has a `permission_callback` that really checks. `__return_true` is right only for data that is already public. A callback that only checks a nonce or `is_user_logged_in()` lets in every subscriber.
- **Private content:** queries and lookups by ID don't return drafts, private, password-protected or trashed posts to people who couldn't open them. This goes for shortcode and block attributes too, which a contributor can write.
- `register_meta()` with `show_in_rest` has an `auth_callback` when the value isn't harmless.

**Did this person mean to do it?**
- Every state change from a form, link or AJAX call checks a nonce, made for that action, and stops when it fails. Look at the result: `wp_verify_nonce()` only returns false, and `check_ajax_referer( …, false )` doesn't stop anything.
- `if ( isset( $_POST['nonce'] ) && ! wp_verify_nonce( … ) )` passes when the nonce is missing. That is a finding.
- A nonce is not a permission check. Both are needed.
- A GET request changes nothing without a nonce.

**What comes in**
- Values are read one key at a time, through `wp_unslash()`, then a sanitiser that fits the type. A choice from a list is compared with that list.
- `register_setting()` has a `sanitize_callback`, for each field of an array too.
- An option name, meta key, class, function, hook or file name never comes from the request unless compared with a fixed list. `update_option( $_POST['key'], … )` gives away the site.
- User creation and updates never take the role or capabilities from the request.

**What goes out**
- Every value is escaped where it's printed, for its place: `esc_html()`, `esc_attr()`, `esc_url()`, `wp_kses_post()`, `wp_json_encode()` for scripts. Stored data counts as untrusted: options, meta, post titles, user names, API answers.
- `sanitize_text_field()` on input doesn't replace escaping on output. `esc_attr()` needs quotes around the attribute, and `esc_url()` is needed for every `href` and `src`.
- Shortcode and block attributes are escaped: a contributor can write them, and they run for the administrator who previews the post.
- `add_query_arg()` and `remove_query_arg()` results are escaped with `esc_url()`.
- **JavaScript:** no `innerHTML`, `.html()`, `.append()` with strings, `insertAdjacentHTML`, `document.write` or `dangerouslySetInnerHTML` fed with data from a request, the page address or an API. `postMessage` handlers check `event.origin`.

**Database**
- Every query with a variable uses `$wpdb->prepare()` with placeholders, no variables inside the quoted SQL. Table and column names and `ORDER BY`/`ASC` can't be placeholders in older WordPress: compare them with a fixed list (`%i` needs WordPress 6.2).
- `LIKE` values go through `$wpdb->esc_like()` first. `esc_sql()` without quotes around the value protects nothing. `IN ( … )` lists get one placeholder per value.

**Files**
- Uploads go through `wp_handle_upload()` or `media_handle_upload()`, with a capability check and a list of allowed types. Never trust the name or type the browser sent.
- A path never comes straight from the request: only a known name from a list, or `realpath()` checked to be inside the expected folder. This goes for downloads, templates, deletes and `include`.
- Exports, logs and backups with private data aren't readable by address in `uploads/`.
- Every PHP file stops when opened directly.

**Other servers**
- An address that a user can set is fetched with `wp_safe_remote_get()`, never `wp_remote_get()`, and preferably limited to known hosts.
- `sslverify` is never false. Answers are checked and escaped like any other input.
- Webhooks and payment callbacks verify the sender's signature with `hash_equals()`, and check the amount and the order on the server, never from the browser.

**Secrets and private data**
- No API keys, passwords or tokens in the code, in JavaScript given to the page (`wp_localize_script()`), or in the repo's history: `git log --all --oneline -E -i -G'(api|secret)_?key|password[^a-z]+[a-z0-9]+'` lists commits to look at. A leaked one must be *replaced*; deleting the line isn't enough. Tell the user where it is, never repeat its value.
- Tokens and one-time links come from `wp_generate_password()` or `random_bytes()`, not `rand()`, `uniqid()`, `time()` or `md5()` of something known. They expire.
- Errors and debug output don't reach visitors. Logs hold no passwords, cards or full requests.
- Redirects to an address from the request use `wp_safe_redirect()` followed by `exit`.

**Dangerous functions**
- `unserialize()` or `maybe_unserialize()` on anything a user can set: use JSON.
- `eval()`, `extract()`, `create_function()` and shell commands: remove them.
- `call_user_func()` with a name from the request.

**Themes** have fewer entry points, but the same rules: Customizer settings each have a `sanitize_callback`, templates escape titles, search terms (`get_search_query()` inside attributes) and author fields, and patterns print nothing from the request.

## 3. Bundled libraries
Only libraries that ship. This part is advice: it never blocks anything.
- **With lock files:** `composer audit --no-dev --locked` and `npm audit --omit=dev`. Both send the list of library names and versions to the public Packagist or npm service, nothing else. JavaScript bundled into `build/` is often listed under `devDependencies`; when it is, look at `npm audit` without `--omit=dev` for the names the sources import.
- **Copied into the repo** (`assets/vendor/`, `lib/`, minified files): read the name and version from the file's banner, then look them up in GitHub's public advisories:
  ```bash
  gh api -X GET /advisories -f ecosystem=npm -f affects='jquery@3.4.1' --jq '.[] | "\(.severity)  \(.summary)  \(.html_url)"'
  ```
  Use `ecosystem=composer` and `vendor/package@version` for PHP. No output means no known problem, if the name is right: check it on npmjs.com or packagist.org.
- Say for each hit whether the plugin uses the affected part, and which version fixes it. Libraries WordPress ships itself (jQuery, for example) shouldn't be bundled at all.

## 4. Machine check
- With `.github/scripts/security-check.sh` in the repo: `bash .github/scripts/security-check.sh --all`. Otherwise with PHPCS and the WordPress standards installed:
  ```bash
  vendor/bin/phpcs -q --extensions=php --ignore='*/vendor/*,*/node_modules/*,*/tests/*' --standard=WordPress --sniffs=WordPress.Security.EscapeOutput,WordPress.Security.ValidatedSanitizedInput,WordPress.Security.NonceVerification,WordPress.DB.PreparedSQL,WordPress.DB.PreparedSQLPlaceholders --report=full .
  ```
- Check that it scanned files (a count above 0). Without PHPCS, say this step was skipped and go on.
- Look at every hit; many are harmless and some real holes aren't listed. Read each existing `phpcs:ignore` for these rules as well: is the reason still true?

## 5. Check your own findings
Before reporting, read each finding's path once more from the request to the end, looking for what would stop it: a check in the calling function, a parent class or an earlier hook, or core already escaping the value. Drop what doesn't hold. Report what you can't settle as "needs checking".
