# oh-my-zsh
export ZSH=$HOME/.oh-my-zsh

# path
export PATH="/usr/local/bin:$PATH"
export PATH="/usr/local/sbin:$PATH"
export PATH="/opt/homebrew/opt/python/libexec/bin:$PATH"
# Ruby via rbenv (manages PATH + gem shims, no hardcoded versions)
command -v rbenv > /dev/null && eval "$(rbenv init - zsh)"

# Themes https://github.com/robbyrussell/oh-my-zsh/wiki/Themes
# ZSH_THEME is unset on purpose: spaceship is sourced from Homebrew below

# Plugins
plugins=(
	git 
    zsh-syntax-highlighting
	macos
)
source $ZSH/oh-my-zsh.sh

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='nvim'
else
  export EDITOR='vim'
fi

# Configurating thefuck
eval $(thefuck --alias)

# alias pip=/usr/local/bin/pip3

### Files
alias grc="nvim ~/.gitconfig"
alias zrc="nvim ~/.zshrc"
alias vrc="nvim ~/.config/nvim/init.vim"

### Directories
alias dev="cd ~/Developer"
alias devp="cd ~/Developer/personal"
alias devw="cd ~/Developer/work"
alias devt="cd ~/Developer/temp"
alias dotf="cd ~/Developer/personal/dotfiles"
alias docs="cd ~/Documents"
alias dwnl="cd ~/Downloads"
alias dsk="cd ~/Desktop"

### Programs
alias e='nvim'
alias g='git'
alias gp='git push -u origin $(git rev-parse --abbrev-ref HEAD)'
alias gpt='git push --tags'
alias t='tmux'
alias tls='tmux ls'
alias tn='tmux new -s'
alias ta='tmux attach -t'
alias tre='tmux rename-session -t'
alias lc='colorls'
alias jn='jupyter notebook'
alias gc='git cim'

### Commands
alias ffusb='sudo killall -STOP -c usbd' # Fix fucking usb charging by killing the process
alias pdd='rm -rf ~/Library/Developer/Xcode/DerivedData/*' # Purge DerivedData
alias gmc= "find . -name '*.orig' -delete" # Clean after git merge

# Use the old 5K iMac as a display, see docs/imac-display.md in this repo
# Opens TargetBridge Next, and quits it and the regular TargetBridge first: only one may run
function imac-display() {
    local app="$HOME/Applications/TargetBridge Next.app" id
    if [[ ! -d "$app" ]]; then
        echo "$app is missing, see docs/imac-display.md" >&2
        return 1
    fi
    # With L4S on, TCP over the Thunderbolt Bridge has long slow spells. Resets on restart.
    if [[ "$(sysctl -n net.inet.tcp.l4s 2>/dev/null)" == 1 ]]; then
        echo "Turning off L4S until the next restart, this needs your password"
        sudo sysctl net.inet.tcp.l4s=0 || echo "L4S is still on, expect the picture to stutter" >&2
    fi
    if pgrep -xq TargetBridge; then
        # Both apps run as a process called TargetBridge
        for id in com.targetbridge.sender com.targetbridge.sender.next; do
            osascript -e "if application id \"$id\" is running then tell application id \"$id\" to quit"
        done
        local i
        for i in {1..20}; do
            pgrep -xq TargetBridge || break
            sleep 0.5
        done
        if pgrep -xq TargetBridge; then
            echo "TargetBridge is still running, quit it and try again" >&2
            return 1
        fi
    fi
    open "$app" --args \
        --connect --receiver "${1:-auto}" --mode extended --preset 5k60bc7 --path thunderbolt
}

# lc on cd
function chpwd() {
    emulate -L zsh
    colorls --almost-all
}

# symlink;
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)

# Show friendly cow on new session
clear && cowsay sup fam | lolcat

# Set Spaceship ZSH as a prompt (installed via Homebrew, see apps/Brewfile)
[ -f /opt/homebrew/opt/spaceship/spaceship.zsh ] && source /opt/homebrew/opt/spaceship/spaceship.zsh

# pnpm
export PNPM_HOME="/Users/witekbobrowski/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# Added by Windsurf
export PATH="$HOME/.codeium/windsurf/bin:$PATH"

# Added by the Sentry CLI installer
export PATH="$HOME/.sentry/bin:$PATH"
fpath=("$HOME/.local/share/zsh/site-functions" $fpath)
export PATH="$HOME/.local/bin:$PATH"
