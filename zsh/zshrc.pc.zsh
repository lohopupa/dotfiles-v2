# ========================
# Basic Configuration
# ========================
export ZSH="$HOME/.oh-my-zsh"
export EDITOR=nvim
ZSH_THEME=""  # Disable Oh My Zsh theme to use Pure
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
export OLLAMA_HOST=lab.lab
export BASH_MAX_OUTPUT_LENGTH=15000
# ========================
# Monokai Reversed Colors
# ========================
# Terminal color customization for monokai-reversed theme
export MONOKAI_BG="#12141a"
export MONOKAI_FG="#c6cad7"
export MONOKAI_BLUE="#78dce8"
export MONOKAI_GREEN="#a9dc76"
export MONOKAI_YELLOW="#ffd866"
export MONOKAI_RED="#fc6a67"
export MONOKAI_PURPLE="#ab9df2"
export MONOKAI_CYAN="#78e8c6"
export MONOKAI_ORANGE="#fc9867"

# ZSH syntax highlighting colors (monokai-reversed)
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#c6cad7'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#fc6a67'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#ab9df2'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#a9dc76'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#78dce8'
ZSH_HIGHLIGHT_STYLES[function]='fg=#78dce8'
ZSH_HIGHLIGHT_STYLES[command]='fg=#a9dc76'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#a9dc76'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#fc9867'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=#78dce8'
ZSH_HIGHLIGHT_STYLES[path]='fg=#ffd866,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#ffd866'
ZSH_HIGHLIGHT_STYLES[path_approx]='fg=#ffd866'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#ab9df2'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#78dce8'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#fc9867'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#fc9867'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#ab9df2'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ffd866'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ffd866'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=#78e8c6'
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg=#78e8c6'
ZSH_HIGHLIGHT_STYLES[assign]='fg=#c6cad7'

# ZSH autosuggestions color
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#4c526b'

# ========================
# Pure Prompt Configuration
# ========================
fpath+=($HOME/.zsh/pure)
autoload -U promptinit; promptinit

# Pure prompt colors (Bearded Monokai-reversed theme)
zstyle ':prompt:pure:prompt:success' color '#a9dc76'      # green for prompt symbol
zstyle ':prompt:pure:prompt:error' color '#fc6a67'        # red for error
zstyle ':prompt:pure:path' color '#78dce8'                # blue for path
zstyle ':prompt:pure:git:branch' color '#ab9df2'          # purple for git branch
zstyle ':prompt:pure:git:action' color '#fc9867'          # orange for git action
zstyle ':prompt:pure:git:dirty' color '#ffd866'           # yellow for dirty state
zstyle ':prompt:pure:virtualenv' color '#78e8c6'          # cyan for virtualenv
zstyle ':prompt:pure:user' color '#c6cad7'                # foreground for user
zstyle ':prompt:pure:host' color '#78dce8'                # blue for host
zstyle ':prompt:pure:execution_time' color '#ffd866'      # yellow for execution time

prompt pure

# ========================
# Secrets
# ========================

if [ -e "~/.secrets.sh" ]; then
  source ~/.secrets.sh
fi


# ========================
# Oh-My-Zsh Configuration
# ========================

# ZSH_AUTOSUGGEST_STRATEGY=(history)
zstyle ':omz:update' mode auto
plugins=(zsh-syntax-highlighting zsh-autosuggestions)
source $ZSH/oh-my-zsh.sh

# ========================
# Pyenv Configuration
# ========================
# export PYENV_ROOT="$HOME/.pyenv"
# export PATH="$PYENV_ROOT/bin:$PATH"
# eval "$(pyenv init --path)"
# eval "$(pyenv init -)"

# ========================
# Aliases
# ========================
alias ssk="kitten ssh"
alias copy="kitten clipboard"
alias :q="exit"
alias kat="/usr/bin/cat"
alias sl=ls
alias get='wget $(xclip -o)'
alias rz='source ~/.zshrc && echo ".zsrc reloaded"'
alias md='mkdir -p'
alias ff='find . -type f -iname'
alias grepv='grep -Pn --vimgrep'
alias vim='nvim'
alias nano='nvim'
alias cod='nvim'
alias code='nvim'
alias games="sudo efibootmgr -n 0001 && reboot"
alias bibos="sudo efibootmgr -n 0002 && reboot"
alias df=duf
alias sss='/home/lohopupa/dev/cat-ssh/./script.sh'
alias whatthecommit='git commit -m "$(curl -s https://whatthecommit.com/index.txt)"'
alias flushdns='sudo systemctl restart systemd-resolved'
alias nvim.='nvim .'
DOCKER_PSS=('--format' "table {{.ID}}\\t{{.Status}}\\t{{.Names}}\\t{{.Ports}}")

