function un --wraps='shelly remove --noconfirm' --wraps='yay -R --noconfirm' --wraps='yay -Rns && yay -Yc' --wraps='yay -Rns' --description 'alias un=yay -Rns'
    yay -Rns $argv
end
