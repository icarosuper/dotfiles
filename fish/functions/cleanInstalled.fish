function cleanInstalled --wraps="alias clean 'yay -Yc --noconfirm'" --description "alias cleanInstalled=alias clean 'yay -Yc --noconfirm'"
    alias clean 'yay -Yc --noconfirm' $argv
end
