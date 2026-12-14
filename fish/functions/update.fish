function update --wraps='sudo cachyos-rate-mirrors && sudo pacman -Syu' --wraps='yay --noconfirm' --description 'alias update yay --noconfirm'
    yay --noconfirm $argv
end
