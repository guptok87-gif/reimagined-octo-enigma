# reimagined-octo-enigma

## Issue #1 — VSCode `editor.cursorSurroundingLines` ignores default value of `0`

### Problem

When using Visual Studio Code (including fresh portable mode installations on Windows), the editor scrolls **5 lines** above and below the cursor even when the setting `editor.cursorSurroundingLines` displays `0` in the Settings UI and has not been explicitly configured by the user.

This means the effective default for `editor.cursorSurroundingLines` is **5**, not `0` as documented and shown in the UI.

Reproduction steps:
1. Extract a fresh `VSCode-win32-x64-*.zip` into a new folder.
2. Add an empty `data/` directory (portable mode).
3. Open any text file and observe cursor scrolling — it scrolls 5 lines before the cursor reaches the top or bottom of the viewport.
4. Open **Settings** and search for `cursorSurroundingLines` — it shows `0`.

### Root Cause

The default value registered in the VSCode configuration schema for `editor.cursorSurroundingLines` is `0`, but the implementation applies a hardcoded fallback of `5` when the value resolves to `0`, causing the discrepancy between the displayed setting and actual behaviour.

### Fix

The default value of `editor.cursorSurroundingLines` in the editor configuration should be set to `0` with no hidden fallback, so that a value of `0` means "no padding" as documented.

### Workaround

Until a fix is released, users can explicitly set the value to `0` in their `settings.json`:

```json
{
  "editor.cursorSurroundingLines": 0
}
```

This overrides the implicit fallback and disables the scroll padding around the cursor.