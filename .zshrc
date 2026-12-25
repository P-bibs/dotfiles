# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="agnoster"

# Automatically update without prompting.
DISABLE_UPDATE_PROMPT="true"

plugins=(git zsh-autosuggestions wd)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8


# Custom prompt additions to override theme (put prompt on newline and bold commands)
PROMPT="${PROMPT}"$'\n'"%{$fg_bold[blue]%}➤ %{$reset_color%}"

export PATH="$PATH":"$HOME/dotfiles/Scripts"

# Add Rust package manager dirs to PATH
export PATH="$PATH":"$HOME/.pub-cache/bin"
export PATH="$PATH":"$HOME/.cargo/bin"

# Add ruby gems to PATH
export PATH="$PATH":"$HOME/.gem/ruby/2.7.0/bin"
export PATH="$PATH":"$HOME/.local/share/gem/ruby/3.0.0/bin"
export PATH="$PATH":"$HOME/.rbenv/versions/2.6.7/bin"

export PATH="$PATH":"$HOME/builds/racket/bin"

# set default editor to neovim
export EDITOR="nvim"

# Start MATLAB on the command line
alias matlabnd="matlab -nojvm -nodisplay -nosplash"

# opam configuration
test -r ${HOME}/.opam/opam-init/init.zsh && . ${HOME}/.opam/opam-init/init.zsh > /dev/null 2> /dev/null || true

# nodejs version manager (n) configuration
export N_PREFIX=${HOME}/n
export PATH="${N_PREFIX}/bin:$PATH"

export PATH="${HOME}/.local/bin:$PATH"

alias please='echo $(fc -ln -1) ; sudo $(fc -ln -1)'
alias scratch="mkdir /tmp/scratch; touch /tmp/scratch/scratch; code /tmp/scratch"
alias scratchn="mkdir /tmp/scratch; touch /tmp/scratch/scratch; nvim /tmp/scratch/scratch"
alias trash="trash-put"
alias zshconfig="$EDITOR ~/.zshrc"
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:~/.local/lib/mojo
export PATH=$PATH:~/.modular/pkg/packages.modular.com_mojo/bin/

# pnpm
export PNPM_HOME="/home/paul/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

function ssh-mount {
  sshfs -o reconnect,ServerAliveInterval=15,ServerAliveCountMax=3,Ciphers=aes128-gcm@openssh.com,Compression=no "paulbib@${1}-fs:/home/paulbib/" "/home/paul/${1}"
}
alias mnt-spruce='ssh-mount spruce'
alias  mnt-ash10='ssh-mount ash10'
alias  mnt-ash11='ssh-mount ash11'
alias  mnt-ash12='ssh-mount ash12'
alias vpn='sudo -E gpclient connect vpn.upenn.edu --default-browser --gateway vag-gw.vpn.upenn.edu'

# decode 1-900-ice-cream wordle
wordle(){ local -l s=$1 k=${2:-wordle}; local a=abcdefghijklmnopqrstuvwxyz o= i j=1 c x y; for ((i=1;i<=${#s};i++)); do c=$s[i]; [[ $c == [a-z] ]] && { x=$(expr index "$a" "$c"); y=$(expr index "$a" "${k[j]}"); c=${a[$(((x-y+26)%26+1))]}; ((j=j%${#k}+1)); }; o+=$c; done; print -- "$o"; }


ashgrid() {
  local s=ash h=("$@")
  tmux kill-session -t $s 2>/dev/null
  tmux new-session -d -s $s "ssh ${h[1]}"
  tmux set-option -t $s remain-on-exit on
  tmux split-window -v -t $s:0.0 "ssh ${h[3]}"
  tmux split-window -v -t $s:0.1 "ssh ${h[5]}"
  tmux select-layout -t $s even-vertical
  tmux split-window -h -t $s:0.2 "ssh ${h[6]}"
  tmux split-window -h -t $s:0.1 "ssh ${h[4]}"
  tmux split-window -h -t $s:0.0 "ssh ${h[2]}"
  tmux select-pane -t $s:0.0
  tmux attach -t $s
}
