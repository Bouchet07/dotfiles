#!/data/data/com.termux/files/usr/bin/bash
# Idempotent Android Termux (aarch64) setup, package installer, symlinker & widget restorer
set -euo pipefail

NO_INSTALL=0
UPDATE_TOOLS=0
for arg in "$@"; do
  case "$arg" in
    --no-install|-n) NO_INSTALL=1 ;;
    --update|-u)     UPDATE_TOOLS=1 ;;
    -h|--help)
      echo "Usage: $0 [--no-install] [--update]"
      exit 0
      ;;
  esac
done

DOTFILES_TERMUX="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_ROOT="$(cd "$DOTFILES_TERMUX/.." && pwd)"
DOTFILES_LINUX="$DOTFILES_ROOT/linux"
DOTFILES_WINDOWS="$DOTFILES_ROOT/windows"

mkdir -p "$HOME/.local/bin"

cyan=$'\033[36m'
white=$'\033[97m'
gray=$'\033[90m'
reset=$'\033[0m'

printf "\n${cyan}── Termux Setup (aarch64) ─────────────────────────${reset}\n"
printf "  ${gray}Source:${reset} ${white}%s${reset}\n" "$DOTFILES_TERMUX"

# --- 1. Native Termux packages & fresh editor ---
printf "\n ${cyan}Packages (Termux apt + ~/.local/bin)${reset}\n"
if [ "$NO_INSTALL" -eq 1 ]; then
  printf "    ${gray}Skipping package check (--no-install).${reset}\n"
else
  PKGS=(
    bat eza fd ffmpeg fzf gdu gh git git-delta glow jq
    lazygit micro python ripgrep ruff termux-api tmux uv zoxide
  )
  MISSING=()
  for p in "${PKGS[@]}"; do
    if ! dpkg -s "$p" >/dev/null 2>&1 || [ "$UPDATE_TOOLS" -eq 1 ]; then
      MISSING+=("$p")
    fi
  done

  if [ "${#MISSING[@]}" -gt 0 ]; then
    printf "    ${cyan}→${reset} ${white}Installing/updating apt packages:${reset} ${gray}%s${reset}\n" "${MISSING[*]}"
    DEBIAN_FRONTEND=noninteractive apt-get update -y >/dev/null
    DEBIAN_FRONTEND=noninteractive apt-get install -y "${MISSING[@]}"
  else
    printf "    ${gray}· All %d Termux apt packages already installed${reset}\n" "${#PKGS[@]}"
  fi

  # Install static ARM64 fresh editor into ~/.local/bin/fresh
  if [ ! -x "$HOME/.local/bin/fresh" ] || [ "$UPDATE_TOOLS" -eq 1 ]; then
    printf "    ${cyan}→${reset} ${white}%-12s${reset} ${gray}installing aarch64 musl release...${reset}\n" "fresh"
    python3 - <<'EOF'
import os, shutil, tarfile, tempfile, urllib.request

dst = os.path.expanduser("~/.local/bin/fresh")
req = urllib.request.Request("https://github.com/sinelaw/fresh/releases/latest", method="HEAD")
with urllib.request.urlopen(req, timeout=15) as resp:
    tag = resp.geturl().rstrip("/").split("/")[-1]

url = f"https://github.com/sinelaw/fresh/releases/download/{tag}/fresh-editor-aarch64-unknown-linux-musl.tar.gz"
with tempfile.TemporaryDirectory() as tmp:
    tgz = os.path.join(tmp, "fresh.tar.gz")
    urllib.request.urlretrieve(url, tgz)
    with tarfile.open(tgz, "r:gz") as tf:
        member = next(m for m in tf.getmembers() if m.isfile() and os.path.basename(m.name) == "fresh")
        with tf.extractfile(member) as src, open(dst, "wb") as f:
            shutil.copyfileobj(src, f)
os.chmod(dst, 0o755)
EOF
  else
    printf "    ${gray}· %-12s already installed${reset}\n" "fresh"
  fi