# ========================
# External Scripts
# ========================
source ~/dotfiles/zsh/grc-zsh/.grc.zsh
for script in ~/dotfiles/zsh/scripts/*.sh; do
  source "$script"
done

for script in ~/dotfiles/zsh/shared/; do
  source "$script"
done

# ========================
# Ubuntu lab
# ========================

alias ubuntu='docker exec -it ubuntu-lab zsh'

reload-ubuntu() {
  docker kill ubuntu-lab
  docker rm ubuntu-lab
  # docker run --restart always -d --name ubuntu-lab ubuntu-lab tail -f /dev/null
  docker run --restart always -d --name ubuntu-lab -p 2222:22 ubuntu-lab
}

restart-ubuntu() {
  docker kill ubuntu-lab
  docker rm ubuntu-lab
  cd ~/.ubuntu
  docker build -t ubuntu-lab .
  # docker run --restart always -d --name ubuntu-lab ubuntu-lab tail -f /dev/null
  docker run --restart always -d --name ubuntu-lab -p 2222:22 ubuntu-lab
}
# ========================
# Missing Tools Checker
# ========================
NA_TOOLS=()

create_alias_if_exists() {
  local cmd=$1
  local alias_name=$2
  local alias_command=$3

  if command -v "$cmd" &> /dev/null; then
    alias "$alias_name"="$alias_command"
  else
    echo -e "\033[38;2;252;106;103mError:\033[0m Command \033[38;2;255;216;102m$cmd\033[0m not found. Alias \033[38;2;169;220;118m$alias_name\033[0m was not created.\033[0m" >&2
    if [[ ! " ${NA_TOOLS[@]} " =~ " $cmd " ]]; then
      NA_TOOLS+=("$cmd")
    fi
  fi
}

check_missing_tools() {
  if [[ ${#NA_TOOLS[@]} -gt 0 ]]; then
    echo -en "\033[38;2;255;216;102mMissing tools:\033[0m"
    printf "\033[38;2;120;220;232m"
    printf "%s\n\t" "${NA_TOOLS[@]}"
    printf "\033[0m"
    echo -e "\r\033[38;2;255;216;102mYou can install them by running: \033[0m \033[38;2;120;220;232myay -S \$NA_TOOLS \033[0m"
  fi
}

create_alias_if_exists "python" "py" "python"
create_alias_if_exists "python3" "pyserver" "python3 -m http.server"
create_alias_if_exists "git" "clone" 'git clone --depth=1 $(xclip -o)'
# create_alias_if_exists "wl-copy" "copy" 'wl-copy'
create_alias_if_exists "xclip" "past" 'xclip -selection clipboard -o'
create_alias_if_exists "bat" "cat" "bat"
create_alias_if_exists "eza" "ls" "eza --color=auto"
create_alias_if_exists "rg" "grep" "rg --color=auto"
create_alias_if_exists "dolphin" "explorer" "dolphin"

check_missing_tools

# ========================
# Functions
# ========================
aic_proxy() {
    HTTP_PROXY=10.11.11.1:3127 HTTPS_PROXY=10.11.11.1:3127 "$@"
}
proxy() {
    ALL_PROXY=socks5://git.lab:8888 "$@"
}
rand-str() {
  length=${1:-15}

  head /dev/urandom | tr -dc 'A-Za-z0-9' | head -c"$length"
}

rand-int() {
  length=${1:-5}

  head /dev/urandom | tr -dc '0-9' | head -c"$length"
}

tmuks() {
  tmux_session=$(tmux ls | fzf | cut -d':' -f1)
  [ -n "$tmux_session" ] && tmux a -t "$tmux_session"
}

path() {
  fp=$1
  dp=$(pwd)
  echo "$dp/$fp"
}

INT_PATH=$HOME/.int

next-int() {
  [[ -f "$INT_PATH" ]] || echo 0 > "$INT_PATH"
  CURRENT=$(<"$INT_PATH")
  CURRENT=$((CURRENT + 1))
  echo "$CURRENT" > "$INT_PATH"
  echo "$CURRENT"
}

reset-int() {
  echo 0 > "$INT_PATH"
}

mdc() {
  mkdir $1 && cd $1
}
awg-toggle() {
  local verbose=false
  local interface="awg"
  
  # Parse arguments
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -v|--verbose)
        verbose=true
        shift
        ;;
      *)
        interface="$1"
        shift
        ;;
    esac
  done
  
  if ip link show "$interface" &>/dev/null; then
    echo "[*] Bringing down $interface..."
    if $verbose; then
      awg-quick down "$interface"
    else
      awg-quick down "$interface" &>/dev/null
    fi
  else
    echo "[*] Bringing up $interface..."
    if $verbose; then
      awg-quick up "$interface"
    else
      awg-quick up "$interface" &>/dev/null
    fi
  fi
}
toggle-vpn() {
  if sudo systemctl is-active --quiet openvpn-client@ufo.service; then
    sudo systemctl stop openvpn-client@ufo.service
    echo "VPN Turned off"
  else
    sudo systemctl start openvpn-client@ufo.service
    echo "VPN Turned on"
  fi
}

git() {
  case "$1" in
    log)
      shift
      command git log --graph --oneline --decorate --parents "$@"
      ;;
    commit)
      case "$2" in
        bug)
          shift 2
          command git bug "$*"
          ;;
        ft)
          shift 2
          command git ft "$*"
          ;;
        test)
          shift 2
          command git test "$*"
          ;;
        *)
          command git "$@"
          ;;
      esac
      ;;
    *)
      command git "$@"
      ;;
  esac
}


find-venv() {
    local dir="${1:-$PWD}"
    while [[ "$dir" != "/" ]]; do
        if [[ -d "$dir/.venv" ]]; then
            echo "$dir/.venv"
            return 0
        fi
        dir="$(dirname "$dir")"
    done
    echo "No .venv found" >&2
    return 1
}

activate-venv() {
    local venv
    venv="$(find-venv "$@")" || return 1
    # shellcheck disable=SC1091
    source "$venv/bin/activate"
    echo "Activated $venv"
}

catall() {
  local dir="${1:-.}"
  shift 2>/dev/null

  # Default excluded directories
  local -a default_excludes=(
    .git
    node_modules
    .venv
    __pycache__
    dist
    build
    .next
  )

  # Build find arguments for excludes
  local -a prune_args=()

  for excl in "${default_excludes[@]}" "$@"; do
    if [[ ${#prune_args[@]} -gt 0 ]]; then
      prune_args+=(-o)
    fi
    prune_args+=(-path "*/${excl}/*" -prune)
  done

  find "$dir" \( "${prune_args[@]}" \) -o -type f -print0 |
    xargs -0 cat
}

tgmsg() {
  local text="$1"
  if [ -z "$text" ]; then
    text=$(cat)
  fi
  
  response=$(curl -s -X POST \
    "https://api.telegram.org/$TG_BOT_TOKEN_HOMELAB/sendMessage" \
    -d "chat_id=848700511" \
    -d "text=$text")
  
  if echo "$response" | grep -q '"ok":true'; then
    echo "✓ Message sent"
  else
    echo "✗ Error: $response"
  fi
}

tgfiles() {
  local files=("$@")
  
  if [ ${#files[@]} -eq 0 ]; then
    echo "✗ No files provided"
    return 1
  fi
  
  # Check all files exist first
  for file in "${files[@]}"; do
    if [ ! -f "$file" ]; then
      echo "✗ File not found: $file"
      return 1
    fi
  done
  
  # Build curl command with all files
  local curl_cmd=(
    curl -s -X POST
    "https://api.telegram.org/$TG_BOT_TOKEN_HOMELAB/sendMediaGroup"
    -F "chat_id=848700511"
  )
  
  # Add each file
  local i=0
  for file in "${files[@]}"; do
    curl_cmd+=(-F "document_$i=@$file")
    ((i++))
  done
  
  # Build media JSON
  local media='['
  for ((i=0; i<${#files[@]}; i++)); do
    if [ $i -gt 0 ]; then
      media="${media},"
    fi
    media="${media}{\"type\":\"document\",\"media\":\"attach://document_$i\"}"
  done
  media="${media}]"
  
  # Add media parameter
  curl_cmd+=(-F "media=$media")
  
  response=$("${curl_cmd[@]}")
  
  if echo "$response" | grep -q '"ok":true'; then
    echo "✓ All files sent in single message"
  else
    echo "✗ Error: $response"
  fi
}
# ========================
# Prompt Customization
# ========================
prompt_dir() {
  local path_length=50
  local short_path
  if [[ ${#PWD} -gt $path_length ]]; then
    short_path=$(echo ${PWD/#$HOME/\~} | awk -F'/' '{for(i=1;i<NF;i++) printf "%s/",substr($i,1,1); print $NF}')
  else
    short_path=${PWD/#$HOME/\~}
  fi
  # Use monokai-reversed blue color
  prompt_segment 78dce8 $CURRENT_FG "$short_path"
}


export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/.local/bin/:$PATH"
export PATH="$HOME/dotfiles/bin/:$PATH"

# source <(timetrace completoin zsh)
source <(fzf --zsh)



# opencode
export PATH=/home/lohopupa/.opencode/bin:$PATH
