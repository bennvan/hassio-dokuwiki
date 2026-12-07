# Changelog

## 0.1.19 — 2026-12-07

- Fix excessive space below ordinary tables when section-edit buttons are shown,
  preserving table edit markers and equal-height card grids.
- Add optional Linklist empty-result messages with `none:"No documents"`, including
  filtered and inline lists and PDF output.

Existing settings and content are unchanged.

## 0.1.18 — 2026-12-03

- Migrate Bootstrap3's HTML processing to PHP's native HTML5 DOM parser for
  faster rendering, including large pages that previously skipped styling.
- Reduce layout shifts while DataTables controls, table entry counts, navbar
  icons and page-navigation icons load.
- Bundle custom Linklist with AND tag filters and inline output using spaces, commas,
  pipes or semicolons.
- Refresh Add New Page, Include, NSPages, PageRedirect and SearchIndex to the latest versions.

Existing settings and content are unchanged. No development pages, media,
accounts or databases are included.

## 0.1.17 — 2026-12-02

- Apply Home Assistant’s timezone to PHP at startup, fixing approval and other
  wiki date displays that previously used UTC. Daylight saving follows the zone.
- Allow standalone Compose users to set `TZ`; default to UTC when unset.

Stored timestamps, approval records and persistent settings are unchanged.
Refresh cached wiki pages if previously rendered dates still show UTC.

## 0.1.16 — 2026-12-02

- Support custom icon colours in BootsWrapper callouts, card thumbnails and other
  components using the shared icon renderer, e.g. `fa:broom?64&color=#005387`.
- Apply the icon colour in browser and PDF output without changing the title,
  border or background colour. Existing defaults and icon sizing are preserved.

Existing settings and content are unchanged.

## 0.1.15 — 2026-11-24

- Darken BootsWrapper light badges to `#ebebeb`.
- Bundle SPLRegistry, disabled by default on fresh installs and upgrades; owners
  can enable it through Extension Manager. Explicit existing choices are preserved.

Existing settings and content are unchanged. No development pages, media or
registry data are included.

## 0.1.14 — 2026-11-07

- Restore equal-height cards within each grid row, stretching thumbnail-card
  footers to fill the remaining space while keeping section-edit buttons clear.
- Preserve responsive card wrapping and minimum widths.

Existing settings and content are unchanged.

## 0.1.13 — 2026-11-05

- Use the configured wiki title in contributor email subjects, in both the
  contributor popovers and the Show All list. Encode the subject correctly
  for titles containing spaces, quotes, ampersands or non-ASCII characters.

Existing settings and content are unchanged.


## 0.1.12 — 2026-11-05

- Use the Icons plugin's `icon>` prefix for card thumbnails, for example
  `thumbnail="icon>iso7010:m003?64"`. This replaces the temporary `icon:` prefix
  introduced in 0.1.11; update any cards using that prefix. Media paths in an
  `icon` namespace remain ordinary image thumbnails.
- Preserve `>` inside quoted card attributes and close only the opening tag
  when parsing BootsWrapper attributes. Browser and PDF thumbnails retain
  their requested size.

Existing settings and content are unchanged; page syntax is not migrated
automatically. No development pages, media or configuration are included.


## 0.1.11 — 2026-11-05

- Accept Icons-plugin identifiers as card thumbnails, for example
  `thumbnail="icon:iso7010:m003?64"`, with fixed-size browser icons and local SVG
  images in PDF exports. Existing image thumbnails retain their syntax.
- Keep card grids readable by wrapping cards before they become too narrow;
  preserve icon sizes and whole footer words. Allow edit wrappers to grow around
  their edit buttons so they do not cause vertical scrolling.
- Improve responsive callout icon spacing and add more space below callout titles
  in browser and PDF output.

Existing settings and content are unchanged. No user stylesheet, development
pages, media, templates or databases are included.


## 0.1.10 — 2026-11-05

- Bundle the maintained DW2PDF fork with templates in persistent
  `conf/dw2pdf/tpl/`, template-local TrueType fonts through `fonts.json`, a
  template chooser when multiple templates exist, and local image loading.
- Improve PDF rendering of BootsWrapper layouts/components, LaTeXCaption
  figures, DataTables, tag badges and Bootstrap3 tables/document spacing.
- Bundle 332 ISO 7010 safety signs with artwork attribution. Render bundled
  Icons and BootsWrapper component icons as local SVG images in PDFs; reserve
  sized browser icon placeholders to reduce layout shifts.
- Add approval messages, `@APPROVE_MESSAGE@`, reusable approval/edit history
  rendering and improved approval comparisons. Update CodeMirror highlighting.
- Bundle upstream DenyActions. Fresh installations restrict `diff`, `revisions`
  and `recent` to editors, while retaining direct revision access for Approve.

Existing installations keep their settings. Configure DenyActions manually if
wanted; see DOCS.md. DW2PDF remains disabled by default on fresh installations.
No development templates, fonts, pages, media or databases are imported.


## 0.1.9 — 2026-11-04

- Fix BootsWrapper popup and contextual component icons for Font Awesome 7,
  including callouts, cards, panels, alerts, buttons, badges, labels and ribbons.
- Update bundled help examples to use current icon names.
- Align Bootstrap3’s bundled Font Awesome fallback with the Icons plugin; fix
  fallback SVG sizing and refresh cached responses when the collection changes.

## 0.1.8 — 2026-11-04

- Add `@APPROVE_NAME@` to show the approving user's current full name. It uses
  the stored username to look up the authentication backend; no database change
  is needed. If the name or account is unavailable, it falls back to the username.

## 0.1.7 — 2026-11-04

