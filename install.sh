#!/usr/bin/env bash
# Set up a fresh Arch install to match this desktop. Read docs/install.md first.
# Usage: ./install.sh <step>...   run these steps in the order given
# Every step is safe to run again. The steps run in three phases, because the
# theme installer needs a running Plasma session and kde needs Plasma stopped.
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"
STEPS=(check packages stow system fonts wallpaper theme plasma boot kde apps)

THEME_REPO=https://github.com/lestercorderomurillo/macos-tahoe-liquid-kde
THEME_TAG=v0.61.8
# The installer's GUI choices, passed to its unattended backend (see docs/install.md)
THEME_CHOICES='{"appearance":"dark","icons":"regular","color":"blue","wallpaper":"golden","launcher":"golden","panel":true,"dock":true,"reset_layout":true,"acrylic_glass":true,"rounded_corners":true,"shadows":"medium","fonts":true,"firefox":false,"window_controls":"glassy","files":"dolphin","nautilus_bookmarks":false,"plymouth":true,"oled_care":false}'
PCC_REPO=https://github.com/cesarconte/plasma-control-center
PCC_COMMIT=3f48fc3  # the upstream commit this setup was built and tested on
WALLPAPER_URL=https://media.512pixels.net/downloads/macos-wallpapers-6k/27-Golden-Gate-Dark.png
SF_PRO_URL=https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg
VSCODE_EXTENSIONS=(subframe7536.custom-ui-style miguelsolorio.symbols beardedbear.beardedtheme
  editorconfig.editorconfig codezombiech.gitignore yzhang.markdown-all-in-one
  sonarsource.sonarlint-vscode)

say() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
pause() { read -rp "    $* Press Enter when done. "; }

step_packages() {
  say "Packages from the Arch repos"
  sudo pacman -Syu --needed - < "$DOT/packages/pacman.txt"

  if ! command -v paru >/dev/null; then
    say "Build paru (AUR helper)"
    local tmp; tmp=$(mktemp -d)
    git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
    (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
    rm -rf "$tmp"
  fi

  say "Packages from the AUR"
  paru -S --needed - < "$DOT/packages/aur.txt"
}

step_stow() {
  say "Link dotfiles into \$HOME"
  mkdir -p ~/.agents ~/.claude ~/.codex ~/.gemini/config ~/.config/opencode ~/.config/systemd/user ~/.local/bin ~/.local/share/icons
  (cd "$DOT" && stow --no-folding zsh git mise opencode ssh agents claude codex antigravity alacritty \
    icons fontconfig vscode bin easyeffects)
  # Codex skips a symlinked SKILL.md, so link each skill folder whole
  mkdir -p ~/.agents/skills ~/.claude/skills
  local skill
  for skill in "$DOT"/agents/.agents/skills/*; do
    ln -sfnT "$skill" ~/.agents/skills/"${skill##*/}"
    ln -sfnT "$skill" ~/.claude/skills/"${skill##*/}"
  done
  [[ -f ~/.codex/config.toml ]] || install -m 600 "$DOT/codex/.codex/config.toml.example" ~/.codex/config.toml
  mkdir -p ~/.gemini/antigravity-cli
  [[ -f ~/.gemini/antigravity-cli/settings.json ]] ||
    install -m 600 "$DOT/antigravity/.gemini/antigravity-cli/settings.json.example" ~/.gemini/antigravity-cli/settings.json
  [[ -f ~/.zshrc.local ]] || install -m 600 "$DOT/zsh/.zshrc.local.example" ~/.zshrc.local
  [[ "$(getent passwd "$USER" | cut -d: -f7)" == /usr/bin/zsh ]] || chsh -s /usr/bin/zsh
}

