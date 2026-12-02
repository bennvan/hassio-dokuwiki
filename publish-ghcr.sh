#!/usr/bin/env bash
# Build the prepared release locally and publish its version tag to GHCR.
set +x
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
addon_dir="$repo_dir/dokuwiki"
registry_image=ghcr.io/bennvan/hassio-dokuwiki

case "${1:-}" in
    --help|-h)
        cat <<'HELP'
Usage: ./publish-ghcr.sh [--build-only | --check-public]

Default: build the version in dokuwiki/config.yaml and push it to
         ghcr.io/bennvan/hassio-dokuwiki. Prompts for GitHub username/token.
--build-only: build locally without logging in or pushing.
--check-public: check that this version can be pulled without credentials.

Requires Bash, Python 3 and Docker with BuildKit on a local Linux engine.
Create a classic GitHub token with write:packages. Never put it in the repo.
Prepare the source pins and version first. This script does not bump versions,
run tests, commit files, change package visibility or change Home Assistant.
HELP
        exit 0 ;;
    ''|--build-only|--check-public) ;;
    *) echo 'Unknown option. Use --help.' >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || { echo 'Use --help for usage.' >&2; exit 1; }

# Read the deliberately simple top-level version without a YAML dependency.
version=$(python3 - "$addon_dir/config.yaml" <<'PY'
import pathlib, re, sys
text = pathlib.Path(sys.argv[1]).read_text()
match = re.search(r'^version: ([0-9]+\.[0-9]+\.[0-9]+)\s*$', text, re.M)
if not match:
    sys.exit('Expected a plain major.minor.patch version in config.yaml')
print(match[1])
PY
)
image="$registry_image:$version"
auth_dir=$(mktemp -d)
trap 'rm -rf -- "$auth_dir"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if [[ ${1:-} == --check-public ]]; then
    docker --config "$auth_dir" manifest inspect "$image" >/dev/null
    echo "$image is publicly downloadable."
    exit 0
fi

python3 -B "$addon_dir/tools/sources.py" check-release
docker info >/dev/null
# The isolated login must push to the same local engine used for the build.
docker_host=${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}')}
[[ $docker_host == unix://* ]] || {
    echo 'Run this script against a local Docker engine (Unix socket).' >&2; exit 1;
}

if [[ ${1:-} != --build-only ]]; then
    read -r -p 'GitHub username [bennvan]: ' ghcr_user
    ghcr_user=${ghcr_user:-bennvan}
    read -r -s -p 'GitHub classic token (write:packages): ' ghcr_token
    echo
    [[ -n $ghcr_token ]] || { echo 'No token supplied.' >&2; exit 1; }
    printf '%s' "$ghcr_token" | docker --config "$auth_dir" login ghcr.io \
        --username "$ghcr_user" --password-stdin
    unset ghcr_token
    if docker --config "$auth_dir" manifest inspect "$image" > /dev/null 2> "$auth_dir/manifest-error"; then
        echo "$image already exists. Bump the release version rather than overwrite it." >&2
        exit 1
    fi
    # A new private GHCR package may return DENIED before its first push.
    # Require an explicit first-publication confirmation for ambiguous failures.
    if ! grep -Eqi 'manifest unknown|manifest_unknown|name unknown|name_unknown|no such manifest' "$auth_dir/manifest-error"; then
        cat "$auth_dir/manifest-error" >&2
        echo 'Could not look up the release tag. For a new package this can be normal.' >&2
        read -r -p 'Only for the first publication, type first-publish to continue: ' first_publish
        [[ $first_publish == first-publish ]] || exit 1
    fi
fi

echo "Building $image (linux/amd64)..."
docker build --platform linux/amd64 \
    --label "io.hass.version=$version" \
    --label 'io.hass.type=addon' \
    --label 'io.hass.arch=amd64' \
    --label "org.opencontainers.image.version=$version" \
    --tag "$image" "$addon_dir"

if [[ ${1:-} == --build-only ]]; then
    echo "Built $image; nothing uploaded."
    exit 0
fi

docker --config "$auth_dir" --host "$docker_host" push "$image"
cat <<EOF
Published $image.
On first publication, make the package Public in GitHub's package settings.
Then run ./publish-ghcr.sh --check-public before pushing the add-on config.
Enable this line in dokuwiki/config.yaml to switch Home Assistant to GHCR:
image: $registry_image
Keep old version tags available for restoring backups.
EOF