- Treat 400×400 as the maximum avatar upload size. Smaller photos are no longer
  enlarged; centre-cropping to a square and PNG conversion are retained.
- Update the profile photo help text to explain the size limit.

Existing avatars are unchanged. Re-upload the original photo to replace an avatar
that was enlarged by an earlier release.

## 0.1.6 — 2026-11-04

- Add the Add New Page plugin.
- Bundle DW2PDF, disabled by default on fresh installations. Existing installations
  retain their plugin settings; disable DW2PDF in Extension Manager if unwanted.
- Remove Wrap; convert existing `<WRAP>`/`<wrap>` content to BootsWrapper's
  lowercase `<wrapper>` syntax. Historical revisions using Wrap will no longer
  render those blocks.
- Support nested block wrappers and `<wrapper inline="true">` for inline spans
  that stay within the surrounding paragraph. Uppercase `<WRAPPER>` is no longer
  supported; existing inline uses of lowercase wrappers need `inline="true"`.
- Add plain DataTables with merged cells, stripe and border controls, custom
  border/header colours and responsive horizontal overflow on small screens.
- Fix Bootstrap3 table handling so mixed heading cells and vertical merges are
  preserved; respect per-table styling options.
- Save uploaded profile photos at 400×400, with appropriately sized cached
  thumbnails for navigation, contributors and tooltips. Existing photos are kept.
- Show `TBD` for approval variables on unapproved draft revisions; approved
  revisions keep their approval metadata.

Starter content/settings apply only to new installations. Existing pages, media,
accounts, approval databases and configuration are never overwritten.

## 0.1.5 — 2026-11-03

- Fix Highlight.js warnings caused by Mort's copy button inside code blocks;
  retain one copy control and preserve literal HTML/entities when copying.
- Keep the editor full-width below the draft autosave status.
- Keep CodeMirror settings and theme choices on-screen on mobile, with a
  visible Close settings control, outside-tap dismissal and Escape support.
- Keep the template's normal JavaScript bundling; no automatic cache-refresh
  mechanism is added. Purge generated JavaScript and reload if stale assets persist.

## 0.1.4 — 2026-11-03

- Bundle Font Awesome Free 7.3.1 and the updated Icons picker: collection search,
  fixed-width control, improved sizing/layout and explicit `fa>` insertion.
  Old Font Awesome icon names are not retained as compatibility aliases.
- Refresh cached toolbar JavaScript when the Icons toolbar definition changes,
  and preserve SVG dimensions and collection cache dependencies.
- Add Ctrl+/ (Cmd+/ on macOS) comment toggling in CodeMirror Extended Syntax.
  Wiki comments use the bundled Comment Syntax plugin; code blocks use their
  language's comment syntax.

- Include the editable custom 404 page in starter content for new installations.
  Existing installations can copy it manually to `data/pages/404.txt`; updates
  continue to preserve all existing wiki content.

## 0.1.3 — 2026-11-02

- Set the wiki base directory explicitly so cached Iconify responses use the
  correct internal X-Accel-Redirect path instead of returning a missing page.
- Keep edit/preview request bodies up to 1 MB in memory. Larger uploads can
  still use Nginx temporary files without affecting the upload limit.
- Restore FastCGI response buffering to coalesce early template output with
  rendered content, reducing the empty-template flash during previews.
- Add regression checks for fresh/cached icons and full syntax-page previews.

## 0.1.2 — 2026-11-02

- Upgrade PHP-FPM from 8.5.4 to 8.5.12 and pin the updated official image digest.
  This addresses PHP2Shell (CVE-2026-109618 and CVE-2026-109619).
- Reject older PHP runtimes during the image build and check the running version
  in the container smoke test.
- Existing wiki content, accounts, settings and approval databases remain on Share.
  Install this update and restart the add-on to replace the old PHP workers.

Security references: [PHP 8.5.12 changelog](https://www.php.net/ChangeLog-8.php#8.5.12),
[OOM advisory](https://github.com/php/php-src/security/advisories/GHSA-w8hw-w9fx-j79w),
[stale-state advisory](https://github.com/php/php-src/security/advisories/GHSA-6wmf-4rv5-p3rp).

## 0.1.1 — 2026-11-02

- Include the maintained ACLPlusRegex rules as first-install defaults, with
  BEFORE mode and anonymous processing enabled. Existing ACL settings persist.

- Move Vanilla Pro wide-screen spacing, display-equation scrolling and Wrap border
  styling into the Bootstrap3 template; no custom user stylesheet is seeded.
- Scope navbar spacing to Vanilla Pro and equation scrolling to display math.

Existing installations retain their own `conf/userstyle.css`. If an early local
preview contains the previous stylesheet, remove its migrated/obsolete rules once
after updating; an add-on update does not overwrite user customisations.

## 0.1.0 — 2026-11-02

- Initial amd64 Home Assistant package: DokuWiki 2026-07-14c Mort, Bootstrap3 and
  43 additional plugins, with verified source commits and archive checksums.
- Nginx, PHP-FPM 8.5.4, SQLite and image-processing dependencies; authenticated
  X-Accel media delivery, byte ranges and MCP support.
- Separate HTTP port, no ingress, and persistent `/share/dokuwiki` content/config.
- Clean setup through DokuWiki's installer, generic branding and no development data.
- Release-managed code with editable owner configuration; core updater disabled.
- Approve's Mort database migration fix pinned to commit `e4299f1`.
- One Dockerfile for Home Assistant and local Compose; five packaging tests and
  34 container checks pass, including container replacement and stopped restore.

Home Assistant OS/Supervisor installation is the remaining platform check.
