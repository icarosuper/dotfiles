function files --description 'Open a folder (default: current) in COSMIC Files'
    set -l dir .
    if test (count $argv) -gt 0
        set dir $argv[1]
    end
    cosmic-files $dir >/dev/null 2>&1 &
    disown
end
