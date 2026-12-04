_chart_docs_completions() {
  local cur=${COMP_WORDS[COMP_CWORD]}
  local prev=${COMP_WORDS[COMP_CWORD-1]}

  if [[ "$prev" == "--chart" ]]; then
    COMPREPLY=($(compgen -W "$(ls charts 2>/dev/null)" -- "$cur"))
  elif [[ "$cur" == -* ]]; then
    COMPREPLY=($(compgen -W "--chart --help" -- "$cur"))
  else
    COMPREPLY=($(compgen -W "generate check" -- "$cur"))
  fi
}

complete -F _chart_docs_completions chart-docs.sh scripts/chart-docs.sh
