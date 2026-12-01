# Bash dotfiles environment, aliases and functions
# Source-uit din ~/.bashrc

# Previne încărcarea dublă dacă ~/.bashrc.d/* e deja parcurs
[ -n "${_N4R77_DOTFILES_LOADED:-}" ] && return 0
_N4R77_DOTFILES_LOADED=1

# Adaugă ~/.local/bin, profilul Nix și directorul bin din repo în PATH dacă nu există deja
for _p in \
  "$HOME/.nix-profile/bin" \
  "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/home-manager/home-path/bin" \
  "$HOME/linux_dotfiles/bin" \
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

export HISTCONTROL=ignoredups:erasedups

# Aliasuri
alias wifi="impala"
alias bt="bluetui"
alias audio="wiremix"
alias sysmon="btop"
alias track="timer start"
alias untrack="timer stop"
alias retrack="timer continue"
alias off="session off"
alias reboot="session reboot"
alias logout="session logout"
alias lock="session lock"

# Funcție sleep: fără argumente suspendă sistemul; cu argumente funcționează normal
sleep() {
  if [ $# -eq 0 ]; then
    session suspend
  else
    command sleep "$@"
  fi
}

# Prompt Starship pe două rânduri (configurat în ~/.config/starship.toml)
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi
