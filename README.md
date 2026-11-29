# homebrew-tap

Homebrew tap for Bruno Volpato tools.

## Blitz

Blitz keeps notes, tasks and projects in your own Markdown folder. Capture an idea in the Inbox, choose ready tasks for Today and open one task with its working note in Focus.

### Quick install

```sh
curl -fsSL https://raw.githubusercontent.com/bvolpato/homebrew-tap/main/install-blitz.sh | sh
```

The [installer](install-blitz.sh) verifies the download against a pinned SHA-256 checksum, installs under `~/.local` and runs `blitz setup app`. It needs no administrator access. Run `blitz` or `~/.local/bin/blitz` to open the app.

To update, quit Blitz and run the installer again. It keeps previous releases under `~/.local/opt/blitz`.

### Homebrew

If you use [Homebrew](https://brew.sh/), run these commands.

```sh
brew install bvolpato/tap/blitz
blitz setup app
blitz
```

To update, run `brew upgrade bvolpato/tap/blitz` and reopen Blitz.

### Desktop setup

- On **macOS 26 or later** (Apple silicon or Intel), setup makes Blitz available in Applications and registers `blitz://` links. Press `⌃⌥N` for Quick Note. The public build is ad hoc signed and has no Apple notarization.
- On **Linux** (x86-64 or ARM64), setup registers a desktop icon and note links. On Debian or Ubuntu, run `sudo apt install python3-gi gir1.2-webkit2-4.1` to enable the GTK window. Without the desktop runtime, Blitz opens a browser window.
- **Without a display**, run `blitz init ~/Notes`, then `blitz today`. The short command is `bl`.

In the capture box, `Ctrl+J` inserts a line break and `Enter` saves. You can write and plan offline. If your notes folder has a Git remote, Blitz pushes changes by default.

The editor displays Markdown tables and highlights code by language. Click `</>` to edit the source. The copy button beside it copies the full Markdown.

For the optional Librarian, sign in to Claude Code, Codex or Antigravity CLI. Run `blitz harness` to check which CLI was detected. Automatic selection tries `claude`, `codex`, then `agy`. Pin one in **Settings → Librarian** to keep using it. The selected provider receives your request and the note text the agent reads.

Use a recent Codex CLI with `codex debug models --bundled` or Antigravity CLI 1.5.18 or later with ACP. If Antigravity needs a separate sign-in, copy the command from Librarian settings.

Open a note and ask the Librarian to edit it during the conversation. To ask about a screenshot, paste it in Chat or use the paperclip to choose a picture from the open note or Inbox. The model can receive a preview and the text recognized locally. Select **Text only** to keep the picture out of the model request. New pictures stay in the vault and can sync through Git.

On macOS, image questions use Apple Vision. On Linux, install Tesseract and its language data. For English on Debian or Ubuntu, run `sudo apt install tesseract-ocr tesseract-ocr-eng`. To use other installed languages, put a setting such as `ocr_languages = "por+eng"` before the first section of `~/.config/blitz/config.toml`.

Run `blitz setup app --remove` to remove the shortcut or desktop launcher. Your app and notes stay in place. The [releases](https://github.com/bvolpato/homebrew-tap/releases?q=blitz) also include standalone packages and checksums.

## Usage

```bash
brew tap bvolpato/tap
brew install promptlatch
brew install ivygrep
brew install mmdg
brew install sweetspot
```

## Managed formulae

- `blitz` - Markdown notes, tasks and a desktop app for macOS and Linux.
- `promptlatch` - Local secret-redacting LLM proxy and Python library (`bvolpato/promptlatch`)
- `ivygrep` - Semantic grep for codebases, using local lexical and vector search (`bvolpato/ivygrep`)
- `mmdg` - native Mermaid renderer in Go (`bvolpato/mermaid-go-renderer`)
- `sweetspot` - Interactive Wi-Fi spot finder and network/modem advisor TUI (`bvolpato/sweetspot`)

## Release automation

Blitz packages are published in this tap under `blitz-v*` tags. The other tools use these repositories for releases.

- `https://github.com/bvolpato/promptlatch` (Python, manual release formula update)
- `https://github.com/bvolpato/ivygrep` (Rust, GitHub Actions)
- `https://github.com/bvolpato/mermaid-go-renderer` (Go, GoReleaser)
- `https://github.com/bvolpato/sweetspot` (Go, GitHub Releases)

On each `v*` tag release, the respective CI updates the formula in this repository.