step_system() {
  say "System files: Plymouth, SDDM login screen, boot options, services"
  sudo cp -r "$DOT/system/etc/." /etc/
  sudo cp -r "$DOT/system/usr/." /usr/
  sudo install -m644 /usr/local/share/plasma-logout/Logout.qml \
    /usr/share/plasma/shells/org.kde.plasma.desktop/contents/logout/Logout.qml
  sudo mkinitcpio -P

  local opts="quiet splash loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0"
  sudo sh -c "for f in /boot/loader/entries/*.conf; do
    grep -q ' splash' \"\$f\" || sed -i 's/^options .*/& $opts/' \"\$f\"
  done"

  sudo systemctl enable sddm systemd-oomd NetworkManager tailscaled fstrim.timer paccache.timer \
    nvidia-suspend nvidia-resume nvidia-hibernate
  # OpenRazer: plugdev may use the mouse, the daemon restores DPI at login
  sudo gpasswd -a "$USER" plugdev
  systemctl --user enable openrazer-daemon.service

  # 16 GB swapfile behind zram (lower priority), like a Windows page file
  [[ -f /swapfile ]] || sudo mkswap --file --size 16G /swapfile
  grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap defaults,pri=10 0 0' | sudo tee -a /etc/fstab >/dev/null
}

step_fonts() {
  say "SF Pro fonts from Apple (not stored in git: Apple license)"
  local dir=/usr/local/share/fonts/apple
  if compgen -G "$dir/SF-Pro-Text-*.otf" >/dev/null; then echo "    already installed"; return; fi
  local tmp; tmp=$(mktemp -d)
  curl -fL -o "$tmp/SF-Pro.dmg" "$SF_PRO_URL"
  7z x -y -o"$tmp/dmg" "$tmp/SF-Pro.dmg" >/dev/null
  7z x -y -o"$tmp/pkg" "$(find "$tmp/dmg" -maxdepth 2 -name '*.pkg' | head -1)" >/dev/null
  mkdir -p "$tmp/out"
  (cd "$tmp/out" && 7z x -so "$(find "$tmp/pkg" -name Payload | head -1)" | cpio -id --quiet)
  sudo mkdir -p "$dir"
  find "$tmp/out" \( -name 'SF-Pro-Text-*.otf' -o -name 'SF-Pro-Display-*.otf' -o -name 'SF-Pro-Rounded-*.otf' \) \
    -exec sudo cp {} "$dir/" \;
  rm -rf "$tmp"
  sudo fc-cache -f "$dir"
}

step_wallpaper() {
  say "Golden Gate wallpaper for the lock screen and login screen"
  mkdir -p ~/Pictures/Wallpapers
  local file=~/Pictures/Wallpapers/27-Golden-Gate-Dark.png
  [[ -f $file ]] || curl -fL -o "$file" "$WALLPAPER_URL"
  sudo install -Dm644 "$file" /usr/local/share/backgrounds/27-Golden-Gate-Dark.png
}

