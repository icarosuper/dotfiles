function aliasHere --description 'Cria um alias que faz cd pra pasta atual (sem nome: usa o nome da pasta)'
    set -l pasta (pwd)

    if test (count $argv) -ge 1
        set nome $argv[1]
    else
        # nome da pasta em minúsculas, trocando o que não for letra/número/_/- por -
        set nome (path basename $pasta | string lower | string replace -ra -- '[^a-z0-9_-]+' '-' | string trim -c -)
        if test -z "$nome"
            echo "aliasHere: não consegui gerar um nome a partir de '$pasta'. Uso: aliasHere <nome>" >&2
            return 1
        end
    end

    alias --save $nome "cd "(string escape -- $pasta) >/dev/null
    echo "Alias '$nome' criado para '$pasta'"
end
