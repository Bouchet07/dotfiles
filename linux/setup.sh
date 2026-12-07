#!/usr/bin/env bash
# Idempotent Linux / Hermes 2 setup & dotfile symlinker (counterpart to setup.ps1)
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

DOTFILES_LINUX="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.local/bin" "$HOME/utils"
export PATH="$HOME/.local/bin:$PATH"

cyan=$'\033[36m'
white=$'\033[97m'
gray=$'\033[90m'
reset=$'\033[0m'

printf "\n${cyan}── Linux / Hermes Setup ───────────────────────────${reset}\n"
printf "  ${gray}Source:${reset} ${white}%s${reset}\n" "$DOTFILES_LINUX"

# --- 1. Rootless CLI binaries in ~/.local/bin ---
printf "\n ${cyan}Packages (~/.local/bin)${reset}\n"
if [ "$NO_INSTALL" -eq 1 ]; then
  printf "    ${gray}Skipping package check (--no-install).${reset}\n"
else
  # Ensure Git >= 2.35 (needed by lazygit & modern git features on older distros like Ubuntu 20.04)
  cur_git_ver="$(git --version 2>/dev/null | awk '{print $3}' || echo "0.0.0")"
  need_git=0
  if [ "$UPDATE_TOOLS" -eq 1 ]; then
    need_git=1
  elif [ "$(printf '%s\n' "2.35.0" "$cur_git_ver" | sort -V | head -n1)" != "2.35.0" ]; then
    need_git=1
  fi
  if [ "$need_git" -eq 1 ]; then
    printf "    ${cyan}→${reset} ${white}%-12s${reset} ${gray}installing prebuilt modern git (replacing %s)...${reset}\n" "git" "$cur_git_ver"
    tmp_mm="$(mktemp -d)"
    curl -fsSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C "$tmp_mm" --strip-components=1 bin/micromamba
    "$tmp_mm/micromamba" create -y -q -r "$tmp_mm/root" -p "$HOME/.local/share/git-standalone" -c conda-forge git ca-certificates >/dev/null
    ln -sf "$HOME/.local/share/git-standalone/bin/git" "$HOME/.local/bin/git"
    rm -rf "$tmp_mm"
  else
    printf "    ${gray}· %-12s already modern (%s)${reset}\n" "git" "$cur_git_ver"
  fi

  UPDATE_TOOLS="$UPDATE_TOOLS" python3 - <<'EOF'
import os, shutil, tarfile, tempfile, urllib.request

update = os.environ.get("UPDATE_TOOLS") == "1"
bin_dir = os.path.expanduser("~/.local/bin")

def latest_tag(repo):
    req = urllib.request.Request(f"https://github.com/{repo}/releases/latest", method="HEAD")
    with urllib.request.urlopen(req) as resp:
        return resp.geturl().rstrip("/").split("/")[-1]

specs = [
    ("junegunn/fzf",       lambda t: f"https://github.com/junegunn/fzf/releases/download/{t}/fzf-{t.lstrip('v')}-linux_amd64.tar.gz", "fzf"),
    ("BurntSushi/ripgrep", lambda t: f"https://github.com/BurntSushi/ripgrep/releases/download/{t}/ripgrep-{t}-x86_64-unknown-linux-musl.tar.gz", "rg"),
    ("sharkdp/fd",         lambda t: f"https://github.com/sharkdp/fd/releases/download/{t}/fd-{t}-x86_64-unknown-linux-musl.tar.gz", "fd"),
    ("ajeetdsouza/zoxide",    lambda t: f"https://github.com/ajeetdsouza/zoxide/releases/download/{t}/zoxide-{t.lstrip('v')}-x86_64-unknown-linux-musl.tar.gz", "zoxide"),
    ("cli/cli",               lambda t: f"https://github.com/cli/cli/releases/download/{t}/gh_{t.lstrip('v')}_linux_amd64.tar.gz", "gh"),
    ("dandavison/delta",      lambda t: f"https://github.com/dandavison/delta/releases/download/{t}/delta-{t}-x86_64-unknown-linux-musl.tar.gz", "delta"),
    ("jesseduffield/lazygit", lambda t: f"https://github.com/jesseduffield/lazygit/releases/download/{t}/lazygit_{t.lstrip('v')}_linux_x86_64.tar.gz", "lazygit"),
    ("eza-community/eza",     lambda t: f"https://github.com/eza-community/eza/releases/download/{t}/eza_x86_64-unknown-linux-musl.tar.gz", "eza"),
    ("dundee/gdu",            lambda t: f"https://github.com/dundee/gdu/releases/download/{t}/gdu_linux_amd64_static.tgz", "gdu"),
    ("sinelaw/fresh",         lambda t: f"https://github.com/sinelaw/fresh/releases/download/{t}/fresh-editor-x86_64-unknown-linux-musl.tar.gz", "fresh"),
    ("sharkdp/bat",           lambda t: f"https://github.com/sharkdp/bat/releases/download/{t}/bat-{t}-x86_64-unknown-linux-musl.tar.gz", "bat"),
    ("charmbracelet/glow",    lambda t: f"https://github.com/charmbracelet/glow/releases/download/{t}/glow_{t.lstrip('v')}_Linux_x86_64.tar.gz", "glow"),
    ("jqlang/jq",             lambda t: f"https://github.com/jqlang/jq/releases/download/{t}/jq-linux-amd64", "jq"),
    ("aristocratos/btop",     lambda t: f"https://github.com/aristocratos/btop/releases/download/{t}/btop-x86_64-unknown-linux-musl.tar.gz", "btop"),
    ("jesseduffield/lazydocker", lambda t: f"https://github.com/jesseduffield/lazydocker/releases/download/{t}/lazydocker_{t.lstrip('v')}_Linux_x86_64.tar.gz", "lazydocker"),
]

