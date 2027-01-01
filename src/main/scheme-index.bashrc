
export PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)/bin:$PATH"

function _scheme-index.bash_complete
{
    declare -r word="${COMP_WORDS[${COMP_CWORD}]}"

    if [[ ${COMP_CWORD} == 1 ]]; then
        COMPREPLY=($(compgen -W '-h --help -f --find -l --list -r --reverse -g --generate-imports' -- "${word}"))
    fi
}

complete -F _scheme-index.bash_complete scheme-index

