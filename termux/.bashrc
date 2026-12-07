# ~/.bashrc — Termux (Android aarch64)
# Combines the Tokyo Night CLI stack (from linux/.bashrc) with Termux/Obsidian tools.

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# History configuration
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=50000
HISTFILESIZE=100000
shopt -s checkwinsize

# PATH: local binaries & dotfiles scripts
export PATH="$HOME/.local/bin:$HOME/dotfiles/scripts:$PATH"

# Default editor (fresh if installed, fallback to micro)
if command -v fresh >/dev/null 2>&1; then
  export EDITOR="fresh"
  export VISUAL="fresh"
elif command -v micro >/dev/null 2>&1; then
  export EDITOR="micro"
  export VISUAL="micro"
fi

# Clipboard helper: native Android clipboard on Termux, OSC 52 fallback over SSH/tmux
clip() {
  if command -v termux-clipboard-set >/dev/null 2>&1 && [ -z "${SSH_TTY:-}" ]; then
    termux-clipboard-set
  else
    local data
    data=$(base64 | tr -d '\r\n')
    if [ -n "${TMUX:-}" ]; then
      printf "\033Ptmux;\033\033]52;c;%s\a\033\\" "$data"
    else
      printf "\033]52;c;%s\a" "$data"
    fi
  fi
}

alias agyd='agy --dangerously-skip-permissions'
alias lg='lazygit'
alias sb='source ~/.bashrc && bind -f ~/.inputrc && hash -r'
alias reload='sb'
alias grep='grep --color=auto'

# eza: modern ls / ll / tree with Tokyo Night palette, human sizes, and git status
if command -v eza >/dev/null 2>&1; then
  export EZA_COLORS="reset:di=1;38;5;75:ln=38;5;39:lp=38;5;242:ex=1;38;5;115:ur=38;5;240:uw=38;5;240:ux=38;5;115:ue=38;5;115:gr=38;5;238:gw=38;5;238:gx=38;5;238:tr=38;5;238:tw=38;5;238:tx=38;5;238:sn=38;5;110:sb=38;5;243:da=38;5;245:gm=38;5;141:gn=38;5;115:ga=38;5;39:gd=38;5;203"
  alias ls='eza --group-directories-first'
  alias ll='eza -la --group-directories-first --no-user --git'
  alias la='eza -a --group-directories-first'
  alias lt='eza --tree --level=2 --group-directories-first'
  alias llm='eza -la --sort=modified --no-user --git'
else
  alias ls='ls --color=auto'
  alias ll='ls -alF'
  alias la='ls -A'
fi

# Flush command history after every command so all tmux windows share history immediately
[[ "${PROMPT_COMMAND:-}" != *"history -a"* ]] && PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# bat: syntax-highlighted cat (matching delta's theme, transparent background)
export BAT_THEME="Monokai Extended"

# fzf: Ctrl+R fuzzy history, Ctrl+T file picker (with bat preview), Alt+C dir jumper
if command -v fzf >/dev/null 2>&1; then
  export FZF_DEFAULT_OPTS="--height=45% --layout=reverse --border=rounded --color=bg:-1,bg+:-1,hl:39,hl+:39,pointer:39,prompt:39,border:238,info:242"
  if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git --exclude .venv --exclude __pycache__ --exclude wandb"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git --exclude .venv --exclude __pycache__ --exclude wandb"
  fi
  if command -v bat >/dev/null 2>&1; then
    export FZF_CTRL_T_OPTS="--height=70% --preview 'bat --color=always --style=numbers --line-range=:300 {} 2>/dev/null'"
  fi
  if command -v eza >/dev/null 2>&1; then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --group-directories-first {} 2>/dev/null'"
  fi
  eval "$(fzf --bash)"
fi

# zoxide: smart directory jumping wired directly into `cd` (`cd obs`, `cdi`)
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash --cmd cd)"
fi

# ── Termux Utilities & Media Helpers ──────────────────────────────────────────

