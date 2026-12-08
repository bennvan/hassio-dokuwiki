# Maintainer release guide

These instructions are for the maintainer of `bennvan/hassio-dokuwiki`.
Home Assistant users install and update the add-on through the app store;
they do not need a GitHub token or publishing access.

## Maintaining releases

Core and plugin code is downloaded at build time. This repository tracks source
commits, archive checksums, build scripts and defaults, rather than duplicate Git
repositories or installed source trees. The 48 external component archives have
been matched against the tested development code. The manifest is
`dokuwiki/sources.inventory.json`; `dokuwiki/source-review.json` records the initial
review. Bundled components retain their licences and attribution in the image.

1. Update and test the development wiki, committing and pushing your own plugins
   in their respective repositories as usual.
2. Refresh the source inventory using the development wiki's actual path:

   ```sh
   python3 dokuwiki/tools/sources.py inventory --wiki /path/to/development/dokuwiki
   ```

   Its location does not need any particular relationship to this repository.
   Unchanged verified entries retain their archive pins. Changed entries require
   review and a downloadable archive pinned to the exact tested commit, its SHA256
   and installed tree hash. A floating `master`/`latest` download is not a release pin.
3. Review the manifest diff. Set verified archive fields only after matching the
   downloaded archive against the installed code. For a core update, also update
   the core constants/version check in `sources.py`. For a PHP update, change its
   version and digest in the Dockerfile, then rebuild and test.
4. Run the checks below, build the image, and run the disposable smoke test.
5. Bump the version in `dokuwiki/config.yaml`, the Dockerfile label and
   `compose.yaml`; add release notes in `dokuwiki/CHANGELOG.md` and update the
   version examples below and in `tests/smoke.py`. Commit and push to `main`.
   The **Publish GHCR image** workflow builds, tests and publishes the new image.
   Wait for it to succeed before updating Home Assistant. See the automatic
   publishing section below; local publication is still available as a fallback.

```sh
python3 -B -m unittest discover -s tests -v
python3 dokuwiki/tools/sources.py check-release
docker compose build
python3 -B tests/smoke.py --image hassio-dokuwiki:0.1.21
```

The smoke test creates synthetic accounts/content in temporary Docker volumes and
removes them afterwards. It checks setup, editing, avatar resizing, uploads,
private media ACLs, byte ranges, Approve, authenticated MCP, proxy handling,
CSS/JavaScript compilation, container replacement and stopped backup/restore.
It does not replace a Home Assistant installation/update test or visual testing
of every plugin feature.

Base images are digest-pinned. OS packages receive the Debian repository's current
updates at build time, so this is not a claim of bit-for-bit identical image
rebuilds. Changing an upstream archive's bytes causes verification to fail rather
than silently installing different code.

Optional inspection without Docker:

```sh
python3 dokuwiki/tools/sources.py assemble --archive-cache dokuwiki/.cache --output dokuwiki/.build/review-new
```

The output must be a new directory. Generated `.build/`, `.cache/` and `.preview/`
files are ignored by Git; they must not be committed. `prepare` can also create a
local source preview, but release builds always use verified remote archives.

## Automatic GitHub Actions publishing

The workflow [Publish GHCR image](.github/workflows/publish-ghcr.yml) runs when
`dokuwiki/config.yaml` is pushed to `main`. It compares the version with the
previous push and skips publication if the version is unchanged.

For each new version it:

1. Checks consistent release versions, verified source pins and packaging tests.
2. Logs into GHCR using GitHub's built-in `GITHUB_TOKEN` and refuses to overwrite
   an existing image tag. Permission/network errors also stop the release.
3. Builds the amd64 image, with GitHub Actions build caching, and runs the
   disposable-container smoke test against that image.
4. Pushes the tested image to `ghcr.io/bennvan/hassio-dokuwiki:VERSION` and checks
   that it can be downloaded anonymously.

No classic token or repository secret needs to be added. The workflow has
`contents: read` and `packages: write` permissions and does not commit, bump
versions, or update the development wiki. Source archives are still verified
inside the Docker build. The local publishing script remains available.

