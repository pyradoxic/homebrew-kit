#!/usr/bin/env sh
# Pin a tool's new release in its formula and curl installer.
#
# Usage: sh scripts/release.sh <tool> <version> <path-to-wheel>
#
# Contract (the tool repositories' release automation relies on it):
#   Formula/<tool>.rb   sets the release `url`, `version` and source `sha256`, and drops any `bottle do ... end`
#                       block: bottles of an older wheel no longer match. `brew bottle --merge --write` adds the
#                       new version's bottles once they are built.
#   install/<tool>.sh   sets VERSION and WHEEL_SHA256.
# Every edited line must occur exactly once; otherwise the script exits 1 and writes nothing.
set -eu

if [ "$#" -ne 3 ]; then
    echo "Usage: sh scripts/release.sh <tool> <version> <path-to-wheel>" >&2
    echo "Example: sh scripts/release.sh rehearsal 0.2.0 ../rehearsal/dist/rehearsal-0.2.0-py3-none-any.whl" >&2
    exit 1
fi

TOOL="$1"
VERSION="$2"
WHEEL_PATH="$3"
FORMULA="Formula/${TOOL}.rb"
INSTALLER="install/${TOOL}.sh"
WHEEL_NAME="$(basename "$WHEEL_PATH")"

if [ ! -f "$WHEEL_PATH" ]; then
    echo "Error: wheel file not found: $WHEEL_PATH" >&2
    exit 1
fi

case "$WHEEL_NAME" in
    "${TOOL}-${VERSION}-"*.whl) ;;
    *)
        echo "Error: wheel $WHEEL_NAME does not belong to ${TOOL} ${VERSION}." >&2
        exit 1
        ;;
esac

if [ ! -f "$FORMULA" ] || [ ! -f "$INSTALLER" ]; then
    echo "Error: expected both $FORMULA and $INSTALLER to exist." >&2
    exit 1
fi

if command -v shasum >/dev/null 2>&1; then
    SHA256="$(shasum -a 256 "$WHEEL_PATH" | awk '{print $1}')"
elif command -v sha256sum >/dev/null 2>&1; then
    SHA256="$(sha256sum "$WHEEL_PATH" | awk '{print $1}')"
else
    echo "Error: shasum or sha256sum is required." >&2
    exit 1
fi

python3 - "$FORMULA" "$INSTALLER" "$TOOL" "$VERSION" "$SHA256" "$WHEEL_NAME" <<'PY'
import re
import sys
from pathlib import Path

formula_path, installer_path, tool, version, sha256, wheel_name = sys.argv[1:7]
url = f"https://github.com/pyradoxic/homebrew-kit/releases/download/{tool}-{version}/{wheel_name}"


def pin(text, pattern, replacement, path, optional=False):
    result, count = re.subn(pattern, replacement, text, flags=re.MULTILINE | re.DOTALL)
    if count == 1 or (optional and count == 0):
        return result
    sys.exit(f"Error: {path}: expected exactly one match of {pattern!r}, found {count}.")


formula = Path(formula_path).read_text(encoding="utf-8")
formula = pin(formula, r"^  bottle do\n.*?^  end\n\n", "", formula_path, optional=True)
formula = pin(formula, r'^(  url )"https://github\.com/pyradoxic/homebrew-kit/releases/download/[^"]+"', rf'\g<1>"{url}"', formula_path)
formula = pin(formula, r'^(  version )"[^"]+"$', rf'\g<1>"{version}"', formula_path)
formula = pin(formula, r'^(  sha256 )"[0-9a-f]{64}"$', rf'\g<1>"{sha256}"', formula_path)

installer = Path(installer_path).read_text(encoding="utf-8")
installer = pin(installer, r'^VERSION="[^"]+"$', f'VERSION="{version}"', installer_path)
installer = pin(installer, r'^WHEEL_SHA256="[0-9a-f]{64}"$', f'WHEEL_SHA256="{sha256}"', installer_path)

Path(formula_path).write_text(formula, encoding="utf-8")
Path(installer_path).write_text(installer, encoding="utf-8")
PY

ruby -c "$FORMULA" >/dev/null
sh -n "$INSTALLER"

echo "Pinned ${TOOL} ${VERSION} in $FORMULA and $INSTALLER"
echo "  sha256: $SHA256"
echo "Bottles: build them on each platform, then run brew bottle --merge --write (see README)."
