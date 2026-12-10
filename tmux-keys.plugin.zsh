# Standarized $0 handling, following:
# https://zdharma-continuum.github.io/Zsh-100-Commits-Club/Zsh-Plugin-Standard.html
0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

if [[ -z "${TMUX}" ]]; then
  return 0
fi

() {
  local plugin_dir="$1"
  local dir=${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-$UID}
  [[ -d $dir ]] || command mkdir -m 700 -p -- "$dir"
  [[ -O $dir && ! -L $dir ]] || return

  local cache="$dir/tmux-keys.zsh"
  local -a candidates=(
    "${XDG_CONFIG_HOME:-${HOME}/.config}/tmux/keys.yaml"
    "${HOME}/.tmux/keys.yaml"
    "${HOME}/.tmux-keys.yaml"
  )
  local config candidate
  for candidate in $candidates; do
    if [[ -e $candidate ]]; then
      config=$candidate
      break
    fi
  done

  if [[ -z $config ]]; then
    config=$candidates[1]
    command mkdir -p -- "${config:h}"
    command cp -- "$plugin_dir/tmux-keys.example.yaml" "$config"
  fi

  if [[ -f $cache && $cache -nt $config && $cache -nt "$plugin_dir/generate.py" ]]; then
    source "$cache"
  elif TMUX_KEYS_CONFIG=$config TMUX_KEYS_CACHE=$cache python3 "$plugin_dir/generate.py"; then
    source "$cache"
  else
    # Not cached, so generation is retried on the next start
    source "$plugin_dir/tmux-keys.example.zsh"
  fi
} "${0:h}"
