function fish_prompt --description 'Pure com linhas de circuito (tema da Kei)'
    set -l codes $pipestatus
    set -g pure_symbol_prompt ▮▮
    test $codes[-1] -ne 0; and set -g pure_symbol_prompt ▮▯

    if contains -- --final-rendering $argv
        echo -e -n (_pure_prompt_transient $codes[-1])
        echo -e -n (_pure_prompt_ending)
        return
    end

    set -l trace (set_color 9c7a8b)
    set -l n (set_color normal)
    set -l fail
    test $codes[-1] -ne 0; and set fail " $trace──"(set_color ff5470)" exit $codes[-1]"
    echo -e "$trace┌─● $n"(_pure_prompt_first_line)"$fail$n"
    _pure_place_iterm2_prompt_mark
    echo -e -n "$trace└──○ $n"(_pure_prompt $codes)
    echo -e -n (_pure_prompt_ending)
    set _pure_fresh_session false
end
