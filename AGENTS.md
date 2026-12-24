# AGENTS.md — ASTR ContextLab Engineering Rules

1. **Pure 7-bit ASCII Source (UTF-8 without BOM):** Never write literal non-ASCII characters (`ğ, ş, ı, ö, ü, ç, —, •`) directly in `contextlab.ps1`. Encode UI strings via `Unesc("\uXXXX")` so Windows PowerShell 5.1 runs cleanly via `irm | iex`.
2. **No Variable Interpolation in `Unesc()` / `U()`:** Never put `$var` inside `Unesc("...")` because `[Regex]::Unescape()` throws on Windows file paths containing `\`. Concatenate variables outside `Unesc()`.
3. **PowerShell 5.1 Compatibility:** Avoid PS 7-only operators (`??`, `?:`, `&&`, `||`). Wrap `-replace` expressions inside hashtable literals in parentheses: `Key = ($val -replace 'a','b')`.
4. **Non-Destructive Operations Only:** Never delete user/system Registry keys owned by Windows or installed apps. Always use reversible mechanisms (`LegacyDisable`, `Shell Extensions\Blocked`, `Extended`, `ShellNew_ASTR_Disabled`, `SendTo_Disabled`) and record an Undo entry.
5. **Pre-Release Verification Checklist:** Before any commit to `contextlab.ps1`, verify:
   - `# VERSION:` header updated
   - 0 non-ASCII bytes and no UTF-8 BOM
   - Valid XAML XML and 100% `$names` ↔ XAML `Name`/`x:Name` parity
   - 100% TR ↔ EN `$script:Dict` key parity
   - Balanced `{}` brace depth outside here-strings
6. **Documentation Sync:** Update `PROJECT_CONTEXT.md` and `CHANGELOG.md` after every significant change.
