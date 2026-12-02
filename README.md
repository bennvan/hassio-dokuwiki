# DokuWiki for Home Assistant

DokuWiki Mort with a maintained Bootstrap3 template and 46 additional plugins,
packaged as a Home Assistant add-on for amd64 PCs/VMs.

The runtime uses Nginx, PHP-FPM 8.5.12, SQLite and X-Accel-Redirect. It serves HTTP
on a separate port (8080 by default); it does not use Home Assistant ingress.

## Install on Home Assistant

After this repository has been published:

1. Add `https://github.com/bennvan/hassio-dokuwiki` to the add-on store's repositories.
2. Install DokuWiki. With `image` configured, Home Assistant downloads the published
   image; otherwise it builds from the pinned sources.
3. Start it and open the web interface on port 8080 (or your chosen mapped port).
4. Complete `/install.php` to choose the wiki name, administrator and access policy.

The installer is blocked after setup. No development accounts, pages, media,
approval database or API credentials are included. The initial logo and favicon
are DokuWiki's; upload `wiki:logo.png` (or SVG) and `wiki:favicon.ico` to change them.
See [the add-on documentation](dokuwiki/DOCS.md) for storage and reverse proxies.

## Run the same image locally

Docker Engine with Compose is required. From this repository:

```sh
docker compose up -d --build
```

Open <http://localhost:8081/install.php>. This uses its own named Docker volume;
it does not mount or modify the development wiki. `docker compose down` stops and
removes the container while retaining this volume. Adding `--volumes` deletes the
local test wiki, so use that only when intentionally starting fresh.

Both Compose and Home Assistant use `dokuwiki/Dockerfile`. This is a release test
environment; it does not yet mount editable plugin repositories for live coding.
The existing PHP development server workflow can continue unchanged.

## Persistent storage and backups

```text
/share/dokuwiki/
  conf/   settings, accounts, ACLs, styles and configuration overrides
  data/   pages, media, revisions, metadata, indexes, caches and plugin databases
```

First startup creates a clean wiki once. Updates reuse these directories without
overwriting local settings. Shipped core defaults come from the new image; links
in `conf/` expose those defaults to plugins that read them directly. An existing,
unrecognised storage directory stops startup instead of being silently imported.
Importing an old wiki needs a separate migration review.

Back up **both the Share folder and the add-on**. Stop the add-on before taking
the backup, then restart it, so SQLite and wiki files are copied consistently.
`backup: cold` alone does not coordinate copying the separately backed-up Share
folder. Restore both parts. Container replacement or add-on removal leaves the
Share folder in place; an add-on-only backup does not contain the wiki data.

## Code and configuration policy

PHP can write content and configuration but cannot modify packaged core, template
or plugin files. The extension manager can enable/disable plugins; installation
and code updates cannot complete because those paths are read-only to PHP. The
core upgrade plugin is disabled. Code updates are shipped as add-on releases.

Initial settings are a reviewed, generic subset in `dokuwiki/seeds/`, not a copy
of development `conf/`. Shared presentation styles live in the template; no
`userstyle.css` is seeded. Owners can add that file for their own overrides.
The initial configuration includes the maintained ACLPlusRegex rules for public,
personal and group namespaces, running BEFORE core ACL checks and for anonymous
visitors too. Matching regex rules take precedence over the installer's base ACL
policy. Review `conf/aclplusregex.conf` when choosing access permissions. Personal
interwiki links and other site-specific settings are not carried over. Owners manage their settings through
DokuWiki after setup. PHP allows 32 MiB per uploaded file; Nginx accepts 40 MiB
requests to leave room for form data.

The PHP build checks SQLite3/PDO SQLite, GD with JPEG/PNG/WebP, EXIF, ZIP, cURL,
mbstring, DOM/XML, JSON, OpenSSL and related standard extensions. MCP is included;
its remote API access is disabled until the owner enables and configures it.
Plugins that use external services (for example the diagram editor) still need
those services; pinning packaged code does not make the wiki fully offline.

Maintainer instructions: [Preparing and publishing releases](RELEASING.md).