with tempfile.TemporaryDirectory() as tmp:
    for repo, url_fn, bin_name in specs:
        dst = os.path.join(bin_dir, bin_name)
        if os.path.exists(dst) and not update:
            print(f"    \033[90m· {bin_name:<12} already installed\033[0m")
            continue
        tag = latest_tag(repo)
        url = url_fn(tag)
        print(f"    \033[36m→\033[0m \033[97m{bin_name:<12}\033[0m \033[90minstalling {tag}...\033[0m")
        if url.endswith((".tar.gz", ".tgz")):
            tgz = os.path.join(tmp, f"{bin_name}.tar.gz")
            urllib.request.urlretrieve(url, tgz)
            with tarfile.open(tgz, "r:gz") as tf:
                member = next(
                    m for m in tf.getmembers()
                    if m.isfile() and (os.path.basename(m.name) == bin_name or os.path.basename(m.name).startswith(f"{bin_name}_linux"))
                )
                with tf.extractfile(member) as src, open(dst, "wb") as f:
                    shutil.copyfileobj(src, f)
                if bin_name == "btop":
                    themes_dir = os.path.expanduser("~/.config/btop/themes")
                    os.makedirs(themes_dir, exist_ok=True)
                    for tm in tf.getmembers():
                        if tm.isfile() and tm.name.endswith(".theme"):
                            tpath = os.path.join(themes_dir, os.path.basename(tm.name))
                            with tf.extractfile(tm) as tsrc, open(tpath, "wb") as tf_out:
                                shutil.copyfileobj(tsrc, tf_out)
        else:
            urllib.request.urlretrieve(url, dst)
        os.chmod(dst, 0o755)
EOF

  # Python tooling via uv (ty = language server for fresh, ruff = linter/formatter)
  if ! command -v uv >/dev/null 2>&1; then
    printf "    ${cyan}→${reset} ${white}%-12s${reset} ${gray}installing via astral.sh...${reset}\n" "uv"
    curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh >/dev/null 2>&1
  else
    printf "    ${gray}· %-12s already installed${reset}\n" "uv"
  fi
  if command -v uv >/dev/null 2>&1; then
    for tool in ty ruff; do
      if command -v "$tool" >/dev/null 2>&1 && [ "$UPDATE_TOOLS" -ne 1 ]; then
        printf "    ${gray}· %-12s already installed${reset}\n" "$tool"
      else
        printf "    ${cyan}→${reset} ${white}%-12s${reset} ${gray}installing via uv tool...${reset}\n" "$tool"
        uv tool install --upgrade "$tool" >/dev/null 2>&1
      fi
    done
  fi
fi

# --- 2. Symlink configs ---
printf "\n ${cyan}Symlinks${reset}\n"
link_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    printf "    ${gray}· %-24s -> %s${reset}\n" "${dst/#$HOME/\~}" "${src/#$HOME/\~}"
    return
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "${dst}.bak"
    printf "    ${gray}! Backed up existing %s -> %s.bak${reset}\n" "${dst/#$HOME/\~}" "${dst/#$HOME/\~}"
  fi

  ln -s "$src" "$dst"
  printf "    ${cyan}→${reset} ${white}%-24s${reset} ${gray}-> %s${reset}\n" "${dst/#$HOME/\~}" "${src/#$HOME/\~}"
}

link_file "$DOTFILES_LINUX/.tmux.conf"         "$HOME/.tmux.conf"
link_file "$DOTFILES_LINUX/.bashrc"            "$HOME/.bashrc"
link_file "$DOTFILES_LINUX/.inputrc"           "$HOME/.inputrc"
link_file "$DOTFILES_LINUX/.gitconfig"         "$HOME/.gitconfig"
link_file "$DOTFILES_LINUX/lazygit-config.yml"    "$HOME/.config/lazygit/config.yml"
link_file "$DOTFILES_LINUX/lazydocker-config.yml" "$HOME/.config/lazydocker/config.yml"
link_file "$DOTFILES_LINUX/glow.yml"              "$HOME/.config/glow/glow.yml"
link_file "$DOTFILES_LINUX/fresh-config.json"     "$HOME/.config/fresh/config.json"
link_file "$DOTFILES_LINUX/fresh-theme.json"      "$HOME/.config/fresh/themes/tokyo-night-transparent.json"
link_file "$DOTFILES_LINUX/tsetup"                "$HOME/utils/tsetup"

# Seed btop.conf (copied instead of symlinked because btop rewrites btop.conf on exit)
mkdir -p "$HOME/.config/btop"
if [ ! -f "$HOME/.config/btop/btop.conf" ]; then
  cp "$DOTFILES_LINUX/btop.conf" "$HOME/.config/btop/btop.conf"
  printf "    ${cyan}→${reset} ${white}%-24s${reset} ${gray}(seeded from linux/btop.conf)${reset}\n" "~/.config/btop/btop.conf"
else
  printf "    ${gray}· %-24s already present${reset}\n" "~/.config/btop/btop.conf"
fi

printf "\n ${cyan}Done.${reset}\n"
