function _desktop_theme_prompt() {
    local config="${XDG_STATE_HOME:-$HOME/.local/state}/desktop-theme/current/prompt.omp.json"
    if [[ ! -r $config ]]; then
        config="$HOME/Documents/config/oh-my-posh/themes/catppuccin.omp.json"
    fi
    config=${config:A}
    [[ $config != ${_desktop_theme_prompt_config:-} ]] || return 0

    local init
    init=$(oh-my-posh init zsh --config "$config") || return 0
    eval "$init" || return 0
    typeset -g _desktop_theme_prompt_config=$config
}

typeset -a precmd_functions
precmd_functions=(_desktop_theme_prompt ${precmd_functions:#_desktop_theme_prompt})
_desktop_theme_prompt
