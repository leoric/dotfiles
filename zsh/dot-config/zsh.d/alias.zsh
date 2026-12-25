alias alais='alias'
alias vim='nvim'
alias vi='nvim'
alias h='history'
alias df='df -h'
alias du='du -h'
alias cal='cal -m' # calendar shows month

alias hsync=' fc -RI'
alias reload='exec zsh'

alias doc='tldr'
alias dv='yt-dlp'
alias fp='ffprobe'

alias tm='tmux'
alias tma='tm att -t'
alias tmaa='tm att -t 0'

alias md='mkdir -p'
alias rd='rmdir' # removes empty dirs only

alias _='sudo ' # space is for recursive alias expnasion
alias please='sudo ' # space is for recursive alias expnasion
alias cpr='cp -R'
alias cps='_ cp -R'
alias rms='_ rm -r'
alias mvs='_ mv'
alias vis='_ vi '

# eza aliases
alias eza='eza --git --icons --color=auto --classify=auto --color-scale=all'
alias l='eza -la'
alias ls='eza -la --sort=date'
alias ll='eza -A'
alias la='eza -a'
alias l1='eza -1'
alias lg='ls | rg'
alias lo='eza -l@' # special attributes
alias lt='eza -la -T' # tree
alias t='eza -T' # short tree

alias psa='ps afux'
alias psg='ps aux | rg'
alias ag='alias | rg'

# OS-specific
if [[ "$OSTYPE" == linux* ]]; then
    alias open='xdg-open'
    if (( $+commands[wl-paste] )); then
        alias pbcopy='wl-copy'
        alias pbpaste='wl-paste'
    elif (( $+commands[xclip] )); then
        alias pbcopy='xclip -selection clipboard'
        alias pbpaste='xclip -o -selection clipboard'
    fi
fi

if (( $+commands[bat] )); then
    alias cat='bat'
elif (( $+commands[batcat] )); then
    alias cat='batcat'
fi

## Package managers
if (( $+commands[brew] )); then
    alias b='brew'
    alias bi='brew install'
    alias br='brew remove'
    alias bd='brew doctor'
    alias bc='brew cleanup --prune=all'
elif (( $+commands[apt] )); then
    alias apti='_ apt install'
    alias aptu='_ apt update'
    alias aptr='_ apt remove'
    alias apta='_ apt autoremove'
    alias aptp='_ apt purge'
elif (( $+commands[pacman] )); then
    alias paci='_ pacman -S'
    alias pacu='_ pacman -Syu'
    alias pacr='_ pacman -Rns'
    alias pacs='pacman -Ss'
    alias pacq='pacman -Qs'
    alias pacc='_ pacman -Sc'
    # Remove orphaned packages (equivalent to apt autoremove)
    alias paca='pacman -Qtdq | _ pacman -Rns -'
    if (( $+commands[yay] )); then
        alias yayi='_ yay -S'
        alias yayu='_ yay -Syu'
        alias yayr='_ yay -Rns'
        alias yays='yay -Ss'
        alias yayq='yay -Qs'
        alias yayc='_ yay -Sc'
        # Remove orphaned packages (equivalent to apt autoremove)
        alias yaya='yay -Qtdq | _ yay -Rns -'
    fi
fi


alias mmv='noglob zmv -W' # `mmv *.jpg *.jpeg`, while zmv is `zmv '(*) - (*).png' '$2 - $1.png'`

alias -g M='|more'
alias -g L='|less'
alias -g H='|head'
alias -g T='|tail'
alias -g N='2>/dev/null'
alias -g G='|rg'
alias -g GI='|rg -i'
alias -g GN='|rg -n'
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

alias ffmpeg='ffmpeg -hide_banner -loglevel error'
alias ffprobe='ffprobe -hide_banner'

# Global python environment
alias venv='source $PYTHON_DEFAULT_VENV/bin/activate'
