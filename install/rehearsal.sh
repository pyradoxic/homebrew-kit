#!/usr/bin/env sh
set -eu

TOOL="rehearsal"
VERSION="0.1.0"
WHEEL_NAME="rehearsal-${VERSION}-py3-none-any.whl"
WHEEL_URL="${REHEARSAL_WHEEL_URL:-https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-v${VERSION}/${WHEEL_NAME}}"
WHEEL_SHA256="bb4fc17c33c30cc832f4cbe9621e2bc66cab80aa57aeacf7265e7958e90e2236"

if ! command -v curl >/dev/null 2>&1; then
    echo "Error: 'curl' is required to install ${TOOL}." >&2
    exit 1
fi

verify_sha256() {
    file_path="$1"
    expected="$2"
    if command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "$file_path" | awk '{print $1}')"
    elif command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "$file_path" | awk '{print $1}')"
    else
        echo "Error: neither 'shasum' nor 'sha256sum' is available for integrity verification." >&2
        exit 1
    fi

    if [ "$actual" != "$expected" ]; then
        echo "Error: SHA-256 checksum mismatch for ${WHEEL_NAME}." >&2
        echo "  expected: ${expected}" >&2
        echo "  actual:   ${actual}" >&2
        exit 1
    fi
}

if ! command -v uv >/dev/null 2>&1; then
    echo "Installing uv (isolated Python package manager)..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
fi

if ! command -v uv >/dev/null 2>&1; then
    echo "Error: uv was installed but is not on PATH. Open a new terminal and re-run." >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

echo "Downloading ${TOOL} v${VERSION}..."
curl -fsSL "$WHEEL_URL" -o "${TMP_DIR}/${WHEEL_NAME}"

if [ -z "${REHEARSAL_WHEEL_URL:-}" ]; then
    echo "Verifying SHA-256 integrity..."
    verify_sha256 "${TMP_DIR}/${WHEEL_NAME}" "$WHEEL_SHA256"
fi

echo "Installing ${TOOL} into isolated uv tool environment..."
uv tool install --force --reinstall "${TMP_DIR}/${WHEEL_NAME}"

echo ""
echo "${TOOL} v${VERSION} installed successfully."
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *)
        echo "Note: add ~/.local/bin to your PATH (or open a new terminal):"
        echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
        ;;
esac
echo "Run '${TOOL}' to get started."
