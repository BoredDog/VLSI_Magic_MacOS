#!/bin/bash
# Removes what magic-easy installed. Leaves your designs in ~/magic-work alone,
# and leaves Homebrew packages and XQuartz installed (other apps may use them).
set -eu
rm -rf "$HOME/.local/magic"
rm -rf "$HOME/Applications/Magic.app"
rm -f "$HOME/Desktop/Magic.command" "$HOME/Magic.command"
defaults delete org.xquartz.X11 enable_fake_buttons 2>/dev/null || true
defaults delete org.xquartz.X11 enable_key_equivalents 2>/dev/null || true
if grep -qs "magic-easy" "$HOME/.magicrc"; then
  if [ -f "$HOME/.magicrc.before-magic-easy" ]; then
    mv "$HOME/.magicrc.before-magic-easy" "$HOME/.magicrc"
  else
    rm -f "$HOME/.magicrc"
  fi
fi
# Drop the PATH lines install.sh added to ~/.zshrc.
[ -f "$HOME/.zshrc" ] && sed -i '' '/# Magic VLSI (magic-easy)/{N;d;}' "$HOME/.zshrc"
echo "Magic easy mode removed. Your designs in ~/magic-work were kept."