Because the repository version changes before the hosted build finishes, Home
Assistant may briefly offer the update before its image is available. Wait for
**Actions → Publish GHCR image** to turn green before installing it.

One-time setup for an existing GHCR package:

- Ensure Actions is enabled for this repository.
- In the `hassio-dokuwiki` package settings, under **Manage Actions access**, grant
  `bennvan/hassio-dokuwiki` **Write** access if it is not already granted through
  the linked repository. Keep the package public for Home Assistant downloads.
- GitHub documents this access model in
  [Publishing packages with GitHub Actions](https://docs.github.com/en/packages/managing-github-packages-using-github-actions-workflows/publishing-and-installing-a-package-with-github-actions).

Source downloads log their URL and retry transient network/server failures up to
three times. Archive checksum mismatches still fail immediately.

If a run fails before publication, fix the issue and rerun it. For changes pushed
without another version bump, use **Actions → Publish GHCR image → Run workflow**
on `main` to build the current release. If the image already exists, the workflow
stops: check public access separately with `./publish-ghcr.sh --check-public`, or
bump the version for a code change. Do not overwrite or delete published versions.

## Publish a prebuilt image locally (fallback)

Run from this repository on your PC:

```sh
./publish-ghcr.sh
```

The script reads the version in `dokuwiki/config.yaml`, checks that source pins
are verified, builds the amd64 image and pushes
`ghcr.io/bennvan/hassio-dokuwiki:VERSION`. It adds Home Assistant's version, type
and architecture labels. It does not bump versions, run tests or commit/push Git.
The Docker build still verifies downloaded source checksums and runtime PHP
extensions. Prepare and test the release changes before publishing.

Prerequisites: Bash, Python 3 and Docker with BuildKit on a local Linux engine,
with permission to use Docker without sudo. You can run the script from any
working directory. It prompts for your GitHub username (default `bennvan`) and
classic token. Token input is hidden and passed through stdin; Docker's temporary
login directory is removed when the script exits. Your usual Docker login is
not changed. Do not put the token in this repository or a command-line argument.

First-time setup:

1. [Create a classic token with `write:packages`](https://github.com/settings/tokens/new?scopes=write:packages).
   Broader `repo` and `delete:packages` permissions are not needed for publishing
   this public image. Your GitHub account must have access to the destination.
2. Run `./publish-ghcr.sh`. It refuses to overwrite a tag it can find. Before a
   package's first publication, GHCR can deny the tag lookup; in that case the
   script asks you to confirm that this is the first publication. Stop and fix
   network/permission errors instead if the package already exists.
3. In GitHub, open your profile's **Packages → hassio-dokuwiki → Package settings**
   and change its visibility to **Public**. The repository's visibility alone
   does not guarantee that the package is public.
4. Run `./publish-ghcr.sh --check-public`. This checks the versioned manifest
   without your credentials. Do this before advertising the image to Home Assistant.
5. Uncomment `image: ghcr.io/bennvan/hassio-dokuwiki` in `dokuwiki/config.yaml`,
   then commit and push the add-on release. Home Assistant uses the version field
   as the image tag and downloads it instead of building locally.

When publishing locally, prepare the version/source pins, publish the image,
check public access, then push the add-on repository. That push will also trigger
the workflow, which will stop because the image tag already exists. Use the
automatic workflow alone for normal releases to avoid this duplicate attempt. Keep previous version tags
available for backup restoration and never overwrite a published version.

Use `./publish-ghcr.sh --build-only` to build without login/upload. It produces
the same GHCR-tagged local image, which you can pass to the existing smoke test.
The normal `docker compose` development workflow remains available. No wiki data,
configuration from your running instance or credentials are copied into the image.

Public registry images are downloaded again on restore instead of being included
in each add-on backup. Continue backing up Share for wiki content and configuration.
See [GitHub's container registry documentation](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)
and [Home Assistant's image configuration](https://contributors.home-assistant.io/apps/reference/configuration/).
