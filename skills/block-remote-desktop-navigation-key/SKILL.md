---
name: block-remote-desktop-navigation-key
description: Block Win+Tab and Ctrl+Win+Left/Right from being sent to the remote while keeping host desktop navigation working even when the remote window is focused. Use when updating this RustDesk fork or reapplying hotkey patches after upstream changes.
compatibility: Claude Code / skills-compatible agents. Windows build context with Flutter/Rust/vcpkg.
metadata:
  author: rustdesk-fork
  version: "1.0"
---

# RustDesk – Block Remote Desktop Navigation Keys

Block **Win+Tab** and **Ctrl+Win+Left/Right** from being sent to the remote while keeping host desktop navigation working even when the remote window is focused.

---

## Quick start

1) Apply the patch set (see **Patch Summary** below).
2) Regenerate Flutter bridge files if needed.
3) Rebuild using `build.sh`.

---

## Patch Summary

### Core behavior (host navigation always wins)
- `src/keyboard.rs`
  - Track Win/Ctrl state inside the rdev grab loop.
  - **Skip sending** Win+Tab / Ctrl+Win+Left/Right to the remote.
  - **Pass those keys to the OS** so host desktop switching works even when focused.

### Windows hook + FFI
- `src/platform/windows.cc`
  - Add `win_set_block_custom_hotkeys(bool)` toggle.
  - Custom hotkey matcher for Win+Tab / Ctrl+Win+Left/Right.
- `src/platform/windows.rs`
  - Bind `win_set_block_custom_hotkeys` and expose `set_block_custom_hotkeys`.
- `src/flutter_ffi.rs`
  - `host_set_block_custom_hotkeys()` forwards to platform + keyboard toggles.

### Config + UI
- `libs/hbb_common/src/config.rs`
  - Add new options `block-system-hotkeys` and `blocked-hotkeys-list`.
  - Add to `KEYS_DISPLAY_SETTINGS`.
  - Default `block-system-hotkeys` to `Y` in `UserDefaultConfig::get`.
- `flutter/lib/consts.dart`
  - Add `kOptionBlockSystemHotkeys` and `kOptionBlockedHotkeysList`.
- `flutter/lib/models/input_model.dart`
  - When enabled, ignore Win/meta and Win+Tab/Ctrl+Win+Left/Right so host sees them.
- `flutter/lib/common/widgets/setting_widgets.dart`
  - Add toggle label **“Block remote desktop navigation keys”** under Display → Other Default Options.
- `flutter/lib/common/widgets/toolbar.dart`
  - Add the same toggle to the Display dropdown (monitor icon).
- `flutter/lib/desktop/pages/remote_page.dart`
  - Sync hotkey blocking on session start (no mouse-focus gating).

### Generated bridge files
- `src/bridge_generated.rs`
- `flutter/lib/generated_bridge.dart`

Regenerate if `src/flutter_ffi.rs` changes:
```
flutter_rust_bridge_codegen --rust-input ./src/flutter_ffi.rs --dart-output ./flutter/lib/generated_bridge.dart
```

---

## References

Diff snapshots of the current patch set live in `skills/block-remote-desktop-navigation-keys/references/`.

---

## Build

### Quick build (exe only)
```
conda activate base
./build.sh
```

Output:
```
flutter/build/windows/x64/runner/Release/rustdesk.exe
```

### Portable + MSI
```
conda activate base
./build_installers.sh
```

---

## Verification checklist

- [ ] Toggle shows in **Display → Other Default Options**.
- [ ] Toggle shows in **Display toolbar dropdown**.
- [ ] Win+Tab switches host desktops even while focused in remote.
- [ ] Ctrl+Win+Left/Right switches host desktops even while focused in remote.
- [ ] Ctrl+C / Ctrl+V still work inside remote.
