function up --wraps='shelly --noconfirm' --wraps='yay --noconfirm' --description 'alias up=yay --noconfirm'
    yay --noconfirm $argv
end
