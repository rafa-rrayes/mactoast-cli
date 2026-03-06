# mactoast

Beautiful toast notifications for macOS. A standalone CLI tool -- no dependencies, no runtime.

| Success | Error | Warning | Info |
|---------|-------|---------|------|
| ![Success](screenshots/success_toast.png) | ![Error](screenshots/error_toast.png) | ![Warning](screenshots/warning_toast.png) | ![Info](screenshots/info_toast.png) |

## Installation

```bash
git clone https://github.com/rafa-rrayes/mactoast-cli.git
cd mactoast-cli
make install
```

This builds the app bundle and installs `mactoast` to `/usr/local/bin`.

To uninstall:

```bash
make uninstall
```

## Quick Start

```bash
# Basic toast
mactoast "Hello World"

# Preset styles with icons and sounds
mactoast "Build passed" --style success
mactoast "Deploy failed" --style error
mactoast "Check config" --style warning
mactoast "New update" --style info

# Title + message
mactoast "Pipeline failed on main" --style error --title "CI/CD"

# Pipe from other commands
echo "Backup complete" | mactoast --style success
git log --oneline -1 | mactoast --title "Latest Commit"
```

## Options

| Flag | Description | Default |
|------|-------------|---------|
| `--style <name>` | Preset style: `success`, `error`, `warning`, `info` | none |
| `--title <text>` | Bold title above the message | none |
| `--icon <name>` | SF Symbol name | none |
| `--sound <name>` | Bundled sound name or file path | none |
| `--bg <hex>` | Background color (`#RRGGBB` or `#RRGGBBAA`) | dark gray |
| `--text-color <hex>` | Text color | white |
| `--font-size <pt>` | Font size in points | 14 |
| `--corner-radius <pt>` | Corner radius | 16 |
| `--width <pt>` | Fixed width (disables auto-sizing) | auto |
| `--height <pt>` | Fixed height (disables auto-sizing) | auto |
| `--min-width <pt>` | Minimum width for auto-sizing | 100 |
| `--max-width <pt>` | Maximum width for auto-sizing | 400 |
| `--position <pos>` | `top-right`, `top-left`, `bottom-right`, `bottom-left`, `center` | bottom-right |
| `--x <pt>` | Exact X coordinate | none |
| `--y <pt>` | Exact Y coordinate | none |
| `--window-level <level>` | `normal`, `floating`, `status`, `modal`, `max` | max |
| `--display-duration <sec>` | Display time | 2.5 |
| `--fade-in-duration <sec>` | Fade in time | 0.2 |
| `--fade-out-duration <sec>` | Fade out time | 0.2 |
| `--no-click-to-dismiss` | Disable click-to-dismiss | enabled |
| `-h`, `--help` | Show help | |
| `-v`, `--version` | Show version | |

## Examples

```bash
# Custom appearance
mactoast "Custom" --bg "#FF6B35" --text-color "#FFFFFF" --icon flame.fill

# Fixed size
mactoast "Fixed size toast" --width 300 --height 80

# Positioning
mactoast "Top right" --position top-right
mactoast "Exact spot" --x 100 --y 500

# Long display with sound
mactoast "Important!" --display-duration 10 --sound beep1

# Use in scripts
if make build; then
    mactoast "Build succeeded" --style success
else
    mactoast "Build failed" --style error
fi
```

## Bundled Sounds

| Category | Sounds |
|----------|--------|
| Beep | `beep1`, `beep2`, `beep3`, `beep4`, `beep5` |
| Confirmation | `confirmation1`, `confirmation2`, `confirmation3`, `confirmation4`, `confirmation5` |
| Pop | `pop1`, `pop2`, `pop3` |
| Sci-fi | `scifi1`, `scifi2`, `scifi3` |

## Style Presets

| Style | Background | Text | Icon | Sound |
|-------|-----------|------|------|-------|
| `success` | Green | Black | checkmark.circle.fill | confirmation1 |
| `error` | Red | White | xmark.circle.fill | beep1 |
| `warning` | Orange | Black | exclamationmark.triangle.fill | beep1 |
| `info` | Blue | White | info.circle.fill | confirmation2 |

Style flags can be overridden individually:

```bash
mactoast "Custom success" --style success --bg "#00FF00" --sound pop1
```

## Icons

mactoast uses [SF Symbols](https://developer.apple.com/sf-symbols/) -- thousands of icons built into macOS. Browse them with Apple's SF Symbols app or at the link above.

Common icons:

```
checkmark.circle.fill    xmark.circle.fill       exclamationmark.triangle.fill
info.circle.fill         bell.fill               gear
arrow.down.circle.fill   paperplane.fill         star.fill
flame.fill               bolt.fill               heart.fill
```

## Requirements

- macOS 13.0+

## License

MIT
