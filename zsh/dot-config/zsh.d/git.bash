bindkey -s '^Xgc' 'git commit -m ""\C-b' # Ctrl+X,g,c puts git commit -m "" into input, with cursor inside ""
alias g='git'

alias ga='git add'
alias gaa='git add --all'
alias gapa='git add --patch'

alias gap='git apply'
alias gar='git apply --reverse'

alias gb='git branch'
alias gba='git branch -a' # list local and remote
alias gbr='git branch --remote' # list remote
alias gbm='git branch -m' # rename
alias gbd='git branch -D' # delete
alias gbnm='git branch --no-merged' # list all not merged int ocurrent
# delete branches that are merged into current, protecting main:
alias gbda='git branch --merged | command grep -vE "^(\*|\s*main\s*$)" | command xargs -n 1 git branch -d'

alias gbl='git blame -b -w'

alias gbs='git bisect'
alias gbsb='git bisect bad'
alias gbsg='git bisect good'
alias gbsr='git bisect reset'
alias gbss='git bisect start'

alias gm='git commit -m'
alias gma='git commit -a -m'
alias gc='git commit -v'
alias gc!='git commit -v --amend'
alias gcn!='git commit -v --no-edit --amend'
alias gcs='git commit -S'
alias gca='git commit -v -a'
alias gca!='git commit -v -a --amend'
alias gcan!='git commit -v -a --no-edit --amend'
alias gcans!='git commit -v -a -s --no-edit --amend'
alias gco='git checkout'
alias gsw='git switch'
alias gsc='git switch -c'
alias gsm='git switch main'
alias gcf='git config --list'
alias gclean='git clean -fd'
alias gpristine='git reset --hard && git clean -dfx'

alias gcount='git shortlog -sn'
alias gcp='git cherry-pick'

# when called without args, show both staged and unstaged changes
gd() {
  if [[ $# -eq 0 ]]; then
    git diff HEAD
  else
    git diff "$@"
  fi
}
alias gdw='gd --word-diff' # shows inline, word-level changes rather than marking entire lines
alias gdf='gd --name-status' # shows only status of every file

alias gf='git fetch --all --prune'
alias gfa='git fetch --all --prune --tags'
alias gf='git fetch --all --prune --verbose'
alias gftv='git fetch --all --prune --tags --verbose'
alias gfo='git fetch origin'

alias gignore='git update-index --assume-unchanged'
alias gignored='git ls-files -v | grep "^[[:lower:]]"'
alias git-svn-dcommit-push='git svn dcommit && git push github main:svntrunk'

alias gk='\gitk --all --branches'
alias gke='\gitk --all $(git log -g --pretty=format:%h)'

alias gl='git log'
alias gls='git log --stat -p'
alias glg='git log --graph'
alias gll='git log --graph --decorate --all'
alias glm='git log --graph --max-count=10'
alias glo='git log --oneline --decorate'
alias ggc="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
alias gg="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --all"
alias ggoc='git log --oneline --decorate --graph'
alias ggo='git log --oneline --decorate --graph --all'
alias glp="_git_log_prettily"

alias gme='git merge'
alias gmeom='git merge origin/main'
alias gmt='git mergetool --no-prompt'
alias gmtvim='git mergetool --no-prompt --tool=vimdiff'
alias gmum='git merge upstream/main'

alias gra='git remote add'
alias grb='git rebase'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias grbi='git rebase -i'
alias grbm='git rebase main'
alias grbs='git rebase --skip'

alias gu='git pull'
alias guum='git pull upstream main'
alias gup='git pull --rebase'
alias gupv='git pull --rebase -v'

alias gp='git push'
alias gpd='git push --dry-run'
alias gpoat='git push origin --all && git push origin --tags'
alias gpu='git push upstream'
alias gpv='git push -v'
alias gpf='git push --force'  # Force push (use with care!)

alias gt='git tag'            # Create or list tags
alias gtd='git tag -d'        # Delete a local tag
alias gtp='git push --tags'   # Push all tags to remote

alias grh='git reset --hard'
alias gr1='git reset --soft HEAD~1' # "uncommit" last commit into staged
alias grhh='git reset --hard HEAD'

alias grmv='git remote rename'
alias grrm='git remote remove'
alias grset='git remote set-url'
alias grup='git remote update'
alias grv='git remote -v'

# Navigates your terminal to the root directory of the current Git repository.
# If you aren't inside a Git repository,
# it safely keeps you in your current directory instead of throwing an error
alias groot='cd "$(git rev-parse --show-toplevel || echo ".")"'

alias gr='git restore'
alias grs='git restore --staged'

alias gs='git status'
alias gss='git status -s' # short

alias gsh='git show'
alias gsps='git show --pretty=short --show-signature'

alias gsi='git submodule init'
alias gsu='git submodule update'

alias gst='git stash save'
alias gsta='git stash apply'
alias gstd='git stash drop'
alias gstl='git stash list'
alias gstp='git stash pop'
alias gsts='git stash show --text'

alias gts='git tag -s'
alias gtv='git tag | sort -V'

alias gwip='git add -A; git rm $(git ls-files --deleted) 2> /dev/null; git commit -m "--wip--"'
alias gunwip='git log -n 1 | grep -q -c "\-\-wip\-\-" && git reset HEAD~1'

# Clone and go in
gcl() {
  local url="$1"
  local dir="${2:-${url:t:r}}"

  git clone --recursive "$url" "$dir" && cd "$dir"
}

# pack tracked files + untracked non-ignored files (respects .gitignore, .git/info/exclude, and core.excludesFile)
gitzip() {
  local output_zip="${1:-${PWD:t}.zip}"

  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    print -u2 "Error: Current directory is not inside a Git repository."
    return 1
  fi

  rm -f -- "$output_zip"

  git ls-files -z --cached --others --exclude-standard |
    while IFS= read -r -d '' file; do
      if [[ -e "$file" && "$file" != "$output_zip" && "$file" != "./$output_zip" ]]; then
        printf '%s\n' "$file"
      fi
    done | zip -q -@ "$output_zip"

  print "Created $output_zip"
}
