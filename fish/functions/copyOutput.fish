function copyOutput --description 'copy stdin or file to clipboard'
    if test (count $argv) -gt 0; and test -f $argv[1]
        wl-copy < $argv[1]
    else
        wl-copy $argv
    end
end
