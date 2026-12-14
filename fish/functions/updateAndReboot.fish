function updateAndReboot --wraps='up && reboot' --wraps='update && reboot' --description 'alias updateAndReboot=up && reboot'
    up && reboot $argv
end
