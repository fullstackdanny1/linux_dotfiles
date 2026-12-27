# shellcheck shell=bash
# Bash dotfiles environment, aliases and functions
# Source-uit din ~/.bashrc

# Previne încărcarea dublă dacă ~/.bashrc.d/* e deja parcurs
[ -n "${_N4R77_DOTFILES_LOADED:-}" ] && return 0
_N4R77_DOTFILES_LOADED=1

# Adaugă profilul Nix și ~/.local/bin (scripturile din bin/ sunt linkate acolo) în PATH
for _p in \
  "$HOME/.nix-profile/bin" \
  "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/home-manager/home-path/bin" \
  "$HOME/.local/bin"; do
  [ -d "$_p" ] || continue
  case ":$PATH:" in
    *":$_p:"*) ;;
    *) export PATH="$_p:$PATH" ;;
  esac
done
unset _p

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
# compat: simbolurile implicite ale contoarelor lipsesc din JetBrains Mono
alias audio="wiremix -s compat -v output"
alias sysmon="btop"
alias track="timer start"
alias untrack="timer stop"
alias retrack="timer continue"
alias off="session off"
alias reboot="session reboot"
alias lock="session lock"

# Prompt Starship pe două rânduri (configurat în ~/.config/starship.toml)
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi
