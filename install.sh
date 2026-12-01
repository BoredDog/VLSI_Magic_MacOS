#!/bin/bash
# Magic VLSI "easy mode" installer for macOS (Apple Silicon and Intel).
# Run it with:   bash install.sh
# Safe to run again (it rebuilds Magic each time, ~5 min).
set -euo pipefail

MAGIC_VERSION="8.3.709"                  # pinned so everyone gets the same Magic
PREFIX="$HOME/.local/magic"              # Magic goes here; no sudo needed
HERE="$(cd "$(dirname "$0")" && pwd)"
SHARE="$PREFIX/share/magic-easy"
# Stop Homebrew from deleting packages it thinks are unused while we install.
export HOMEBREW_NO_AUTOREMOVE=1 HOMEBREW_NO_INSTALL_CLEANUP=1

say()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
die()  { printf '\n\033[1;31mERROR: %s\033[0m\n' "$*" >&2; exit 1; }

[ "$(uname)" = "Darwin" ] || die "This installer is for macOS only."
trap 'die "A step failed (see the lines just above). Send them to whoever sent you this."' ERR

say "1/6  Checking Apple's command line tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install || true
  die "Apple's command line tools are installing in a pop-up window. When that finishes, run: bash install.sh"
fi

say "2/6  Checking Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
fi
command -v brew >/dev/null 2>&1 || die "Homebrew is not installed. Install it from https://brew.sh (one command), then run: bash install.sh"

[ -f "$HERE/SCN6M_DEEP.09.tech27" ] || die "SCN6M_DEEP.09.tech27 is missing from this folder."

git --version >/dev/null 2>&1 \
  || die "git doesn't work. If it mentions a license, run: sudo xcodebuild -license accept   then run: bash install.sh"

# Homebrew's "Next steps" put brew on the PATH for new Terminal windows. Do it if they were skipped,
# otherwise ngspice is "command not found" later.
grep -qs "brew shellenv" "$HOME/.zprofile" || echo "eval \"\$($(command -v brew) shellenv)\"" >> "$HOME/.zprofile"

say "3/6  Installing ngspice and XQuartz"
brew install gnu-sed ngspice
if [ ! -d /Applications/Utilities/XQuartz.app ]; then
  say "Installing XQuartz (the window system Magic draws in). It may ask for your Mac password."
  brew install --cask xquartz
fi
# Macs have no middle mouse button. This makes Option+click = middle, Cmd+click = right.
defaults write org.xquartz.X11 enable_fake_buttons -bool true
# Let Cmd+key reach Magic (Cmd+D, Cmd+Z, Cmd+S, Cmd+Q...) instead of XQuartz's own menus.
defaults write org.xquartz.X11 enable_key_equivalents -bool false

say "4/6  Building Tcl/Tk and Magic $MAGIC_VERSION (takes 5-10 minutes)"
# Magic draws with X11, so it needs an X11 Tk. Homebrew's tcl-tk is the native-Mac kind and Magic's
# window never opens with it, so we build Tcl/Tk 8.6 for X11 into Magic's own folder.
# X11, cairo and OpenGL all come from XQuartz (/opt/X11), so nothing mixes with Homebrew's copies.
BUILD="$(mktemp -d)"
JOBS="$(sysctl -n hw.ncpu)"
X11="--x-includes=/opt/X11/include --x-libraries=/opt/X11/lib"
TCLTK=8.6.16
for pkg in "tcl 91cb8fa61771c63c262efb553059b7c7ad6757afa5857af6265e4b0bdc2a14a5" \
           "tk be9f94d3575d4b3099d84bc3c10de8994df2d7aa405208173c709cc404a7e5fe"; do
  set -- $pkg
  curl -fsSL -o "$BUILD/$1.tar.gz" "https://downloads.sourceforge.net/project/tcl/Tcl/$TCLTK/$1$TCLTK-src.tar.gz" \
    || die "Could not download $1. Check your internet and run: bash install.sh"
  echo "$2  $BUILD/$1.tar.gz" | shasum -a 256 -c --quiet - || die "The $1 download is corrupted. Run: bash install.sh"
  tar -xzf "$BUILD/$1.tar.gz" -C "$BUILD"
done
(cd "$BUILD/tcl$TCLTK/unix" && ./configure --prefix="$PREFIX" && make -j"$JOBS" && make install) \
  > "$BUILD/tcl.log" 2>&1 || die "Building Tcl failed. See $BUILD/tcl.log"
(cd "$BUILD/tk$TCLTK/unix" && ./configure --prefix="$PREFIX" --with-tcl="$PREFIX/lib" --with-x $X11 \
  && make -j"$JOBS" && make install) > "$BUILD/tk.log" 2>&1 || die "Building Tk failed. See $BUILD/tk.log"

git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$MAGIC_VERSION" https://github.com/RTimothyEdwards/magic.git "$BUILD/magic" \
  || die "Could not download Magic. Check your internet and run: bash install.sh"
(cd "$BUILD/magic" && ./configure --prefix="$PREFIX" --with-tcl="$PREFIX/lib" --with-tk="$PREFIX/lib" $X11 \
  CFLAGS="-O2 -Wno-error=implicit-function-declaration" && make -j"$JOBS" && make install) \
  > "$BUILD/magic.log" 2>&1 || die "Building Magic failed. See $BUILD/magic.log"
otool -L "$PREFIX/lib/libtk8.6.dylib" | grep -q libX11 || die "Tk was built without X11. See $BUILD/tk.log"
cd "$HERE"

say "5/6  Setting up easy mode"
mkdir -p "$SHARE" "$HOME/magic-work"
# Course tech file goes in Magic's own tech folder, so it loads from any folder.
cp "$HERE/SCN6M_DEEP.09.tech27" "$PREFIX/lib/magic/sys/"
cp "$HERE/CHEATSHEET.txt" "$SHARE/CHEATSHEET.txt"
cp "$HERE/uninstall.sh" "$SHARE/uninstall.sh"
# Ready-made ngspice test for the README walkthrough (never overwrite their copy).
[ -f "$HOME/magic-work/inverter_test.cir" ] || cp "$HERE/examples/inverter_test.cir" "$HOME/magic-work/"
# Keep any .magicrc the person already had, including an edited copy of ours.
if [ -f "$HOME/.magicrc" ] && ! cmp -s "$HERE/magicrc" "$HOME/.magicrc"; then
  if grep -q "magic-easy" "$HOME/.magicrc"; then BAK="$HOME/.magicrc.bak"; else BAK="$HOME/.magicrc.before-magic-easy"; fi
  cp "$HOME/.magicrc" "$BAK"
  echo "Your old ~/.magicrc was saved as $BAK"
fi
cp "$HERE/magicrc" "$HOME/.magicrc"

# Magic.app in the user's Applications folder (Launchpad, Spotlight, Finder). It starts Magic
# directly, with no Terminal window. LSUIElement keeps a non-Cocoa app from "not responding" in the Dock.
APP="$HOME/Applications/Magic.app"
mkdir -p "$APP/Contents/MacOS"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Magic</string>
  <key>CFBundleDisplayName</key><string>Magic</string>
  <key>CFBundleIdentifier</key><string>local.magic-easy</string>
  <key>CFBundleExecutable</key><string>Magic</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>$MAGIC_VERSION</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
EOF
cat > "$APP/Contents/MacOS/Magic" <<EOF
#!/bin/bash
# Starts Magic (installed by magic-easy). Your files are saved in ~/magic-work.
[ -n "\$DISPLAY" ] || export DISPLAY="\$(launchctl getenv DISPLAY)"
mkdir -p "\$HOME/magic-work" && cd "\$HOME/magic-work"
exec "$PREFIX/bin/magic" -d X11 "\$@"
EOF
chmod +x "$APP/Contents/MacOS/Magic"
rm -f "$HOME/Desktop/Magic.command" "$HOME/Magic.command"   # launchers from older versions of this installer

# Put magic on the PATH for Terminal use.
LINE="export PATH=\"$PREFIX/bin:\$PATH\""
grep -qsF "$LINE" "$HOME/.zshrc" || printf '\n# Magic VLSI (magic-easy)\n%s\n' "$LINE" >> "$HOME/.zshrc"

say "6/6  Checking the install"
CHECK="$BUILD/check.tcl"
printf 'puts "CHECK tech=[tech name]"\ncif ostyle\nquit -noprompt\n' > "$CHECK"
OUT="$(cd "$HOME" && "$PREFIX/bin/magic" -dnull -noconsole "$CHECK" 2>&1 || true)"
echo "$OUT"
echo "$OUT" | grep -q "Magic ${MAGIC_VERSION%.*} revision ${MAGIC_VERSION##*.}" || die "Magic did not start (see output above)."
# Built-in scmos is also called "scmos"; the lambda=0.09 style proves the course file loaded.
echo "$OUT" | grep -q "CHECK tech=scmos" && echo "$OUT" | grep -q 'style is "lambda=0.09' || die "Magic started but the course tech file did not load (see output above)."
rm -rf "$BUILD"

say "Done! Magic $MAGIC_VERSION is installed."
cat <<EOF
  Start it:   open "Magic" from Launchpad, Spotlight (cmd+space, type Magic)
              or Finder > Applications. From Terminal:  open ~/Applications/Magic.app
  Help:       press h inside the layout window, or read
              $SHARE/CHEATSHEET.txt
  Netlist:    type  spiceout  in the Magic console -> <cell>.spice ready for ngspice
  Uninstall:  bash $SHARE/uninstall.sh
  First time with XQuartz on this Mac? Log out of your Mac and back in once
  before starting Magic, or the layout window won't open.
EOF
exit 0
