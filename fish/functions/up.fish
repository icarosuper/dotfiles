function up --wraps='yay --noconfirm && hyprpm update' --description 'alias up=yay --noconfirm && hyprpm update'
    yay --noconfirm && hyprpm update $argv
end
