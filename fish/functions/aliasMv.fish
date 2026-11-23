function aliasMv --description 'Renomeia um alias salvo'
    if test (count $argv) -ne 2
        echo "Uso: aliasMv <nome-atual> <nome-novo>"
        return 1
    end

    set -l velho $argv[1]
    set -l novo $argv[2]

    set -l cmd (__alias_cmd $velho)
    or begin
        echo "aliasMv: '$velho' não é um alias salvo" >&2
        return 1
    end

    if type -q $novo
        echo "aliasMv: '$novo' já existe ("(type -t $novo)") — escolha outro nome" >&2
        return 1
    end

    alias --save $novo "$cmd" >/dev/null; or return 1
    aliasRm $velho >/dev/null
    echo "Alias '$velho' renomeado para '$novo'"
end