step_theme() {
  say "macOS Tahoe Liquid KDE theme ($THEME_TAG)"
  local src=~/.local/src/macos-tahoe-liquid-kde
  [[ -d $src ]] || git clone --branch "$THEME_TAG" "$THEME_REPO" "$src"
  (cd "$src" && sudo ./src/scripts/installer_backend.py install --wizard-options "$THEME_CHOICES")
  systemctl --user disable --now mac-tahoe-liquid-kde-theme.timer 2>/dev/null || true
  # the theme's dark JPEG shows blocks in dark gradients; use the lossless 6K PNG
  local dark=~/.local/share/wallpapers/MacGoldenGate/contents/images_dark
  if [[ -d $dark && ! -f $dark/6016x4147.png ]]; then
    rm -f "$dark"/*.jpg
    cp ~/Pictures/Wallpapers/27-Golden-Gate-Dark.png "$dark/6016x4147.png"
  fi
  # the theme adds the Plymouth logo; rebuild so the boot splash shows it
  sudo mkinitcpio -P
}

step_plasma() {
  say "KWin scripts, splash and widgets"
  local pp="$DOT/plasma-packages"
  mkdir -p ~/.local/share/kwin ~/.local/share/plasma
  cp -r "$pp/kwin/scripts" "$pp/kwin/effects" ~/.local/share/kwin/
  cp -r "$pp/plasma/look-and-feel" "$pp/plasmoids" ~/.local/share/plasma/
  hide_apps

  if ! pacman -Q plasma-control-center-git >/dev/null 2>&1; then
    say "Build Control Center"
    local src=~/.local/src/plasma-control-center
    if [[ ! -d $src ]]; then
      git clone "$PCC_REPO" "$src"
      git -C "$src" reset -q --hard "$PCC_COMMIT"
      sed -i 's/"menu_new-symbolic"/"control-center-symbolic"/' "$src/src/qml/ExpanderArrow.qml"
      git -C "$src" commit -qam "use control-center-symbolic panel icon"
    fi
    local tmp; tmp=$(mktemp -d)
    cp "$pp/plasma-control-center/PKGBUILD" "$tmp/"
    (cd "$tmp" && makepkg -si --noconfirm)
    rm -rf "$tmp"
  fi
}

# A full copy with NoDisplay=true hides the app from Launchpad but keeps its
# name, icon and Exec for "Open With".
hide_apps() {
  local name src
  mkdir -p ~/.local/share/applications
  grep -v -e '^#' -e '^$' "$DOT/kde/hidden-apps.txt" | while read -r name; do
    src=/usr/share/applications/$name
    [[ -f $src ]] || continue
    sed '/^NoDisplay=/d; 0,/^\[Desktop Entry\]/s//[Desktop Entry]\nNoDisplay=true/' "$src" \
      > ~/.local/share/applications/"$name"
  done
}

step_boot() {
  say "rEFInd boot picker with the Golden Gate theme"
  local esp=/boot/EFI/refind tmp opts src
  tmp=$(mktemp -d)
  python3 -I "$DOT/refind/make-theme.py" "$tmp/theme"
  opts=$(sed 's/initrd=[^ ]* *//g' /proc/cmdline)
  sudo install -Dm644 /usr/share/refind/refind_x64.efi "$esp/refind_x64.efi"
  sudo install -Dm644 -t "$esp/themes/golden-gate" "$tmp"/theme/*
  sudo cp -r /usr/share/refind/icons "$esp/"  # fallback for any icon the theme lacks
  sed "s|@OPTIONS@|$opts|" "$DOT/refind/refind.conf" | sudo tee "$esp/refind.conf" >/dev/null
  rm -rf "$tmp"
  local f path
  for f in $(grep -oE '(themes|/)[A-Za-z0-9_./-]+\.(png|efi|img)|/vmlinuz-[a-z]+' "$DOT/refind/refind.conf" | sort -u) \
    themes/golden-gate/func_firmware.png; do
    [[ $f == /* ]] && path=/boot$f || path=$esp/$f
    sudo test -f "$path" || { echo "missing: $path" >&2; return 1; }
  done
  # with Secure Boot keys from sbctl, sign rEFInd so the firmware runs it
  if sudo test -d /var/lib/sbctl/keys; then sudo sbctl sign -s "$esp/refind_x64.efi"; fi
  if ! efibootmgr | grep -q rEFInd; then
    src=$(findmnt -no SOURCE /boot)
    sudo efibootmgr -q --create --disk "/dev/$(lsblk -no PKNAME "$src")" \
      --part "$(cat "/sys/class/block/${src##*/}/partition")" --loader '\EFI\refind\refind_x64.efi' --label rEFInd
  fi
}

step_kde() {
  say "KDE settings (panels, shortcuts, window rules, Dolphin, splash)"
  "$DOT/kde/apply.sh"
}

