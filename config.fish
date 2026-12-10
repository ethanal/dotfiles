set -U fish_greeting ""

bind ctrl-w backward-kill-word

set -gx LANG en_US.UTF-8

set -gx LESS "-R --mouse --wheel-lines=2 -i"
set -gx AWS_PAGER ""

set -gx PATH $HOME/bin $PATH
set -gx PATH /usr/local/go/bin $PATH
set -gx PATH $HOME/go/bin $PATH
set -gx PATH $HOME/.cargo/bin $PATH
set -gx PATH $HOME/.dotfiles/bin $PATH
set -gx PATH /snap/bin $PATH
set -gx PATH $HOME/.local/bin $PATH

direnv hook fish | source

# Homebrew setup (macOS)
if test -f /opt/homebrew/bin/brew
    eval (/opt/homebrew/bin/brew shellenv fish)

    # Use GNU coreutils by default
    set -gx PATH (brew --prefix coreutils)/libexec/gnubin $PATH
    set -gx MANPATH (brew --prefix coreutils)/libexec/gnuman $MANPATH

    # Use GNU findutils by default
    set -gx PATH (brew --prefix findutils)/libexec/gnubin $PATH
    set -gx MANPATH (brew --prefix findutils)/libexec/gnuman $MANPATH

    # Use GNU sed by default
    set -gx PATH (brew --prefix gnu-sed)/libexec/gnubin $PATH
    set -gx MANPATH (brew --prefix gnu-sed)/libexec/gnuman $MANPATH

    # Use GNU tar by default
    set -gx PATH (brew --prefix gnu-tar)/libexec/gnubin $PATH
    set -gx MANPATH (brew --prefix gnu-tar)/libexec/gnuman $MANPATH

    set -gx PATH (brew --prefix openjdk)/bin $PATH

    set -gx PATH (brew --prefix libpq)/bin $PATH
end

set -gx EDITOR (which nvim)


set -gx RIPGREP_CONFIG_PATH $HOME/.ripgreprc
set -gx CLASSPATH /usr/local/lib/tla2tools.jar
set -gx GIT_COMPLETION_CHECKOUT_NO_GUESS 1

# source $HOME/.dotfiles/funcs.fish
# source $HOME/.dotfiles/local.fish

alias vim=nvim
alias dockerrmdangling="docker images --filter 'dangling=true' -q | xargs docker rmi"
alias gt='go test ./...'

if test (uname -s) = "Darwin"
  alias subl="/Applications/Sublime\ Text.app/Contents/SharedSupport/bin/subl"

  alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"

  set -gx STARSHIP_CONFIG $HOME/.dotfiles/starship.toml
  starship init fish | source
end

function notes
    set base $HOME/notes
    set dirname $base/(date +'%Y/%m-%b')
    set filename (date +'%b-%d-%Y.md')
    mkdir -p $dirname
    cd $base
    vim $dirname/$filename
end

alias k=kubectl
alias kgp="kubectl get pods"
alias kdp="kubectl describe pod"
alias kgn="kubectl get nodes"
alias kc=kubectx
alias kns=kubens

function check
    clear
    tmux clear-history
    cargo check --tests $argv
end

alias j=jj
alias jjj=jj
