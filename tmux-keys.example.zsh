
left_status=''
tmux_keys_script=${0:A}

function unbind_keys() {
  tmux unbind-key -n F1
  tmux unbind-key -n F2
  tmux unbind-key -n F3
  tmux unbind-key -n F4
  tmux unbind-key -n F5
  tmux unbind-key -n F6
  tmux unbind-key -n F7
  tmux unbind-key -n F8
  tmux unbind-key -n F9
  tmux unbind-key -n F10
  tmux unbind-key -n F11
  tmux unbind-key -n F12
}

function create_key() {
  display_message=''
  if [ "$6" = 'true' ]; then
    display_message="display -d 200 '#[fill=colour0 bg=colour${5} align=centre] ${2} '"
  fi

  tmux_action=''
  escaped_action=${3//\\/\\\\}
  escaped_action=${escaped_action//\"/\\\"}
  escaped_action=${escaped_action//\$/\\\$}

  if [ "$4" = "view" ]; then
    tmux_action="run-shell 'zsh $tmux_keys_script $3'"
  elif [ "$4" = "insert" ]; then
    tmux_action="send-keys \"$escaped_action\""
  elif [ "$4" = "exec" ]; then
    tmux_action="send-keys \"$escaped_action\" C-m"
  elif [ "$4" = "popup" ]; then
    tmux_action="display-popup -d '#{pane_current_path}' -w '80%' -h '80%' -- \"$escaped_action\""
  elif [ "$4" = "tmux" ]; then
    tmux_action="$3"
  fi

  if [ "$display_message" = "" ]; then
    tmux bind-key -n F${1} "$tmux_action"
  else
    tmux bind-key -n F${1} "$display_message ; $tmux_action"
  fi
}

function set_status() {
  tmux set -g status-right "$left_status"
}


a02c83a7dbd96295beaefb72c2bee2de_view() {
  unbind_keys

  create_key 1 "←" 'previous-window' 'tmux' 2 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour2,fg=colour0,bold] ← #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "→" 'next-window' 'tmux' 2 false
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour2,fg=colour0,bold] → #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "System" 'a45da96d0bf6575970f2d27af22be28a_view' 'view' 13 false
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour13,fg=colour0,bold] System #[fg=default,bg=default]"
  left_status+=' '
  create_key 4 "Git" '0bcc70105ad279503e31fe7b3f47b665_view' 'view' 10 false
  left_status+="#[bg=colour8,fg=colour15,bold] 4 #[bg=colour10,fg=colour0,bold] Git #[fg=default,bg=default]"
  left_status+=' '
  create_key 5 "Python" 'a7f5f35426b927411fc9231b56382173_view' 'view' 9 false
  left_status+="#[bg=colour8,fg=colour15,bold] 5 #[bg=colour9,fg=colour0,bold] Python #[fg=default,bg=default]"
  left_status+=' '
  create_key 6 "NPM" '00a5cdc4be82fd4ba549d52988ef9e14_view' 'view' 5 false
  left_status+="#[bg=colour8,fg=colour15,bold] 6 #[bg=colour5,fg=colour0,bold] NPM #[fg=default,bg=default]"
  left_status+=' '
  create_key 7 "ZPM" '3517978753cf2043f2a652b3c9d7b524_view' 'view' 3 false
  left_status+="#[bg=colour8,fg=colour15,bold] 7 #[bg=colour3,fg=colour0,bold] ZPM #[fg=default,bg=default]"
  left_status+=' '
  create_key 8 "Docker" 'c5fd214cdd0d2b3b4272e73b022ba5c2_view' 'view' 14 false
  left_status+="#[bg=colour8,fg=colour15,bold] 8 #[bg=colour14,fg=colour0,bold] Docker #[fg=default,bg=default]"
  left_status+=' '
  create_key 9 "Ops" '526bb9ac8b1b62d0e97d02ee2ff71de0_view' 'view' 1 false
  left_status+="#[bg=colour8,fg=colour15,bold] 9 #[bg=colour1,fg=colour0,bold] Ops #[fg=default,bg=default]"

  set_status
}

0bcc70105ad279503e31fe7b3f47b665_view() {
  unbind_keys

  create_key 1 "Main" 'a02c83a7dbd96295beaefb72c2bee2de_view' 'view' 12 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour12,fg=colour0,bold] Main #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "Git Status" 'git status' 'popup' 5 true
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour5,fg=colour0,bold] Git Status #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "Git Branch" 'git branch' 'popup' 4 true
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour4,fg=colour0,bold] Git Branch #[fg=default,bg=default]"

  set_status
}

a7f5f35426b927411fc9231b56382173_view() {
  unbind_keys

  create_key 1 "Main" 'a02c83a7dbd96295beaefb72c2bee2de_view' 'view' 12 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour12,fg=colour0,bold] Main #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "pip install" 'pip install' 'popup' 1 true
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour1,fg=colour0,bold] pip install #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "Python CLI" 'python' 'exec' 6 true
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour6,fg=colour0,bold] Python CLI #[fg=default,bg=default]"

  set_status
}

