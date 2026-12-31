#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 --version <semver> --commit <git-ref> --output-dir <dir>" >&2
}

version=""
commit="HEAD"
output_dir="dist"

while (($#)); do
  case "$1" in
    --version)
      version="${2:-}"
      shift 2
      ;;
    --commit)
      commit="${2:-}"
      shift 2
      ;;
    --output-dir)
      output_dir="${2:-}"
      shift 2
      ;;
    *)
      usage
      exit 2
      ;;
  esac
done

if [[ -z "$version" ]]; then
  usage
  exit 2
fi

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid semantic version: $version" >&2
  exit 2
fi

repo_root=$(git rev-parse --show-toplevel)
source_commit=$(git rev-parse "$commit^{commit}")
mkdir -p "$output_dir"
output_dir=$(cd "$output_dir" && pwd)
archive_name="splash-${version}.zip"
archive_path="$output_dir/$archive_name"
manifest_name="package-manifest.json"
checksum_name="SHA256SUMS.txt"

if [[ -e "$archive_path" ]]; then
  echo "Refusing to overwrite existing archive: $archive_path" >&2
  exit 1
fi

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
package_root="$work_dir/Splash"
mkdir -p "$package_root"

git -C "$repo_root" archive --format=tar "$source_commit:src/Splash" |
  tar -xf - -C "$package_root"

mkdir -p "$package_root/data/splash"
printf '%s\n' "$version" > "$package_root/data/splash/version.txt"

cat > "$package_root/$manifest_name" <<EOF
{
  "package": "Splash",
  "format": "WinCC OA subproject zip",
  "version": "$version",
  "sourceCommit": "$source_commit",
  "supportedWinccOaVersions": ["3.21", "3.22"]
}
EOF
cp "$package_root/$manifest_name" "$output_dir/$manifest_name"

rm -rf "$package_root/log"
mkdir -p "$output_dir"
python3 - "$work_dir/Splash" "$archive_path" <<'PY'
import os
import sys
import zipfile

root = os.path.abspath(sys.argv[1])
archive = os.path.abspath(sys.argv[2])
with zipfile.ZipFile(archive, "w", compression=zipfile.ZIP_DEFLATED) as output:
    for directory, _directories, files in os.walk(root):
        for name in files:
            path = os.path.join(directory, name)
            relative = os.path.relpath(path, os.path.dirname(root))
            output.write(path, relative.replace(os.sep, "/"))
PY

if command -v sha256sum >/dev/null 2>&1; then
  sha256=$(sha256sum "$archive_path" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
  sha256=$(shasum -a 256 "$archive_path" | awk '{print $1}')
else
  echo "No SHA-256 utility is available." >&2
  exit 1
fi
printf '%s  %s\n' "$sha256" "$archive_name" > "$output_dir/$checksum_name"

printf 'archive=%s\nsha256=%s\ncommit=%s\n' \
  "$archive_path" "$sha256" "$source_commit"
