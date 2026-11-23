# Imprime o comando de um alias salvo; falha se o nome não for um alias.
function __alias_cmd --argument-names nome
    set -l arquivo $__fish_config_dir/functions/$nome.fish
    test -f $arquivo; or return 1
    # alias --save grava: --description 'alias nome=cmd' (versões antigas: 'alias nome cmd')
    set -l desc (string match -r -g -- "--description (?:'|\")alias \Q$nome\E[= ](.*?)(?:'|\")(?: |\$)" (head -1 $arquivo))
    or return 1
    printf '%s\n' $desc
end
