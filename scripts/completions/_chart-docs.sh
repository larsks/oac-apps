#compdef chart-docs.sh

_chart_docs() {
  _arguments \
    '1:command:(generate check)' \
    '*--chart[limit to one chart]:chart:( $(ls charts 2>/dev/null) )' \
    '(-h --help)'{-h,--help}'[show help]'
}

_chart_docs "$@"
