# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# Expanded history so past training/cluster commands aren't evicted
HISTSIZE=50000
HISTFILESIZE=100000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

if [ "${HOSTNAME:-}" = "hermes2" ]; then
  ulimit -v 8000000
fi

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

for __p in "/snap/bin" "$HOME/.local/bin" "$HOME/utils"; do
  [ -d "$__p" ] && [[ ":$PATH:" != *":$__p:"* ]] && PATH="$__p:$PATH"
done
unset __p
export PATH

clip() {
  local data
  data=$(base64 | tr -d '\r\n')
  if [ -n "$TMUX" ]; then
    printf "\033Ptmux;\033\033]52;c;%s\a\033\\" "$data"
  else
    printf "\033]52;c;%s\a" "$data"
  fi
}

export EDITOR="fresh"
export VISUAL="fresh"
alias agyd='agy --dangerously-skip-permissions'
alias lg='lazygit'
alias bt='btop'
ld() {
  if [ -w /var/run/docker.sock ]; then
    lazydocker "$@"
  else
    sudo env "PATH=$HOME/.local/bin:/snap/bin:$PATH" "XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}" lazydocker "$@"
  fi
}
alias sb='source ~/.bashrc && bind -f ~/.inputrc && hash -r'
alias reload='sb'

# eza: modern ls / ll / tree with Tokyo Night palette, human sizes, and git status
if command -v eza >/dev/null 2>&1; then
  export EZA_COLORS="reset:di=1;38;5;75:ln=38;5;39:lp=38;5;242:ex=1;38;5;115:ur=38;5;240:uw=38;5;240:ux=38;5;115:ue=38;5;115:gr=38;5;238:gw=38;5;238:gx=38;5;238:tr=38;5;238:tw=38;5;238:tx=38;5;238:sn=38;5;110:sb=38;5;243:da=38;5;245:gm=38;5;141:gn=38;5;115:ga=38;5;39:gd=38;5;203"
  alias ls='eza --group-directories-first'
  alias ll='eza -la --group-directories-first --no-user --git'
  alias la='eza -a --group-directories-first'
  alias lt='eza --tree --level=2 --group-directories-first'
  alias llm='eza -la --sort=modified --no-user --git'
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

# zoxide: smart directory jumping wired directly into `cd` (`cd bench`, `cd cpc`, `cdi`)
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash --cmd cd)"
fi

# ── Fast pure-bash 2-line prompt (0 subprocesses, <1ms on CephFS) ─────────────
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
  local elapsed=0 dur="" REPLY="" jobs_list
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
  # Set terminal title on xterm-compatible terminals
  case "$TERM" in
    xterm*|rxvt*|tmux*) PS1+="\[\e]0;\u@\h: \w\a\]" ;;
  esac

  # Show @node badge only when SSH'd onto a worker node (hidden on primary hosts)
  case "${HOSTNAME:-}" in
    hermes2|tecnoserver) ;;
    *) PS1+="${c_host}@\h ${c_rst}" ;;
  esac

  # Path
  PS1+="${c_path}\w${c_rst}"

  # Git branch (pure file read, no subprocess)
  __git_branch_fast
  [ -n "$REPLY" ] && PS1+=" ${c_git}${REPLY}${c_rst}"

  # Repo / active .venv Python version (pure pyvenv.cfg read, 0 subprocesses)
  REPLY=""
  __python_ver_fast
  if [ -n "$REPLY" ]; then
    PS1+=" ${c_venv}${REPLY}${c_rst}"
  elif [ -n "${CONDA_DEFAULT_ENV:-}" ]; then
    PS1+=" ${c_venv}(${CONDA_DEFAULT_ENV})${c_rst}"
  fi

  # Suspended/background jobs count if > 0 (zero-fork @P expansion)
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
