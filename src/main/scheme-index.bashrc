
export PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)/bin:$PATH"

function _scheme-index.bash_complete
{
    declare -r word="${COMP_WORDS[${COMP_CWORD}]}"

    if [[ ${COMP_CWORD} == 1 ]]; then
        COMPREPLY=($(compgen -W '-h --help -l --list -g --generate-imports -s --search-library' -- "${word}"))
    fi
}

complete -F _scheme-index.bash_complete scheme-index

