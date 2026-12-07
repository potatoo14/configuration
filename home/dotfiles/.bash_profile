# run bashrc first to setup the environment
[[ -f ~/.bashrc ]] && . ~/.bashrc

# deadlockrun
if uwsm check may-start; then
  exec uwsm start start-hyprland
fi