spectrogram() {
  local input="$1"
  local res="${2:-480}"
  local style="$3"
  local size filter output

  case "$res" in
    480)  size="854x480" ;;
    720)  size="1280x720" ;;
    1080) size="1920x1080" ;;
    full) size="3088x1440" ;;
    *) echo "Unknown resolution: $res. Use 480, 720, 1080 or full." ; return 1 ;;
  esac

  if [ "$style" = "--style" ]; then
    filter="showspectrumpic=s=$size:mode=combined:color=viridis"
  else
    filter="showspectrumpic=s=$size"
  fi

  output="${input%.*}.png"
  ffmpeg -i "$input" -lavfi "$filter" "$output"
}

addpass() {
  local file="$HOME/dotfiles/files/overthewire.txt"

  if [ ! -f "$file" ]; then
    echo "File not found: $file"
    return 1
  fi

  local last_line last_level next_level
  last_line=$(tail -n 1 "$file")
  last_level=$(echo "$last_line" | cut -d' ' -f2 | tr -d ':')

  if ! [[ "$last_level" =~ ^[0-9]+$ ]]; then
    echo "Failed to read the last level number"
    return 1
  fi

  next_level=$((last_level + 1))
  echo "level $next_level: $1" >> "$file"
  echo "Added: level $next_level: $1"
}

ch() {
  local screenshot_dir="$HOME/storage/dcim/Screenshots"
  local target_img="$HOME/chess-vision/board.jpg"
  local latest_img fen

  latest_img=$(ls -t "$screenshot_dir"/* 2>/dev/null | head -1)
  if [ -z "$latest_img" ]; then
    echo -e "\e[1;31m[!] No screenshots found in $screenshot_dir\e[0m"
    return 1
  fi

  mv "$latest_img" "$target_img"
  fen=$(python "$HOME/chess-vision/detector.py" "$target_img" 2>/dev/null)

  if [ -n "$fen" ]; then
    echo "$fen" | termux-clipboard-set
    echo -e "\n\e[1;32m[IMAGE]:\e[0m board.jpg (from $(basename "$latest_img"))"
    echo -e "\e[1;34m[FEN]:\e[0m   $fen"
    echo -e "\e[33m(Copied to clipboard!)\e[0m\n"
  else
    echo -e "\e[1;31m[!] Detection failed.\e[0m"
  fi
}

# ── Obsidian Shortcuts & Automation ───────────────────────────────────────────
alias obs="cd ~/storage/shared/obsidian"
alias cdobs="cd ~/storage/shared/obsidian"
alias obscripts="cd ~/storage/shared/obsidian/System/scripts"
alias cdscripts="cd ~/storage/shared/obsidian/System/scripts"

obsync() {
  python "$HOME/storage/shared/obsidian/System/scripts/sync_vault.py" "$@"
}
alias syncvault="obsync"

obsearch() {
  python "$HOME/storage/shared/obsidian/System/scripts/vault_search.py" "$@"
}
alias obsearch-related="obsearch --related"
alias obsearch-links="obsearch --suggest-links"

trivia() {
  python "$HOME/storage/shared/obsidian/System/scripts/who_made_it.py" "$@"
}
alias who_made_it="trivia"
alias trivia-web="trivia --web"

# ── Fast pure-bash 2-line Tokyo Night prompt (0 subprocesses) ─────────────────
export VIRTUAL_ENV_DISABLE_PROMPT=1
PROMPT_DIRTRIM=3
__ps0_empty=""
PS0='${__ps0_empty:${__cmd_start:=$SECONDS}:0}'

__git_branch_fast() {
  local dir="$PWD" head gitdir line
  while [ -n "$dir" ]; do
    if [ -f "$dir/.git/HEAD" ]; then
      head="$dir/.git/HEAD"
      break
    elif [ -f "$dir/.git" ]; then
      read -r line < "$dir/.git" || return
      gitdir="${line#gitdir: }"
      [[ "$gitdir" != /* ]] && gitdir="$dir/$gitdir"
      [ -f "$gitdir/HEAD" ] && head="$gitdir/HEAD"
      break
    fi
    dir="${dir%/*}"
  done
  [ -z "${head:-}" ] && return
  read -r line < "$head" || return
  if [[ "$line" == ref:\ refs/heads/* ]]; then
    REPLY="${line#ref: refs/heads/}"
  else
    REPLY="${line:0:7}"
  fi
}

__python_ver_fast() {
  local cfg="" dir="$PWD" line val major rest minor
  if [ -n "${VIRTUAL_ENV:-}" ] && [ -f "${VIRTUAL_ENV}/pyvenv.cfg" ]; then
    cfg="${VIRTUAL_ENV}/pyvenv.cfg"
  else
    while [ -n "$dir" ] && [ "$dir" != "$HOME" ]; do
      if [ -f "$dir/.venv/pyvenv.cfg" ]; then
        cfg="$dir/.venv/pyvenv.cfg"
        break
      fi
      dir="${dir%/*}"
    done
  fi
  [ -z "$cfg" ] && return
  while IFS= read -r line; do
    case "$line" in
      version_info\ =\ *|version\ =\ *)
        val="${line#*= }"
        major="${val%%.*}"
        rest="${val#*.}"
        minor="${rest%%.*}"
        REPLY="${major}.${minor}"
        return
        ;;
    esac
  done < "$cfg"
}

__build_prompt() {
  local exit_code=$?
  local elapsed=0 dur="" REPLY=""
  if [ -n "${__cmd_start:-}" ]; then
    elapsed=$(( SECONDS - __cmd_start ))
    unset __cmd_start
  fi

  if [ "$elapsed" -ge 3600 ]; then
    printf -v dur " %dh%02dm" $((elapsed / 3600)) $(((elapsed % 3600) / 60))
  elif [ "$elapsed" -ge 60 ]; then
    printf -v dur " %dm%02ds" $((elapsed / 60)) $((elapsed % 60))
  elif [ "$elapsed" -ge 2 ]; then
    dur=" ${elapsed}s"
  fi

  local c_rst='\[\e[0m\]'
  local c_path='\[\e[1;38;5;75m\]'
  local c_git='\[\e[38;5;141m\]'
  local c_venv='\[\e[38;5;115m\]'
  local c_dim='\[\e[38;5;243m\]'
  local c_host='\[\e[1;38;5;214m\]'
  local c_arrow='\[\e[1;38;5;39m\]'
  [ "$exit_code" -ne 0 ] && c_arrow='\[\e[1;38;5;203m\]'

  PS1=""
  case "$TERM" in
    xterm*|rxvt*|tmux*) PS1+="\[\e]0;termux: \w\a\]" ;;
  esac

  # Show @host badge only when SSH'd in (hide Termux's default @localhost)
  if [ -n "${SSH_TTY:-}" ]; then
    PS1+="${c_host}@\h ${c_rst}"
  fi

  # Path
  PS1+="${c_path}\w${c_rst}"

  # Git branch (pure file read, no subprocess)
  __git_branch_fast
  [ -n "$REPLY" ] && PS1+=" ${c_git}${REPLY}${c_rst}"

  # Repo / active .venv Python version
  REPLY=""
  __python_ver_fast
  if [ -n "$REPLY" ]; then
    PS1+=" ${c_venv}${REPLY}${c_rst}"
  fi

  # Suspended/background jobs count if > 0
  local jcount='\j'
  jcount="${jcount@P}"
  [ "${jcount:-0}" -gt 0 ] && PS1+=" ${c_dim}[${jcount}j]${c_rst}"

  # Duration if >= 2s
  [ -n "$dur" ] && PS1+="${c_dim}${dur}${c_rst}"

  # Second line: cyan ❯ on success, red ❯ on failure
  PS1+="\n${c_arrow}❯${c_rst} "
}

PROMPT_COMMAND="${PROMPT_COMMAND//__build_prompt; /}"
PROMPT_COMMAND="__build_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
