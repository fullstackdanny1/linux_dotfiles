# shellcheck shell=bash
# Bash dotfiles environment, aliases and functions
# Source-uit din ~/.bashrc

# Previne încărcarea dublă dacă ~/.bashrc.d/* e deja parcurs
[ -n "${_N4R77_DOTFILES_LOADED:-}" ] && return 0
_N4R77_DOTFILES_LOADED=1

# Scripturile din bin/ sunt linkate în ~/.local/bin
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# Variabile de mediu
export EDITOR="hx"
export VISUAL="hx"
export TIMEWARRIORDB="$HOME/Sync/timewarrior"

# Restul doar pentru shell-uri interactive
case $- in
  *i*) ;;
  *) return 0 ;;
esac

# Istoric comun: fiecare shell adaugă la fișier, nu îl rescrie (contează cu mai multe
# ferestre tmux). O comandă care începe cu spațiu nu se salvează.
shopt -s histappend
export HISTCONTROL=ignoreboth:erasedups
HISTSIZE=50000
HISTFILESIZE=100000

# Aliasuri
alias wifi="impala"
alias bt="bluetui"
alias audio="pulsemixer"
alias sysmon="btop"
alias track="timer start"
alias untrack="timer stop"
alias retrack="timer continue"
alias off="session off"
alias reboot="session reboot"
alias lock="session lock"

# Titlul ferestrei = folderul curent (se vede în bară)
_title() { printf '\e]0;%s\a' "${PWD/#"$HOME"/\~}"; }
PROMPT_COMMAND="_title${PROMPT_COMMAND:+;$PROMPT_COMMAND}"

# Prompt Starship pe două rânduri (configurat în ~/.config/starship.toml)
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi
