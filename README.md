# homebrew-kit

Distribution tap for next-generation developer CLIs, AI agent runtimes, and terminal-native tooling.

---

## Available Tools

| Tool | Homebrew (macOS) | Curl (macOS & Linux) | Description |
| :--- | :--- | :--- | :--- |
| **rehearsal** | `brew install pyradoxic/kit/rehearsal` | `curl -fsSL https://raw.githubusercontent.com/pyradoxic/homebrew-kit/main/install/rehearsal.sh \| sh` | Open-source platform for running fleets of real AI agent harnesses |

---

## Quick Install

### Homebrew (macOS)
```bash
brew install pyradoxic/kit/rehearsal
rehearsal
```

### Curl (macOS & Linux)
```bash
curl -fsSL https://raw.githubusercontent.com/pyradoxic/homebrew-kit/main/install/rehearsal.sh | sh
rehearsal
```

---

## Security & Isolation

- **SHA-256 Verified Releases:** Every Homebrew formula and `curl` installer pins and verifies the exact SHA-256 digest of its release artifact before installation.
- **Isolated Runtime Environments:** Python tools install into isolated `uv` tool environments rather than mutating system Python packages.
- **Modular Layout:** Each tool is isolated under `Formula/<tool>.rb` and `install/<tool>.sh`, updated via `scripts/release.sh`.

---

## Maintainer Release Workflow

```bash
# 1. Build wheel in the tool repo (e.g. rehearsal)
make dist

# 2. Pin version & SHA-256 across Formula/ and install/
sh scripts/release.sh rehearsal 0.1.0 ../rehearsal/dist/rehearsal-0.1.0-py3-none-any.whl

# 3. Push formula/installer and upload the release asset
git add Formula/rehearsal.rb install/rehearsal.sh && git commit -m "Release rehearsal v0.1.0" && git push
gh release create rehearsal-v0.1.0 ../rehearsal/dist/rehearsal-0.1.0-py3-none-any.whl \
  --repo pyradoxic/homebrew-kit --title "rehearsal v0.1.0" --notes "Initial release"
```
