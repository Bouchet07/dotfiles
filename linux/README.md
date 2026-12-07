# Linux (`hermes2` & `tecnoserver`) Environment

Rootless CLI stack, shell configuration, and paired `tmux` workspace for **Hermes 2**, **`tecnoserver`**, and any Linux `x86_64` host.

---

## 1. Quick Setup & Updating

```bash
# Fresh machine bootstrap (installs binaries to ~/.local/bin + creates symlinks)
git clone git@github.com:Bouchet07/dotfiles.git ~/dotfiles
~/dotfiles/linux/setup.sh

# Refresh symlinks only (skip binary checks)
~/dotfiles/linux/setup.sh --no-install

# Upgrade all CLI binaries in ~/.local/bin to latest GitHub releases
~/dotfiles/linux/setup.sh --update
```

### Symlinked Configs

| Target Path | Repo File | Purpose |
| :--- | :--- | :--- |
| `~/.bashrc` | `linux/.bashrc` | Aliases, `fzf`/`zoxide`/`eza` setup, `clip()`, fast Tokyo Night 2-line prompt |
| `~/.inputrc` | `linux/.inputrc` | Prefix-filtered `↑`/`↓` history, case-insensitive colored `Tab` completion |
| `~/.tmux.conf` | `linux/.tmux.conf` | Top transparent paired status bar, `1`-line scrolling, OSC 52 clipboard, `Ctrl+b a` |
| `~/.gitconfig` | `linux/.gitconfig` | `delta` pager, line numbers, `zdiff3` conflicts, `push.autoSetupRemote` |
| `~/.config/lazygit/config.yml` | `linux/lazygit-config.yml` | Cyan/rounded `lazygit` UI using `delta` as diff renderer |
| `~/.config/lazydocker/config.yml` | `linux/lazydocker-config.yml` | Cyan/rounded `lazydocker` UI for managing Docker stacks |
| `~/.config/btop/btop.conf` | `linux/btop.conf` | Seeded transparent `tokyo-night` system monitor config |
| `~/.config/glow/glow.yml` | `linux/glow.yml` | Transparent `tokyo-night` Markdown renderer config for `glow` |
| `~/.config/fresh/config.json` | `linux/fresh-config.json` | Settings, 1-line mouse scroll & `ty` Python LSP for `fresh` |
| `~/.config/fresh/themes/tokyo-night-transparent.json` | `linux/fresh-theme.json` | Full transparent `tokyo-night` theme (sidebar, tabs, popups & editor) |
| `~/utils/tsetup` | `linux/tsetup` | Creates/attaches the 2-dimension `tmux` workspace (`w` shells + `agy` agents) |

---

## 2. Installed Tools & Shortcuts

### Shell & Navigation
* **Pure-Bash Prompt (`.bashrc`)** — Zero-subprocess (`<1 ms` on CephFS) 2-line Tokyo Night prompt showing path, git branch, `.venv` Python version (`pyvenv.cfg`), runtime (`>=2s`), background jobs, and `@node` badge when SSH'd onto a worker node.
  * `sb` (or `reload`) — reloads `~/.bashrc`, `~/.inputrc`, and clears `$PATH` cache (`hash -r`).
  * `clip` — copies piped stdin to your local clipboard over SSH + `tmux` via OSC 52 (`cat key.pub | clip`).
* **`zoxide` (`cd` / `cdi`)** — Smart directory jumper wired directly into `cd`.
  * `cd bench`, `cd cpc`, `cd hermes` — jumps from anywhere to matching project directories.
  * `cdi` — interactive `fzf` picker across all visited directories.
* **`fzf`** — Interactive fuzzy finder.
  * `Ctrl+R` — fuzzy search across all 50,000 command history lines.
  * `Ctrl+T` — fuzzy pick a file path and insert it into the current command line.
  * `Alt+C` — fuzzy pick a subdirectory under `$PWD` and `cd` into it.

### Files, Editor, Search & Disk
* **`fresh`** — Terminal IDE / VS Code-style editor (`EDITOR=fresh`) with left file-tree sidebar, tabs, mouse support, OSC 52 clipboard, and transparent `tokyo-night` theme.
  * `fresh .` — open current project with file explorer & tabs (`Ctrl+P` quick open, `Ctrl+Shift+P` command palette, `Ctrl+B` or click menu to toggle explorer — inside `tmux`, use `Ctrl+b Ctrl+b` to send literal `Ctrl+b` to `fresh`, or use `Ctrl+Shift+P` / mouse!).
  * `fresh file.py` — edit a single file (`Ctrl+S` save, `Ctrl+Q` quit).
  * **Python LSP (`ty`)** — autocomplete, hover docs, go-to-definition (`F12`), and inline errors; automatically uses each project's `uv` `.venv`. Formatting uses **`ruff`** (`Ctrl+Shift+P` → *Format*).