00a5cdc4be82fd4ba549d52988ef9e14_view() {
  unbind_keys

  create_key 1 "Main" 'a02c83a7dbd96295beaefb72c2bee2de_view' 'view' 12 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour12,fg=colour0,bold] Main #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "NPM list" 'npm ls | less' 'popup' 5 true
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour5,fg=colour0,bold] NPM list #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "NPM Install" 'npm i' 'popup' 1 true
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour1,fg=colour0,bold] NPM Install #[fg=default,bg=default]"
  left_status+=' '
  create_key 4 "Dev" 'npm run dev' 'popup' 6 true
  left_status+="#[bg=colour8,fg=colour15,bold] 4 #[bg=colour6,fg=colour0,bold] Dev #[fg=default,bg=default]"

  set_status
}

3517978753cf2043f2a652b3c9d7b524_view() {
  unbind_keys

  create_key 1 "Main" 'a02c83a7dbd96295beaefb72c2bee2de_view' 'view' 12 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour12,fg=colour0,bold] Main #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "Upgrade Plugins" 'zpm upgrade' 'popup' 10 true
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour10,fg=colour0,bold] Upgrade Plugins #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "Clean Cache" 'zpm clean' 'popup' 5 true
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour5,fg=colour0,bold] Clean Cache #[fg=default,bg=default]"
  left_status+=' '
  create_key 4 "Readme" 'zpm readme' 'popup' 6 true
  left_status+="#[bg=colour8,fg=colour15,bold] 4 #[bg=colour6,fg=colour0,bold] Readme #[fg=default,bg=default]"

  set_status
}

a45da96d0bf6575970f2d27af22be28a_view() {
  unbind_keys

  create_key 1 "Main" 'a02c83a7dbd96295beaefb72c2bee2de_view' 'view' 12 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour12,fg=colour0,bold] Main #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "$(_tmux_uname)" 'neofetch' 'popup' 3 true
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour3,fg=colour0,bold] $(_tmux_uname) #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "$(_tmux_myip)" 'ip addr' 'popup' 1 true
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour1,fg=colour0,bold] $(_tmux_myip) #[fg=default,bg=default]"
  left_status+=' '
  create_key 4 "Menu" 'b61541208db7fa7dba42c85224405911_view' 'view' 4 false
  left_status+="#[bg=colour8,fg=colour15,bold] 4 #[bg=colour4,fg=colour0,bold] Menu #[fg=default,bg=default]"

  set_status
}

c5fd214cdd0d2b3b4272e73b022ba5c2_view() {
  unbind_keys

  create_key 1 "Main" 'a02c83a7dbd96295beaefb72c2bee2de_view' 'view' 12 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour12,fg=colour0,bold] Main #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "Docker PS" 'docker ps' 'popup' 6 true
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour6,fg=colour0,bold] Docker PS #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "Docker Images" 'docker images' 'popup' 11 true
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour11,fg=colour0,bold] Docker Images #[fg=default,bg=default]"
  left_status+=' '
  create_key 4 "Compose Up" 'docker compose up' 'popup' 13 true
  left_status+="#[bg=colour8,fg=colour15,bold] 4 #[bg=colour13,fg=colour0,bold] Compose Up #[fg=default,bg=default]"

  set_status
}

526bb9ac8b1b62d0e97d02ee2ff71de0_view() {
  unbind_keys

  create_key 1 "Main" 'a02c83a7dbd96295beaefb72c2bee2de_view' 'view' 12 false
  left_status+="#[bg=colour8,fg=colour15,bold] 1 #[bg=colour12,fg=colour0,bold] Main #[fg=default,bg=default]"
  left_status+=' '
  create_key 2 "Top" 'top' 'popup' 10 true
  left_status+="#[bg=colour8,fg=colour15,bold] 2 #[bg=colour10,fg=colour0,bold] Top #[fg=default,bg=default]"
  left_status+=' '
  create_key 3 "Disk Usage" 'df -h' 'popup' 14 true
  left_status+="#[bg=colour8,fg=colour15,bold] 3 #[bg=colour14,fg=colour0,bold] Disk Usage #[fg=default,bg=default]"
  left_status+=' '
  create_key 4 "Journalctl" 'journalctl -xe' 'popup' 5 true
  left_status+="#[bg=colour8,fg=colour15,bold] 4 #[bg=colour5,fg=colour0,bold] Journalctl #[fg=default,bg=default]"

  set_status
}


case $1 in
		a02c83a7dbd96295beaefb72c2bee2de_view) a02c83a7dbd96295beaefb72c2bee2de_view ;;
		0bcc70105ad279503e31fe7b3f47b665_view) 0bcc70105ad279503e31fe7b3f47b665_view ;;
		a7f5f35426b927411fc9231b56382173_view) a7f5f35426b927411fc9231b56382173_view ;;
		00a5cdc4be82fd4ba549d52988ef9e14_view) 00a5cdc4be82fd4ba549d52988ef9e14_view ;;
		3517978753cf2043f2a652b3c9d7b524_view) 3517978753cf2043f2a652b3c9d7b524_view ;;
		a45da96d0bf6575970f2d27af22be28a_view) a45da96d0bf6575970f2d27af22be28a_view ;;
		c5fd214cdd0d2b3b4272e73b022ba5c2_view) c5fd214cdd0d2b3b4272e73b022ba5c2_view ;;
		526bb9ac8b1b62d0e97d02ee2ff71de0_view) 526bb9ac8b1b62d0e97d02ee2ff71de0_view ;;
    *) a02c83a7dbd96295beaefb72c2bee2de_view
esac
