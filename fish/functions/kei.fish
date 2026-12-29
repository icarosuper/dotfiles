function kei --description "Kei no terminal: kei [on|off|mute|unmute|status]"
    switch "$argv[1]"
        case on
            set -U kei_complain 1
        case off
            set -U kei_complain 0
        case mute
            set -U kei_voice 0
        case unmute
            set -U kei_voice 1
        case '' status
        case '*'
            echo "uso: kei [on|off|mute|unmute|status]" >&2
            return 2
    end
    echo "reclamações: "(test "$kei_complain" = 0; and echo off; or echo on)" · voz: "(test "$kei_voice" = 0; and echo off; or echo on)
end
