function updateAndPoweroff --wraps='up && poweroff' --wraps='update && poweroff' --description 'alias updateAndPoweroff=up && poweroff'
    up && poweroff $argv
end
