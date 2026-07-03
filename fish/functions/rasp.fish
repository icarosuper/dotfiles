function rasp --wraps='ssh icaro@Raspberry.local' --description 'alias rasp=ssh icaro@Raspberry.local'
    ssh icaro@Raspberry.local $argv
end
