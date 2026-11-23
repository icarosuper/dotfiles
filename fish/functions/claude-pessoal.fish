function claude-pessoal --wraps='CLAUDE_CONFIG_DIR=~/.claude-pessoal claude' --description 'alias claude-pessoal=CLAUDE_CONFIG_DIR=~/.claude-pessoal claude'
    CLAUDE_CONFIG_DIR=~/.claude-pessoal claude $argv
end
