# Changelog

All notable changes to **ASTR ContextLab** are documented in this file.

## [3.1] - 2026-12-24
### Added
- Global crash armor (`try/catch` + `WPF DispatcherUnhandledException`) logging full `InnerException` chains to `%APPDATA%\ASTR_ContextLab\crash.log` (and Desktop on crash).
- Silent 9-stage startup telemetry (`startup_trace.log`) and 142-control `FindName` integrity check.
- Async non-blocking GitHub update checker (`# VERSION:` check on `creapony/astr-contextlab`, 4s timeout, 512-byte header read).
- Persistent bottom-bar `Refresh Desktop` (`Masaüstünü Yenile`) button accessible from every tab.
- 2-level `ShellNew` discovery (direct `.ext\ShellNew` + `ProgID` subkey such as `.zip\CompressedFolder\ShellNew`).
- Double-click detail & quick-action modal, dark-theme `DataGridCell` selection styling, live filtered counter (`Gösterilen: X / Y`), and one-click search clear (`X`).

### Fixed
- Filtered out empty `DllPath` MSIX entries (e.g., `Microsoft.PowerToys.SparseApp`).
- Completed 100% TR/EN localization and Turkish Unicode escaping across all tabs, context menu items, templates, and guidance descriptions.
- Prevented variable interpolation inside `Unesc()`/`U()` calls to avoid `Regex.Unescape` crashes on backslash paths.

## [3.0] - 2026-12-24
### Added
- Simple Mode (default) / Expert Mode toggle.
- Live "What Does It Do?" guidance card, Safety badges (`Safe` / `Caution` / `System Critical`), and critical-item confirmation shield.
- Human-readable `{GUID}` and `SendTo` name resolver (`.DeskLink`, `.MAPIMail`, `.ZFSendToTarget`).
- `DelegateExecute`, `SettingsURI`, and `PATH` (`WindowsPowerShell\v1.0`) resolution to stop misclassifying native Windows entries as 3rd-party.
- Full-scope Undo Stack covering `SendTo`, `ShellNew`, Classic/Modern menu, and Presets.
- Custom shortcut tab redesign with auto-arguments, 4 one-click templates, and live preview.

## [2.0] - 2026-12-24
### Added
- Direct .NET `[Microsoft.Win32.Registry]` scanning engine + `FileVersionInfo` publisher detection (<100 ms scan).
- Broken entry hunter (`Dosya Yok`), 3rd-party COM Isolation, batch enable/disable, Shift-only (`Extended`) toggle, and on-demand Authenticode verification.
- Cascading `"ASTR Tools >"` submenu, `SendTo` / `ShellNew` manager, extension scanner (`.ext`), and JSON profile export/import.

## [1.0] - 2026-12-24
### Added
- Initial PowerShell WPF release aligned with ASTR WinUtil visual language.
- 3-layer scanning (`shell`, `shellex`, `MSIX`), non-destructive disabling (`LegacyDisable` / `Blocked`), safe Explorer restart, presets, custom entry builder, and JSON Undo log.
