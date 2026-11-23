# Lista "nome<TAB>comando" de todos os aliases salvos (usado nos autocompletes).
function __alias_listar
    for f in $__fish_config_dir/functions/*.fish
        set -l nome (path basename -E $f)
        set -l cmd (__alias_cmd $nome); or continue
        printf '%s\t%s\n' $nome $cmd
    end
end