* **`ruff`** — Fast Python linter & formatter (`ruff check .`, `ruff format .`).
* **`eza` (`ls`, `ll`, `la`, `lt`, `llm`)** — Modern `ls` with Tokyo Night colors, human sizes, folders grouped first, and `--git` status column.
  * `ls` — clean grid, directories first.
  * `ll` — detailed view with sizes (`278M`), timestamps, and git flags (`-M`, `-N`).
  * `llm` — `ll` sorted by modified time (newest files at the bottom).
  * `lt` — 2-level colored directory tree (`lt -L 3` for deeper).
* **`fd`** — Fast `find` replacement (skips `.git`, `.venv`, `__pycache__`).
  * `fd config` — find files matching `config`.
  * `fd -e pt` — find files by extension (`.pt`).
* **`ripgrep` (`rg`)** — Fast `grep -rn` replacement for searching *inside* files (skips `.git`, `.venv`, binaries).
  * `rg "learning_rate"` — search text across current repo.
  * `rg -t py "def forward"` — search only Python files.
* **`bat`** — Syntax-highlighted `cat` with line numbers (`bat config.yaml`, `bat job.sub`), also powers live file previews inside `Ctrl+T` (`fzf`).
* **`glow`** — Styled Markdown renderer (`glow README.md`), also powers the `Ctrl+b h` help popup with rendered tables and Tokyo Night colors.
* **`jq`** — Pretty-printer and query processor for `.json` and `.jsonl` files (`jq . run.json`, `jq '.val_loss' metrics.jsonl`).
* **`gdu`** — Parallel interactive disk-usage analyzer.
  * `gdu .` or `gdu ~/datasets` — `↑`/`↓` to navigate, `Enter`/`→` to drill down, `←` to go back, `d` to delete, `q` to quit.
* **`btop` (`bt`)** — Live CPU, core temperatures, RAM, disk I/O, and network monitor with transparent `tokyo-night` theme.
* **`lazydocker` (`ld`)** — Full-screen interactive Docker & Compose TUI (logs, container stats, restart/stop/rebuild; auto-elevates via `sudo` when `/var/run/docker.sock` requires it).

### Git & GitHub
* **Modern `git` (`2.56+`)** — Standalone prebuilt Git in `~/.local/bin/git` (replaces older distro Git).
* **`delta`** — Syntax-highlighted, word-level diff pager wired automatically into `git diff`, `git show`, `git log -p`, and `git add -p` (`n` / `N` jumps between files/hunks).
* **`lazygit` (`lg`)** — Full-screen interactive Git TUI (`Space` stage file/line, `d` discard changes, `c` commit, `P` push, `p` pull, `z` undo, `q` quit).
* **`gh`** — GitHub CLI for GitHub-hosted features (`gh repo create`, `gh repo clone`, `gh pr create`, `gh run list`).

### Tmux & Two-Dimension Workspace (`w` + `agy`)
* **`tmux` + `tsetup`** — Two synced sessions with host-aware project slots (`1:bench 2:cpc 3:hermes 4:~` on `hermes2`; `1:docker 2:pwa 3:dotfiles 4:~` on `tecnoserver`):
  * **`▸ w` (cyan)** — your project shells (`bash`).
  * **`▸ agy` (violet)** — your matching `agy --dangerously-skip-permissions` (`agyd`) agents.
  * `tsetup` — builds both `w` and `agy` sessions after a reboot (or attaches if already running).
  * `Ctrl+b a` — switch dimensions (`w:#I` ↔ `agy:#I`) for the current window. If `agy:#I` doesn't exist yet (e.g. a temporary window `5`), prompts `Start agy for 5:name? (y/n)`.
  * `Ctrl+b 1..4` — switch projects within whichever dimension (`w` or `agy`) you are currently in.
  * `Ctrl+b Tab` — toggle to your previously visited window in the current dimension.
  * `Ctrl+b |` / `Ctrl+b -` — split side-by-side / top-and-bottom in the current folder.
  * `Ctrl+b z` — zoom/unzoom current pane (`[Z]` appears in top bar).
  * `Ctrl+b r` — reload `~/.tmux.conf`.

