# Android Termux Environment (`aarch64`)

Native ARM64 CLI stack, Tokyo Night shell & `tmux` configuration, Obsidian automation, and **Termux:Widget** home-screen shortcuts for Android.

---

## 1. Quick Setup & Restoring on a New Phone

```bash
# 1. Grant shared storage access (for Obsidian vault & Screenshots)
termux-setup-storage

# 2. Clone dotfiles & run Termux bootstrap
git clone https://github.com/Bouchet07/dotfiles.git ~/dotfiles
~/dotfiles/termux/setup.sh

# Refresh symlinks & widgets only (skip package checks)
~/dotfiles/termux/setup.sh --no-install

# Upgrade Termux CLI packages & fresh editor
~/dotfiles/termux/setup.sh --update
```

---

## 2. Symlinked & Restored Configs

| Target Path | Source in Repo | Purpose |
| :--- | :--- | :--- |
| `~/.bashrc` | `termux/.bashrc` | Tokyo Night 2-line prompt, `eza`/`fzf`/`zoxide`/`bat`, Obsidian & Termux helpers |
| `~/.inputrc` | `termux/.inputrc` | Prefix-filtered `↑`/`↓` history, case-insensitive colored `Tab` completion |
| `~/.tmux.conf` | `termux/.tmux.conf` | Top status bar, 1-line touch scrolling, `lazygit` / scratch / `gdu` / `glow` popups |
| `~/.termux/termux.properties` | `termux/termux.properties` | Enables `allow-external-apps = true` for Termux:Widget |
| `~/.shortcuts/` | `termux/shortcuts/` | Home-screen widgets (`obsync`, `who_made_it`, `trivia-web`, `tasks/obsync-silent`) + custom PNG icons |
| `~/.gitconfig` | `linux/.gitconfig` | Shared `delta` side-by-side/line-numbered diff pager & `zdiff3` |
| `~/.config/lazygit/config.yml` | `linux/lazygit-config.yml` | Shared cyan/rounded `lazygit` UI |
| `~/.config/glow/glow.yml` | `linux/glow.yml` | Shared `tokyo-night` Markdown renderer config |
| `~/.config/fresh/*` | `linux/fresh-*.json` | Shared `fresh` terminal IDE settings & transparent `tokyo-night` theme |

---

## 3. Termux & Obsidian Shortcuts

* **Obsidian Vault**
  * `obs` / `cdobs` — jump to `~/storage/shared/obsidian`
  * `obscripts` — jump to `~/storage/shared/obsidian/System/scripts`
  * `obsync` (or `syncvault`) — run `sync_vault.py` (`--dry-run`, `--all`, `--titles`, etc.)
  * `obsearch` — run `vault_search.py` (`--search`, `--audit`, `--review`, `--index`)
  * `trivia` / `trivia-web` — launch `who_made_it.py` film trivia (CLI or web UI)
* **Phone & Media Utilities**
  * `ch` — grab newest screenshot from `~/storage/dcim/Screenshots`, detect chess FEN via `chess-vision`, and copy to Android clipboard
  * `spectrogram <audio> [480|720|1080|full] [--style]` — render `ffmpeg` spectrogram PNG
  * `clip` — pipe stdin straight into Android clipboard (`cat ~/.ssh/id_ed25519.pub | clip`)
* **Tmux Popups**
  * `Ctrl+b g` — floating `lazygit` for the current repo
  * `Ctrl+b t` — persistent scratch terminal popup
  * `Ctrl+b y` — `gdu` interactive disk usage browser
  * `Ctrl+b h` — this Termux quick-reference guide rendered with `glow`
