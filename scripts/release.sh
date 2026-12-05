#!/usr/bin/env sh
set -eu

if [ "$#" -ne 3 ]; then
    echo "Usage: sh scripts/release.sh <tool> <version> <path-to-wheel>" >&2
    echo "Example: sh scripts/release.sh rehearsal 0.1.0 ../rehearsal/dist/rehearsal-0.1.0-py3-none-any.whl" >&2
    exit 1
fi

TOOL="$1"
VERSION="$2"
WHEEL_PATH="$3"

if [ ! -f "$WHEEL_PATH" ]; then
    echo "Error: wheel file not found: $WHEEL_PATH" >&2
    exit 1
fi

FORMULA="Formula/${TOOL}.rb"
INSTALLER="install/${TOOL}.sh"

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

TAG="${TOOL}-v${VERSION}"
WHEEL_NAME="$(basename "$WHEEL_PATH")"

/usr/bin/python3 - "$FORMULA" "$INSTALLER" "$TOOL" "$VERSION" "$SHA256" "$WHEEL_NAME" <<'PY'
import re
import sys
from pathlib import Path

formula_path, installer_path, tool, version, sha256, wheel_name = sys.argv[1:7]

formula = Path(formula_path).read_text(encoding="utf-8")
formula = re.sub(
    r'url "https://github\.com/pyradoxic/homebrew-kit/releases/download/[^"]+"',
    f'url "https://github.com/pyradoxic/homebrew-kit/releases/download/{tool}-v{version}/{wheel_name}"',
    formula,
)
formula = re.sub(r'version "[^"]+"', f'version "{version}"', formula, count=1)
formula = re.sub(r'sha256 "[0-9a-f]{64}"', f'sha256 "{sha256}"', formula, count=1)
Path(formula_path).write_text(formula, encoding="utf-8")

installer = Path(installer_path).read_text(encoding="utf-8")
installer = re.sub(r'^VERSION="[^"]+"', f'VERSION="{version}"', installer, flags=re.MULTILINE)
installer = re.sub(r'^WHEEL_SHA256="[0-9a-f]{64}"', f'WHEEL_SHA256="{sha256}"', installer, flags=re.MULTILINE)
Path(installer_path).write_text(installer, encoding="utf-8")
PY

ruby -c "$FORMULA" >/dev/null
sh -n "$INSTALLER"

echo "Updated $FORMULA and $INSTALLER"
echo "  tag:    $TAG"
echo "  sha256: $SHA256"
echo ""
echo "Next steps (run when ready to publish):"
echo "  git add $FORMULA $INSTALLER && git commit -m \"Release ${TOOL} v${VERSION}\" && git push"
echo "  gh release create ${TAG} \"${WHEEL_PATH}\" --repo pyradoxic/homebrew-kit --title \"${TOOL} v${VERSION}\" --notes \"Release ${TOOL} v${VERSION}\""
