---
name: kaplinsky-wiki-frameworks
description: Pick a toolkit for a CLI, TUI, GUI or Web app.
---

# CLI / TUI / GUI / Web frameworks

Verified 2026-12-18 (CLI/TUI), 2026-12-19 (GUI/Web). Re-verify the latest
version and API online before writing code.

## CLI

- Python: Typer → type hints, Rich help, official agent skill,
  fastest-growing (2026 surveys); `github.com/fastapi/typer`. Click →
  decorator-based, Typer builds on it; Flask CLI;
  `github.com/pallets/click`. argparse → stdlib, a few flags, no rich
  help.
- Rust: clap → derive-based, typed; uv, ripgrep; `github.com/clap-rs/clap`.
- Go: Cobra → subcommands, flags, completions; kubectl, gh, Hugo,
  docker-cli; `github.com/spf13/cobra`. urfave/cli → lighter;
  `github.com/urfave/cli`.
- Node: oclif → plugin/generator oriented; Heroku CLI, Salesforce CLIs;
  `github.com/oclif/core`. commander → minimal, mature;
  `github.com/tj/commander.js`.
- Java: picocli → annotations, GraalVM native-image;
  `github.com/remkop/picocli`.
- Swift: Swift Argument Parser → official for Apple platforms;
  `github.com/apple/swift-argument-parser`.
- C++: CLI11 → header-only; `github.com/CLIUtils/CLI11`.

## TUI

- Python: Textual → widgets, CSS, async, browser; easiest modern TUI,
  `textual demo` built in; posting; `github.com/Textualize/textual`.
  Urwid → classic, older API; `github.com/urwid/urwid`. rich.live →
  progress/spinners, not full TUIs; `github.com/Textualize/rich`.
- Go: Bubble Tea → Elm architecture, pair with lipgloss + bubbles;
  gh-dash, glow; `github.com/charmbracelet/bubbletea`. tview →
  widget-based, faster start; k9s; `github.com/rivo/tview`.
- Rust: Ratatui → immediate mode over crossterm; yazi, gitui;
  `github.com/ratatui/ratatui`.
- Node: Ink → React components in the terminal; Prisma CLI;
  `github.com/vadimdemedes/ink`.
- C++: FTXUI → active, MIT; `github.com/ArthurSonzogni/FTXUI`.
  FINAL CUT → widget toolkit, classic text UIs;
  `github.com/gansm/finalcut`.
- C#: Terminal.Gui → cross-platform .NET toolkit;
  `github.com/tui-cs/Terminal.Gui`.
- TypeScript: OpenTUI → from anomalyco (Rune), component-driven;
  `github.com/anomalyco/opentui`.
- Haskell: brick → declarative, the Haskell standard;
  `github.com/jtdaugherty/brick`.
- C: ncurses → lowest level, only when no better runtime exists;
  `gnu.org/software/ncurses`.

## GUI

- Qt → C++/QML, cross-platform desktop; Qt Design Studio examples + Qt
  gallery; qt.io; native cross-platform GUI.
- GPUI (Zed) → Rust, GPU, macOS/Windows/Linux/FreeBSD/web; gpui.rs/docs +
  cargo examples; Rust-native GUI (powers Zed, Delta); pre-1.0, API
  breaks.
- Rune (anomalyco) → Rust, GPU, macOS/Windows/Linux/iOS/Android/web;
  github.com/anomalyco/rune/examples (headless PNG render); Rust-native
  GUI, young.

## Web

- Gradio → Python gr.Interface/Blocks, built-in themes; gradio.app; ML/AI
  model demos, quick WebUI in Python.
