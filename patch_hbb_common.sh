#!/usr/bin/env bash
set -euo pipefail

FILE="libs/hbb_common/src/config.rs"

if ! grep -q "OPTION_BLOCK_SYSTEM_HOTKEYS" "$FILE"; then
  perl -0pi -e 's/(pub const OPTION_KEEP_SCREEN_ON: &str = "keep-screen-on";)/$1\n\n    \/\/ Blocked hotkeys configuration (prevents system hotkeys from being passed to remote)\n    pub const OPTION_BLOCK_SYSTEM_HOTKEYS: &str = "block-system-hotkeys";\n    pub const OPTION_BLOCKED_HOTKEYS_LIST: &str = "blocked-hotkeys-list";/s' "$FILE"
fi

if ! grep -q "OPTION_BLOCK_SYSTEM_HOTKEYS," "$FILE"; then
  perl -0pi -e 's/(OPTION_TRACKPAD_SPEED,\n    \];)/OPTION_TRACKPAD_SPEED,\n        OPTION_BLOCK_SYSTEM_HOTKEYS,\n        OPTION_BLOCKED_HOTKEYS_LIST,\n    ];/s' "$FILE"
fi

if ! grep -q "OPTION_BLOCK_SYSTEM_HOTKEYS =>" "$FILE"; then
  perl -0pi -e 's/(keys::OPTION_TRACKPAD_SPEED => self.get_num_string\(key, 100, 10, 1000\),)/$1\n            keys::OPTION_BLOCK_SYSTEM_HOTKEYS => self.get_string(key, "Y", vec!["N"]),/s' "$FILE"
fi