### Floating Popups (work anywhere — even on top of `agy` or `fresh`)
| Shortcut | Popup | Close / Hide |
| :--- | :--- | :--- |
| **`Ctrl+b g`** | **`lazygit`** for the current pane's repo | `q` |
| **`Ctrl+b b`** | **`btop`** — live CPU, temperatures, RAM, disk & network monitor | `q` |
| **`Ctrl+b j`** | **`lazydocker`** *(on `tecnoserver`)* / **`runs watch`** *(on `hermes2`)* | `q` |
| **`Ctrl+b u`** | **`btop`** *(on `tecnoserver`)* / **`runs nodes -w`** *(on `hermes2`)* | `q` |
| **`Ctrl+b t`** | **Persistent Scratch Terminal** (Quake-mode shell; stays alive when hidden) | `Ctrl+b t` (hide) or `Ctrl+d` (kill) |
| **`Ctrl+b y`** | **`gdu`** — interactive disk-usage browser on current folder | `q` |
| **`Ctrl+b h`** | **This Help Guide** (`README.md` with search via `/`) | `q` |
* *(Installed separately via `uv` / installers)*: **`uv`** (Python & venv manager), **`hermes-tools`** (`send` & `runs` for HTCondor jobs), **`agy`** (Antigravity CLI).

---

## 3. When to Use Which (Overlapping Tools Compared)

Several tools overlap slightly — here is the fastest choice for each situation:

### Changing directories: `cd <path>` vs `cd <keyword>` vs `cdi` vs `Alt+C`
* **Local subfolder or parent (`cd src`, `cd ..`, `cd -`):** Just use normal **`cd`** — local paths always take priority.
* **Known project anywhere on disk (`cd cpc`, `cd hermes`):** Use **`cd <keyword>`** (powered by `zoxide`) — fastest way to jump across repos.
* **Forgot the folder name (anywhere you've visited before):** Use **`cdi`** to fuzzy-pick from your global folder history.
* **Deep subfolder inside the *current* repo you haven't visited yet:** Press **`Alt+C`** (`fzf` + `fd` scans subfolders under `$PWD`).

### Recalling past commands: `<prefix> + ↑` vs `Ctrl+R`
* **Recent command & you remember how it starts** (e.g. `send ` or `runs `): Type the start (`send `) + press **`↑`**. Fastest for the last few runs.
* **Older command or you only remember a flag in the middle** (e.g. `lr 1e-4` or `nv3090`): Press **`Ctrl+R`** (`fzf`) and type any fragment.

### Finding files vs searching text: `ll` vs `fd` vs `Ctrl+T` vs `rg`
* **Browse current folder:** **`ls`** / **`ll`** / **`lt`** (`eza`).
* **Find a file by its *filename*:** **`fd <pattern>`** (standalone check) — or press **`Ctrl+T`** if you're already mid-way through typing a command (`python eval.py --ckpt <Ctrl+T>`) so the path pastes straight at your cursor.
* **Find where *code or log text* appears inside files:** **`rg "<text>"`** (`ripgrep`). Never use `grep -r` (slow, scans `.venv`/`.git`).

### Checking file & disk sizes: `ll` vs `gdu` vs `du`
* **Single file sizes in the current folder:** **`ll`** (`eza`) — instant, shows `-` on folders so it never stalls.
* **Investigating folder sizes / freeing up disk space:** **`gdu`** — scans once in parallel and lets you drill into `runs/` and checkpoints interactively. (Skip `du -sh *` unless writing a shell script.)

### Git workflows: `git` (`+ delta`) vs `Ctrl+b g` vs `lg` (`lazygit`) vs `gh`
* **Quick check or 1-liner (`git status`, `git diff`, `git pull`):** Normal **`git`** (diffs automatically render through **`delta`**).
* **Reviewing/staging/committing from anywhere (even on top of `agy` or `fresh`):** **`Ctrl+b g`** — floats `lazygit` in a popup over your current pane and disappears when you press `q` (`lg` runs the exact same `lazygit` directly inside a normal shell pane if you want it kept open in a split).
* **Creating a new GitHub repo, opening/merging PRs, or checking GitHub Actions:** **`gh`** (`git` doesn't talk to GitHub's API; `gh` does).
