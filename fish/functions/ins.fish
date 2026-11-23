function ins --wraps='shelly --noconfirm' --wraps='shelly install --noconfirm' --wraps='yay --noconfirm' --wraps='yay -S --noconfirm' --description 'alias ins=yay --noconfirm'
    yay --noconfirm $argv
end
