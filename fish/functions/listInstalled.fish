function listInstalled --wraps="pacman -Qeq | expac --timefmt='%Y-%m-%d %H:%M' '%l\\t%n' - | sort -n" --description "alias listInstalled=pacman -Qeq | expac --timefmt='%Y-%m-%d %H:%M' '%l\\t%n' - | sort -n"
    pacman -Qeq | expac --timefmt='%Y-%m-%d %H:%M' '%l\t%n' - | sort -n $argv
end
