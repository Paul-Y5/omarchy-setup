#!/usr/bin/env bash
# Rebuild this setup on a fresh Omarchy install. Run as your user, not root.
set -euo pipefail

REPO=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
PLUGINS=$HOME/.config/omarchy/plugins
((EUID)) || { echo "Run as your user, not root." >&2; exit 1; }

# Install what the repositories still offer; report the rest instead of aborting.
install_list() {
  local tool=$1 list=$2 pkg
  local -a wanted=() missing=()
  while IFS= read -r pkg; do
    [[ -z $pkg ]] && continue
    if "$tool" -Si "$pkg" >/dev/null 2>&1; then wanted+=("$pkg"); else missing+=("$pkg"); fi
  done <"$list"
  ((${#wanted[@]} == 0)) || if [[ $tool == pacman ]]; then
    sudo pacman -S --needed "${wanted[@]}"
  else
    "$tool" -S --needed "${wanted[@]}"
  fi
  ((${#missing[@]} == 0)) || echo "Not found, skipped: ${missing[*]}"
}

echo "== Packages"
install_list pacman "$REPO/packages/pacman.txt"
install_list yay "$REPO/packages/yay.txt"
if command -v flatpak >/dev/null; then
  while IFS= read -r app; do
    [[ -z $app ]] || flatpak install -y flathub "$app" || echo "flatpak failed: $app"
  done <"$REPO/packages/flatpak.txt"
fi

echo "== Configs"
"$REPO/bin/dots" apply

echo "== Plugins (pinned commits)"
mkdir -p "$PLUGINS"
while read -r id url commit; do
  if [[ ! -d $PLUGINS/$id ]]; then
    git clone --quiet -- "$url" "$PLUGINS/$id"
    git -C "$PLUGINS/$id" checkout --quiet "$commit"
    [[ ! -f $REPO/patches/$id.patch ]] || git -C "$PLUGINS/$id" apply "$REPO/patches/$id.patch"
  fi
  omarchy plugin validate "$PLUGINS/$id" || echo "invalid plugin: $id"
done <"$REPO/plugins.lock"

echo "== Tools, timer and safety nets"
command -v mise >/dev/null && mise install
mkdir -p "$HOME/.local/bin" "$HOME/.config/systemd/user"
ln -sfn "$REPO/bin/dots" "$HOME/.local/bin/dots"
cp "$REPO"/systemd/* "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now dots-snapshot.timer
git -C "$REPO" config core.hooksPath .githooks

echo "Done. Log out and back in, then run: dots check"
