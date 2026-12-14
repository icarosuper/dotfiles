function untar --description 'descompacta arquivo .tar.xz'
    if test (count $argv) -eq 0
        echo "Uso: untar arquivo.tar.xz"
        return 1
    end
    tar -xJf $argv
end