step_apps() {
  say "Developer tools"
  mise install
  mise exec -- uv tool install -p 3.13 serena-agent 2>/dev/null || true
  command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash
  local serena=~/.local/bin/serena
  ~/.local/bin/claude mcp get serena >/dev/null 2>&1 || ~/.local/bin/claude mcp add -s user serena -- \
    "$serena" start-mcp-server --context claude-code --project-from-cwd --open-web-dashboard False
  ~/.local/bin/claude mcp get chrome-devtools >/dev/null 2>&1 ||
    ~/.local/bin/claude mcp add -s user chrome-devtools -- ~/.local/bin/chrome-devtools-helium
  systemctl --user enable --now helium-headless.service
  systemctl --user enable --now clean-caches.timer
  [[ -x ~/.opencode/bin/opencode ]] || curl -fsSL https://opencode.ai/v2/install | bash
  [[ -x ~/.local/bin/codex ]] || curl -fsSL https://chatgpt.com/codex/install.sh | sh
  [[ -x ~/.local/bin/agy ]] || curl -fsSL https://antigravity.google/cli/install.sh | bash

  say "stintlog: times the AI sessions, and backs up its database every day"
  local stintlog=~/work/pyyupsk/stintlog
  [[ -d $stintlog ]] || git clone git@github.com:pyyupsk/stintlog.git "$stintlog"
  (cd "$stintlog" && mise exec -- bun install && mise exec -- bun link)
  mkdir -p ~/.config/opencode/plugins
  ln -sfnT "$stintlog/cli/opencode.ts" ~/.config/opencode/plugins/stintlog.ts
  systemctl --user daemon-reload
  systemctl --user enable stintlog-away.service
  systemctl --user enable --now stintlog-backup.timer

  say "Agent plugins: ponytail and simple-english (then trust the Codex hooks with /hooks)"
  local plugin repo
  for plugin in ponytail:DietrichGebert/ponytail simple-english:AminBlg/SimpleEnglish; do
    repo=${plugin#*:} plugin=${plugin%:*}
    ~/.local/bin/claude plugin marketplace add "$repo"
    ~/.local/bin/claude plugin install "$plugin@$plugin"
    ~/.local/bin/codex plugin add "$plugin@$plugin"
    ~/.local/bin/agy plugin install "$HOME/.claude/plugins/marketplaces/$plugin"
  done

  say "VS Code extensions (Custom UI Style must write to /usr/share/code)"
  sudo chown -R "$USER" /usr/share/code
  for ext in "${VSCODE_EXTENSIONS[@]}"; do code --install-extension "$ext" --force >/dev/null; done

  say "T3 Code"
  mkdir -p ~/Applications
  if [[ ! -f ~/Applications/T3-Code.AppImage ]]; then
    local url
    url=$(curl -fsSL https://api.github.com/repos/pingdotgg/t3code/releases/latest |
      python3 -c 'import json,sys; print(next(a["browser_download_url"] for a in json.load(sys.stdin)["assets"] if a["name"].endswith("x86_64.AppImage")))')
    curl -fL -o ~/Applications/T3-Code.AppImage "$url"
    chmod +x ~/Applications/T3-Code.AppImage
  fi

  say "Steam (Flatpak, controller udev rules come from steam-devices-git)"
  flatpak install -y --noninteractive flathub com.valvesoftware.Steam

  say "Roblox (Sober)"
  flatpak install -y --noninteractive flathub org.vinegarhq.Sober

  say "Spicetify (Spotify must have been opened and logged in once)"
  pause "Open Spotify, log in, then close it."
  sudo chmod a+wr /opt/spotify /opt/spotify/Apps -R
  spicetify backup apply || spicetify restore backup apply
  curl -fsSL https://raw.githubusercontent.com/spicetify/marketplace/main/resources/install.sh | sh
}

# True when every file under $1 exists in $2 with the same content.
same_tree() {
  local f
  while IFS= read -r -d '' f; do cmp -s "$1/$f" "$2/$f" || return 1; done \
    < <(cd "$1" && find . -type f -print0)
}

# Read-only: report what each step would still change. Needs no sudo.
step_check() {
  mark() {
    if "${@:2}" >/dev/null 2>&1; then printf '  \033[32mok\033[0m    %s\n' "$1"
    else printf '  \033[33mtodo\033[0m  %s\n' "$1"; fi
  }
  no_missing_packages() { ! pacman -T $(cat "$DOT"/packages/*.txt) | grep -q .; }
  stow_clean() {
    (cd "$DOT" && stow -n -v --no-folding zsh git mise opencode ssh agents claude codex antigravity alacritty \
      icons fontconfig vscode bin easyeffects 2>&1) | grep -qv -e '^WARNING' -e '^$' && return 1 || return 0
  }
  apps_hidden() {
    local name
    for name in $(grep -v -e '^#' -e '^$' "$DOT/kde/hidden-apps.txt"); do
      [[ -f /usr/share/applications/$name ]] || continue
      grep -q '^NoDisplay=true' ~/.local/share/applications/"$name" || return 1
    done
  }
  # kde/save.sh drops recent-file lines, so ignore them here too
  kde_same() {
    local f skip='^(LastPlayedFile|lastImageSaveLocation|lastVideoSaveLocation)='
    while IFS= read -r -d '' f; do
      cmp -s <(grep -v -E "$skip" "$DOT/kde/home/$f") <(grep -v -E "$skip" "$HOME/$f" 2>/dev/null) || return 1
    done < <(cd "$DOT/kde/home" && find . -type f -print0)
  }
  has_apps() {
    command -v claude && command -v codex && command -v agy && command -v serena && command -v spicetify &&
      [[ -x ~/.opencode/bin/opencode && -x ~/Applications/T3-Code.AppImage ]]
  }

  has_stintlog() {
    [[ -x ~/.bun/bin/stintlog && -f ~/.config/stintlog/config.json && -e ~/.config/opencode/plugins/stintlog.ts ]] &&
      systemctl --user is-enabled stintlog-away.service stintlog-backup.timer
  }

  say "check (nothing is changed)"
  mark "packages"                no_missing_packages
  mark "stow links"              stow_clean
  mark "system files in /etc"    same_tree "$DOT/system/etc" /etc
  mark "system files in /usr"    same_tree "$DOT/system/usr" /usr
  mark "boot splash"             grep -q splash /proc/cmdline
  mark "fonts"                   compgen -G "/usr/local/share/fonts/apple/SF-Pro-Text-*.otf"
  mark "wallpaper"               test -f /usr/local/share/backgrounds/27-Golden-Gate-Dark.png
  mark "theme"                   test -d ~/.local/share/plasma/look-and-feel/org.kde.mac-tahoe-liquid-kde.dark
  mark "KWin scripts and effect" same_tree "$DOT/plasma-packages/kwin" ~/.local/share/kwin
  mark "splash and widgets"      same_tree "$DOT/plasma-packages/plasma" ~/.local/share/plasma
  mark "notification clock"      same_tree "$DOT/plasma-packages/plasmoids" ~/.local/share/plasma/plasmoids
  mark "Control Center"          pacman -Q plasma-control-center-git
  mark "boot picker"             sh -c "efibootmgr | grep -q rEFInd"
  mark "hidden apps"             apps_hidden
  mark "kde settings"            kde_same
  mark "apps"                    has_apps
  mark "stintlog"                has_stintlog
}

run() {
  local s=$1
  [[ " ${STEPS[*]} " == *" $s "* ]] || { echo "Unknown step: $s (steps: ${STEPS[*]})" >&2; exit 1; }
  "step_$s"
}

if ((! $#)); then
  cat <<USAGE
Usage: ./install.sh <step>...   (steps: ${STEPS[*]})

1. From a TTY, before the first login:  ./install.sh packages stow system fonts wallpaper
   Then reboot and log in to Plasma.
2. In Plasma:                           ./install.sh theme plasma boot apps
   Then log out and switch to a TTY (Ctrl+Alt+F3).
3. From the TTY:                        ./install.sh kde
   Then log in again.
USAGE
  exit 0
fi
for s in "$@"; do run "$s"; done
