# Changelog

All notable changes to mactoast will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-03-06

Complete rewrite: mactoast is now a standalone macOS CLI tool. The Python library has been removed.

### Added
- **Standalone CLI**: `mactoast "message"` works directly from the terminal -- no Python required
- **Auto-sizing**: Toast dimensions are calculated automatically based on content (default behavior)
- **Title support**: `--title` flag adds a bold title line above the message
- **Style presets**: `--style success|error|warning|info` applies colors, icon, and sound in one flag
- **Stdin support**: Pipe messages via `echo "msg" | mactoast`
- **Help and version**: `--help` and `--version` flags
- **Min/max width constraints**: `--min-width` and `--max-width` for auto-sizing bounds
- **Makefile build system**: `make build`, `make install`, `make uninstall`

### Changed
- **Architecture**: Removed Python layer entirely; all logic now in Swift
- **Width/height optional**: `nil` by default (auto-size); explicit values disable auto-sizing
- **Binary name**: `mactoast` (was `ToastHUD`)
- **Source layout**: `Sources/` directory (was `ToastHUD/`)

### Removed
- Python package (`src/mactoast/`)
- PyPI publishing workflow
- Python examples
- `pyproject.toml`, `uv.lock`, `.python-version`
- `DOCS.md` (replaced by README)

## [0.1.1] - 2025-12-14

### Added
- Comprehensive parameter validation
- Validation test suite

## [0.1.0] - 2025-12-14

### Added
- Icon support (SF Symbols)
- Click to dismiss
- Auto-size feature (Python-side)
- Sound effects (16 bundled sounds)

### Changed
- Architecture: Python handles calculations, Swift renders

## [0.0.3] - Earlier Release

- Customizable toast notifications
- Multiple positioning options
- Non-blocking mode
- Preset styles

## [0.0.1] - First Release

- Initial release
