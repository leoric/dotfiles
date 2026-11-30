alias alais='alias'
alias ag='alias | grep'
alias vim='nvim'
alias vi='nvim'
alias h='history'
alias df='df -h'
alias du='du -h'
alias cal='cal -m' # calendar shows month

alias find='fd'
alias grep='rg'

alias tm='tmux'
alias tma='tm att -t'
alias tmaa='tm att -t 0'

alias psa='ps afux'
alias psg='ps aux | grep'

alias md='mkdir -p'
alias rd='rmdir' # removes empty dirs only

alias _='sudo ' # space is for recursive alias expnasion
alias please='sudo ' # space is for recursive alias expnasion
alias cpr='cp -r'
alias cps='_ cp -r'
alias rms='_ rm -r'
alias mvs='_ mv'
alias vis='_ vi '

# eza aliases
alias eza='eza --git --icons --color=auto --classify=auto --color-scale=all'
alias ls='eza'
alias l='ls -la'
alias ll='ls -A'
alias la='ls -a'
alias l1='ls -1'
alias lo='eza -l@' # special attributes
alias lt='eza -la -T' # tree
alias t='eza -T' # short tree

alias lg='la | rg -d 1' # equals to `la | grep`

case "$OSTYPE" in
    darwin*)
        alias bi='brew install'
        alias br='brew remove'
        alias bd='brew doctor'
        alias bc='brew cleanup --prune=all'
        ;;

    linux*)
        if [[ -r /etc/os-release ]]; then
            # Read os-release in a subshell so its variables (NAME, ID, etc.) don't pollute your shell
            distro_id=$(. /etc/os-release && echo "$ID $ID_LIKE")
        fi

        case "$distro_id" in
            *ubuntu*|*debian*)
                alias apti='_ apt install'
                alias aptu='_ apt update'
                alias aptr='_ apt remove'
                alias apta='_ apt autoremove'
                alias aptp='_ apt purge'
                ;;

            *arch*|*garuda*)
                alias paci='_ pacman -S'
                alias pacu='_ pacman -Syu'
                alias pacr='_ pacman -Rns'
                alias pacs='pacman -Ss'
                alias pacq='pacman -Qs'
                alias pacc='_ pacman -Sc'
                # Remove orphaned packages (equivalent to apt autoremove)
                alias paca='pacman -Qtdq | _ pacman -Rns -'
                ;;
        esac
        unset distro_id
        ;;
esac

alias fp='ffprobe'
alias dv='yt-dlp'

alias mmv='noglob zmv -W' # `mmv *.jpg *.jpeg`, while zmv is `zmv '(*) - (*).png' '$2 - $1.png'`

alias -g F='--filter'
alias -g T='--testdox'
alias -g M='|more'
alias -g L='|less'
alias -g H='|head'
alias -g T='|tail'
alias -g N='2>/dev/null'
alias -g G='|grep'
alias -g GI='|grep -i'
alias -g GN='|grep -n'
alias -g S='|sort'
alias -g SU='|sort -u'
alias -g C='|pbcopy' # copy to clipboard

alias -g KU='| iconv -c -f koi8r -t utf8'
alias -g CU='| iconv -c -f cp1251 -t utf8'
alias -g UK='| iconv -c -f utf8 -t koi8r'
alias -g UC='| iconv -c -f utf8 -t cp1251'

alias -s yaml='bat --language=yaml'
alias -s toml='bat --language=toml'
alias -s json='jless'
alias -s md='glow'
alias -s mp4='open'
alias -s mkv='open'
alias -s png='open'
alias -s jpg='open'
alias -s jpeg='open'
alias -s webp='open'
alias -s avif='open'

#
if [[ "$OSTYPE" == linux* ]]; then
    if (( $+commands[wl-paste] )); then
        alias pbpaste='wl-paste'
    elif (( $+commands[xclip] )); then
        alias pbpaste='xclip -o -selection clipboard'
    fi
fi

# Global python environment
alias venv='source $PYTHON_DEFAULT_VENV/bin/activate'

# Open Sublime Text
if [[ -x "/Applications/Sublime Text.app/Contents/SharedSupport/bin/subl" ]]; then
    subl() {
        "/Applications/Sublime Text.app/Contents/SharedSupport/bin/subl" "$@"
    }
fi

# Change dir and list
cl() {
    cd "$@" && l
}
