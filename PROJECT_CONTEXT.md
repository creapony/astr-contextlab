# PROJECT_CONTEXT.md — ASTR ContextLab

## 1. Project Name & Purpose
- **Name:** ASTR ContextLab
- **Repository:** `https://github.com/creapony/astr-contextlab`
- **Author:** Ahmet Seval
- **Purpose:** Non-destructive Windows 10/11 right-click context menu & shell extension manager that speeds up Explorer, isolates crashing 3rd-party COM DLLs, cleans broken entries, manages `SendTo`/`ShellNew`/Win11 menu style, and provides full atomic rollback.

## 2. Technology Stack
- **Runtime:** Windows PowerShell 5.1+ & PowerShell 7.x
- **UI Framework:** WPF (XAML) + System.Windows.Forms (file/save dialogs & fallback message box)
- **Native Interop (Inline C#):** `shlwapi.dll` (`SHLoadIndirectString`) and `dwmapi.dll` (`DwmSetWindowAttribute` for dark title bar)
- **Registry Engine:** Direct .NET `[Microsoft.Win32.Registry]` (`OpenSubKey` / `GetSubKeyNames` / `GetValue`) running inside a background Runspace
- **Publisher Detection:** Fast PE metadata via `[System.Diagnostics.FileVersionInfo]::GetVersionInfo()` + on-demand cryptographic `Get-AuthenticodeSignature`
- **Persistence:** UTF-8 (no BOM) JSON files under `%APPDATA%\ASTR_ContextLab\`

## 3. Architecture & Directory Structure
Single-file portable script architecture designed for both local execution and memory-only `irm | iex` delivery:
```text
astr-contextlab/
├── contextlab.ps1        # Complete standalone application (UI + Engine + Undo + Presets + Updater)
├── README.md             # User & one-liner documentation (TR/EN)
├── PROJECT_CONTEXT.md    # Persistent engineering memory
├── CHANGELOG.md          # Release history
├── AGENTS.md             # Repository guidelines for AI coding agents
├── LICENSE               # MIT License
└── .gitignore            # Local/runtime ignore rules
```

Runtime user data (never committed):
- `%APPDATA%\ASTR_ContextLab\undo_log.json` — Atomic rollback stack across all tabs
- `%APPDATA%\ASTR_ContextLab\startup_trace.log` — Silent 9-stage startup trace
- `%APPDATA%\ASTR_ContextLab\crash.log` — Unhandled exception + InnerException chain (also copied to Desktop on crash)
- `%APPDATA%\ASTR_ContextLab\SendTo_Disabled\` — Reversible disabled SendTo items

## 4. Important Dependencies
- Zero external modules or third-party binaries.
- Built-in Windows assemblies: `PresentationFramework`, `PresentationCore`, `WindowsBase`, `System.Windows.Forms`.
- Optional: `wt.exe` (Windows Terminal) for the Terminal preset; gracefully falls back to `powershell.exe`.

## 5. Completed Features (v3.1)
- Pure 7-bit ASCII source (UTF-8 without BOM) with `Unesc()`/`U()` runtime Unicode decoding for PS 5.1 safety under `irm | iex`.
- 3-layer fast .NET Registry scanner: `shell` (static), `shellex` (COM), `MSIX` (`PackagedCom` with empty-DLL filter).
- `DelegateExecute`, `SettingsURI`, `ExplorerCommandHandler`, `PATH` (`WindowsPowerShell\v1.0`), and `{GUID}` friendly-name resolution.
- Simple Mode (default) / Expert Mode toggle, 5 KPI cards, live filter count, clearable search, extension scanner (`.ext`), and dark-theme DataGrid selection style.
- Live "What Does It Do?" guidance card, Safety badges (`Safe` / `Caution` / `System Critical`), confirmation shield for critical system entries, and double-click detail/action modal.
- One-click Quick Clean (broken ghost entries -> 3rd-party shortcut) and 3rd-party COM Freeze Isolation Test.
- Non-destructive disabling (`LegacyDisable` for `shell`, `Shell Extensions\Blocked` for `shellex`/`MSIX`) and `Shift`-only (`Extended`) toggle.
- Safe Explorer restart preserving open File Explorer folder windows; persistent bottom-bar `Refresh Desktop` button across all tabs.
- Cascading `"ASTR Tools >"` submenu (`SubCommands`) + protected `Take Ownership` (Shift-only + system path guard), `SHA256`, `Terminal`, `Copy Path`.
- Human-readable `SendTo` manager + 2-level `ShellNew` manager (direct + `ProgID` subkey).
- Custom right-click builder with auto-arguments, 4 one-click templates, and live menu preview.
- Full-scope atomic JSON Undo Stack (covering menu items, presets, Classic/Modern style, SendTo, ShellNew, custom entries) + JSON Profile Export/Import.
- Global crash shield (`try/catch` + `DispatcherUnhandledException`) and async GitHub version checker (`# VERSION:` header, 4s timeout, first 512 bytes).

## 6. Pending Tasks / Next Development Steps (v4 Roadmap)
- Dynamic `AppxManifest.xml` (`windows.fileExplorerContextMenus`) scanner to replace hardcoded MSIX package name filter.
- Drag-and-drop file/folder analyzer strip on Tab 1 + drag-and-drop `.exe`/`.lnk` into Tab 3.
- Inline editor (rename, icon picker, `Position: Top/Bottom`) with Undo support.
- Additional system sub-menus: `OpenWith` (`Birlikte Aç`) and `Win+X` manager.
- Additional presets: `.exe` Windows Firewall Block/Unblock, Copy Folder Listing, Toggle Hidden/Extensions.
- Dry-Run preview toggle and optional migration path to compiled C# (.NET 8) WPF EXE (enabling Win11 Tier-1 Sparse MSIX `IExplorerCommand`).

## 7. Known Issues & Limitations
- Windows 11 Tier-1 modern context menu does not accept classic Registry entries; Registry-added shortcuts appear in Classic Menu or under "Show more options" (`Shift+F10`).
- `HKLM` static `shell` keys and `ShellNew` renames require Administrator privileges; `TrustedInstaller`-protected system keys safely report Access Denied without crashing.
- `PackagedCom` MSIX scan currently filters a curated list of common shell packages (scheduled for dynamic `AppxManifest.xml` scanning in v4).

## 8. Security Considerations
- Never deletes Registry keys owned by Windows or 3rd-party apps; only toggles reversible flags (`LegacyDisable`, `Blocked`, `Extended`, `ShellNew_ASTR_Disabled`).
- `Take Ownership` preset enforces `Extended` (Shift+Right-Click) and blocks critical roots (`C:\`, `C:\Windows`, `C:\Program Files`, `C:\ProgramData`, `C:\Users\Default`).
- No telemetry or unauthorized network calls; only a 512-byte read-only version header check to `raw.githubusercontent.com/creapony/astr-contextlab/main/contextlab.ps1`.

## 9. Design Decisions
- **Pure 7-bit ASCII source:** Eliminates PowerShell 5.1 UTF-8 without BOM mojibake/quote-truncation bugs during `irm | iex`.
- **No interpolated variables inside `Unesc()`/`U()`:** Prevents `Regex.Unescape` from throwing on Windows file paths containing backslashes.
- **Aligned brand language with ASTR WinUtil:** Shared vertical sidebar, Turkish crescent-star badge, 4 themes (`Turkey`, `Dark`, `Light`, `Auto`), TR/EN toggle, zoom controls, and bottom live log.

## 10. Current Version & Last Verified Test Results
- **Current Version:** `3.1` (`contextlab.ps1`)
- **Static Verification:** Passed (170,206 bytes, 0 non-ASCII bytes, no BOM, valid XAML XML, 142 WPF controls bound, 115 TR/EN keys paired, balanced braces = 0).
- **Runtime Verification:** User confirmed v3.1 (`ASTR-ContextLab-v3.1-Diag.ps1`) launched and ran cleanly on Windows 11 on 2026-12-24; production `contextlab.ps1` preserves identical core code with quiet trace output and GitHub update check added (pending final `irm | iex` test after GitHub push).
