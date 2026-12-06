# homebrew-kit

Distribution tap for next-generation developer CLIs, AI agent runtimes, and terminal-native tooling.

---

## Available Tools

| Tool | Homebrew (Apple Silicon Macs) | Curl (any Mac, including Intel, & Linux) | Description |
| :--- | :--- | :--- | :--- |
| **rehearsal** | `brew install pyradoxic/kit/rehearsal` | `curl -fsSL https://raw.githubusercontent.com/pyradoxic/homebrew-kit/main/install/rehearsal.sh \| sh` | Open-source platform for running fleets of real AI agent harnesses |

---

## Quick Install

### Homebrew (Apple Silicon Macs)
```bash
brew install pyradoxic/kit/rehearsal
rehearsal
```

### Curl (any Mac, including Intel, & Linux)
```bash
curl -fsSL https://raw.githubusercontent.com/pyradoxic/homebrew-kit/main/install/rehearsal.sh | sh
rehearsal
```

---

## Security & Isolation

- **SHA-256 Verified Releases:** Every Homebrew formula and `curl` installer pins and verifies the exact SHA-256 digest of its release artifact before installation.
- **Prebuilt Bottles:** Every automated release ships Homebrew bottles, so `brew install` needs no compiler or Command Line Tools.
- **Isolated Runtime Environments:** Python tools install once into a private virtualenv inside their own keg, never into system Python packages, so they start without resolving packages.
- **Modular Layout:** Each tool is isolated under `Formula/<tool>.rb` and `install/<tool>.sh`, pinned by `scripts/release.sh`.

---

## Releasing

Releases are automated. Rehearsal publishes itself when a change that bumps `version` in its `pyproject.toml` is
merged to `main` of `pyradoxic/rehearsal`; its `release` workflow ([`.github/workflows/release.yml`](https://github.com/pyradoxic/rehearsal/blob/main/.github/workflows/release.yml)) then:

| Step | What happens here |
| :--- | :--- |
| 1. Pin | Runs `scripts/release.sh` to set the wheel's URL, version and SHA-256 and drop the old bottle |
| 2. Bottle | Builds a bottle on Apple Silicon macOS and Linux; `brew bottle --merge --write` adds the `bottle do` block (one `all` bottle when every platform built the same bytes) |
| 3. Upload | Uploads the wheel and bottles to the GitHub release `<tool>-<version>` |
| 4. Prove | Installs with the curl line and with `brew install --force-bottle` before anything is pushed |
| 5. Push | Commits `Formula/<tool>.rb` and `install/<tool>.sh` to `main` |
| 6. Verify | Installs the pushed formula on Apple Silicon macOS from its bottle, then tags the Rehearsal commit `v<version>` |

A merge that keeps the version publishes nothing. A run by hand (**Actions → release → Run workflow**, on any
branch) does steps 1, 2 and the merge without uploading or pushing.

> **Why bottles matter:** without a bottle, `brew install` builds the formula on the user's Mac, which needs Apple's
> Command Line Tools. With a bottle it just unpacks a prebuilt package.

### Changing a formula

Do not merge a formula change to `main` on its own: new installs would pair it with the previous release's bottle.
Release it from a branch instead, as described in Rehearsal's [release guide](https://github.com/pyradoxic/rehearsal/blob/main/documents/public/release.md)
(`tap` input for a test run, repository variable `TAP_REF` for the release).

### `scripts/release.sh` contract

The tool repositories' automation calls it as `sh scripts/release.sh <tool> <version> <path-to-wheel>`.

| File | Lines it sets |
| :--- | :--- |
| `Formula/<tool>.rb` | `url`, `version`, the source `sha256`; removes any `bottle do … end` block |
| `install/<tool>.sh` | `VERSION`, `WHEEL_SHA256` |

Each of those lines must appear exactly once. If one is missing or repeated, or the wheel's name does not match the
tool and version, the script exits 1 and changes nothing. Keep these lines in this shape when editing a formula or
installer.

### By hand (fallback)

```bash
# 1. In the tool repo: build the wheel
make dist

# 2. Here: pin it
sh scripts/release.sh rehearsal <version> ../rehearsal/dist/rehearsal-<version>-py3-none-any.whl

# 3. Upload the wheel, then push the pin
gh release create rehearsal-<version> ../rehearsal/dist/rehearsal-<version>-py3-none-any.whl \
  --repo pyradoxic/homebrew-kit --title "rehearsal v<version>" --notes "Release rehearsal v<version>"
git add Formula/rehearsal.rb install/rehearsal.sh && git commit -m "Release rehearsal v<version>" && git push
```

A hand release has no bottle, so Homebrew users then need the Command Line Tools; prefer the automated release.
