function aliasClean --description 'Remove aliases de cd que apontam pra pastas que não existem mais (-y: sem perguntar)'
    set -l mortos

    for linha in (__alias_listar)
        set -l nome (string split -m1 \t -- $linha)[1]
        set -l cmd (string split -m1 \t -- $linha)[2]
        set -l pasta (string match -r -g -- '^cd (.+)$' $cmd); or continue
        set pasta (string unescape -- $pasta; or echo $pasta)
        if not test -d $pasta
            set -a mortos $nome
            printf '  %-20s %s\n' $nome $pasta
        end
    end

    if test (count $mortos) -eq 0
        echo "Nenhum alias quebrado 🎉"
        return 0
    end

    if not contains -- -y $argv
        read -l -P "Remover esses "(count $mortos)" alias? [s/N] " resp
        string match -qi -r '^s' -- $resp; or return 0
    end

    aliasRm $mortos
end
