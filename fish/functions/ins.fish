function ins --wraps='shelly --noconfirm' --wraps='shelly install --noconfirm' --wraps='yay --noconfirm' --wraps='yay -S --noconfirm' --description 'alias ins=yay -S --noconfirm'
    yay -S --noconfirm $argv
end