fi

# --- 2. Symlink configs ---
printf "\n ${cyan}Symlinks${reset}\n"
link_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    printf "    ${gray}· %-38s -> %s${reset}\n" "${dst/#$HOME/\~}" "${src/#$HOME/\~}"
    return
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "${dst}.bak"
    printf "    ${gray}! Backed up existing %s -> %s.bak${reset}\n" "${dst/#$HOME/\~}" "${dst/#$HOME/\~}"
  fi

  ln -s "$src" "$dst"
  printf "    ${cyan}→${reset} ${white}%-38s${reset} ${gray}-> %s${reset}\n" "${dst/#$HOME/\~}" "${src/#$HOME/\~}"
}

# Termux-specific configs
link_file "$DOTFILES_TERMUX/.bashrc"               "$HOME/.bashrc"
link_file "$DOTFILES_TERMUX/.inputrc"              "$HOME/.inputrc"
link_file "$DOTFILES_TERMUX/.tmux.conf"            "$HOME/.tmux.conf"
link_file "$DOTFILES_TERMUX/termux.properties"     "$HOME/.termux/termux.properties"

# Shared cross-Linux configs
link_file "$DOTFILES_LINUX/.gitconfig"             "$HOME/.gitconfig"
link_file "$DOTFILES_LINUX/lazygit-config.yml"     "$HOME/.config/lazygit/config.yml"
link_file "$DOTFILES_LINUX/glow.yml"               "$HOME/.config/glow/glow.yml"
link_file "$DOTFILES_LINUX/fresh-config.json"      "$HOME/.config/fresh/config.json"
link_file "$DOTFILES_LINUX/fresh-theme.json"       "$HOME/.config/fresh/themes/tokyo-night-transparent.json"

# Shared micro editor config
if [ -f "$DOTFILES_WINDOWS/micro-settings.json" ]; then
  link_file "$DOTFILES_WINDOWS/micro-settings.json"        "$HOME/.config/micro/settings.json"
  link_file "$DOTFILES_WINDOWS/material-transparent.micro" "$HOME/.config/micro/colorschemes/material-transparent.micro"
fi

# --- 3. Termux:Widget home-screen shortcuts & icons ---
printf "\n ${cyan}Termux:Widget (~/.shortcuts)${reset}\n"
mkdir -p "$HOME/.shortcuts/tasks" "$HOME/.shortcuts/icons"
chmod 700 "$HOME/.shortcuts" "$HOME/.shortcuts/tasks" "$HOME/.shortcuts/icons"

cp -f "$DOTFILES_TERMUX/shortcuts/obsync"             "$HOME/.shortcuts/obsync"
cp -f "$DOTFILES_TERMUX/shortcuts/who_made_it"        "$HOME/.shortcuts/who_made_it"
cp -f "$DOTFILES_TERMUX/shortcuts/tasks/obsync-silent" "$HOME/.shortcuts/tasks/obsync-silent"
chmod 700 "$HOME/.shortcuts/obsync" "$HOME/.shortcuts/who_made_it" "$HOME/.shortcuts/tasks/obsync-silent"
ln -sf who_made_it "$HOME/.shortcuts/trivia-web"

for icon in "$DOTFILES_TERMUX/shortcuts/icons/"*.png; do
  [ -f "$icon" ] || continue
  cp -f "$icon" "$HOME/.shortcuts/icons/$(basename "$icon")"
  chmod 600 "$HOME/.shortcuts/icons/$(basename "$icon")"
done
printf "    ${cyan}→${reset} ${white}Synced scripts & custom icons to ~/.shortcuts (strict 700/600 permissions)${reset}\n"

if command -v termux-reload-settings >/dev/null 2>&1; then
  termux-reload-settings || true
fi

printf "\n ${cyan}Done.${reset} Run ${white}source ~/.bashrc${reset} to reload your shell.\n"
