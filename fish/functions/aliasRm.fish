function aliasRm --description 'Remove um ou mais aliases salvos'
    if test (count $argv) -eq 0
        echo "Uso: aliasRm <nome> [nome...]"
        return 1
    end

    set -l dir $__fish_config_dir/functions
    set -l status_final 0

    for nome in $argv
        if not test -f $dir/$nome.fish
            echo "aliasRm: '$nome' não existe em $dir" >&2
            set status_final 1
        else if not __alias_cmd $nome >/dev/null
            echo "aliasRm: '$nome' é uma função, não um alias — não removi" >&2
            set status_final 1
        else
            rm -- $dir/$nome.fish
            functions --erase $nome
            echo "Alias '$nome' removido"
        end
    end

    return $status_final
end
