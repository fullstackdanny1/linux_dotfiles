# Bash dotfiles environment, aliases and functions
# Source-uit din ~/.bashrc

# Adaugă ~/.local/bin și directorul bin din repo în PATH dacă nu există deja
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
case ":$PATH:" in
  *":$HOME/linux_dotfiles/bin:"*) ;;
  *) export PATH="$HOME/linux_dotfiles/bin:$PATH" ;;
esac

# Variabile de mediu
export EDITOR="hx"
export VISUAL="hx"
export TIMEWARRIORDB="$HOME/Sync/timewarrior"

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
