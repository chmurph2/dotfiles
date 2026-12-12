############################################################
## List
############################################################

# for Mac (good for dark backgrounds)
export LSCOLORS=gxfxcxdxbxegedabagacad
# for non-Mac and `tree` command (good for dark backgrounds)
# For LS_COLORS template: $ dircolors /etc/DIR_COLORS
export LS_COLORS='no=00:fi=00:di=00;36:ln=00;35:pi=40;33:so=01;35:bd=40;33;01:cd=40;33;01:or=01;05;37;41:mi=01;05;37;41:ex=00;31:'

if [[ `uname` == 'Darwin' ]]; then
  alias ls="ls -G"
else
  alias ls="ls --color=auto"
fi

alias l="ls -alh"
alias ll="l"
# long listing, hidden files, reverse sort by timestamp, human readable size
alias lt="ls -larth"

############################################################
## Git
############################################################
function gb {
  tput rmam; git branch -v $*; tput smam
}

alias g="git"
alias gc="git commit -v"
alias gca="git commit -v -a"
alias gd="git diff --color"
alias gl="git pull"
alias glr="git pull --rebase"
alias gm="git merge"
alias gmf="git merge --no-ff" # http://mislav.uniqpath.com/2013/02/merge-vs-rebase/
alias gp="git push"
alias gs="git status -sb"
alias ga="git add"
alias gg="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr)%Creset' --abbrev-commit --date=relative"
alias ggs="gg --stat"
alias gsl="git shortlog -sn"
alias gw="git whatchanged"
alias gi="git config branch.master.remote 'origin'; git config branch.master.merge 'refs/heads/master'"
alias gst="git stash"
alias gstu="git stash --include-untracked"
alias gstp="git stash pop"
alias grp="git remote prune"

if [ `which hub 2> /dev/null` ]; then
  alias git="hub"
fi
alias git-churn="git log --pretty="format:" --name-only | grep -vE '^(vendor/|$)' | sort | uniq -c | sort"

alias ggemfilelock="git checkout HEAD -- Gemfile.lock && bundle install"

# Useful report of what has been committed locally but not yet pushed to another
# branch.  Defaults to the remote origin/master.  The u is supposed to stand for
# undone, unpushed, or something.
function gu {
  local branch=$1
  if [ -z "$1" ]; then
    branch=master
  fi
  if [[ ! "$branch" =~ "/" ]]; then
    branch=origin/$branch
  fi
  local cmd="git cherry -v $branch"
  echo $cmd
  $cmd
}

function gco {
  if [ -z "$1" ]; then
    git checkout master 2>/dev/null || git checkout main 2>/dev/null || echo "Neither master nor main branch exists"
  else
    git checkout $*
  fi
}

# delete local branches whose commits are all already in the main branch
# (master/main), keeping master, main, and the currently checked-out branch.
# Pass -n to preview without deleting.
function gbdm {
  local main cur base branch unpicked dry=
  [[ "$1" == "-n" ]] && dry=1

  git fetch --prune --quiet origin

  main=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
  main=${main#origin/}
  : "${main:=master}"
  cur=$(git symbolic-ref --quiet --short HEAD)

  # compare against the remote tip so a stale local main doesn't hide merged work
  base="origin/$main"
  git rev-parse --verify --quiet "$base" >/dev/null || base="$main"

  while read -r branch; do
    case "$branch" in master|main|"$main"|"$cur") continue ;; esac
    # git cherry marks with '+' any commit lacking a patch-equivalent upstream, so
    # squash- and rebase-merged branches come back clean where --merged never does
    # squash merges with follow-up commits never match a patch, so a remote branch
    # GitHub deleted on merge counts as merged
    if [[ "$(git for-each-ref --format='%(upstream:track)' "refs/heads/$branch")" == "[gone]" ]]; then
      unpicked=0
    else
      unpicked=$(git cherry "$base" "$branch" | grep -c '^+')
    fi
    if [[ "$unpicked" -gt 0 ]]; then
      printf 'keeping %s (%d commit(s) not in %s)\n' "$branch" "$unpicked" "$base"
    elif [[ -n "$dry" ]]; then
      printf 'would delete %s\n' "$branch"
    else
      git branch -D "$branch"
    fi
  done < <(git branch --format='%(refname:short)')
}

function st {
  if [ -d ".svn" ]; then
    svn status
  else
    git status
  fi
}


############################################################
## Vagrant
############################################################

alias v='vagrant'
alias vs='v ssh'
alias vh='v halt'
alias vu='v up'
alias vb='v box'

############################################################
## MacOS
############################################################

# DNS issues got you down?
function fuckit {
  sudo networksetup -setdnsservers Wi-Fi empty
}

# Tail Puma logs
alias tlp="tail -F ~/Library/Logs/puma-dev.log"

############################################################
## Ruby
############################################################

alias r="bundle exec rake"
alias guard="bundle exec guard"

# Use: rt test_file
# Use: rt test_file:test_name_regex
# Finds a file under test/* and runs it with -n /test_name_regex/
function rt {
  FILE_HINT=`echo $1 | cut -f1 -d:`
  TEST_REGEX=`echo $1 | cut -f2 -d:`
  FILE_PATH=`find test/* -maxdepth 4 -name ${FILE_HINT}_test.rb`
  # FILE_PATH=`find spec/* -maxdepth 4 -name ${FILE_HINT}_spec.rb`
  if [ -z $FILE_PATH ];
    then
    echo Couldn\'t find file for $FILE_HINT
    return
  fi

  if [[ $1 =~ ":" ]];
    then
    echo Running $FILE_PATH -n /$TEST_REGEX/
    DISABLE_SIMPLE_COV=true bundle exec ruby -Itest $FILE_PATH -n /$TEST_REGEX/
  else
    echo Running $FILE_PATH
    DISABLE_SIMPLE_COV=true bundle exec ruby -Itest $FILE_PATH
  fi
}

alias rbenv_self_update_all='for i in $( rbenv versions --bare ); do RBENV_VERSION=$i gem update --system && echo "\n$(ruby -v) using rubygems $(gem --version)\n"; done'

############################################################
## Bundler
############################################################
function ignore_vendor_ruby {
  grep -q 'vendor/ruby' .gitignore > /dev/null
  if [[ $? -ne 0 ]]; then
    echo -e "\nvendor/ruby" >> .gitignore
  fi
}

alias b="bundle"
alias bi="b install"
alias bu="b update"
alias be="b exec"
alias bo="b open"
alias biv="bi --path vendor"
alias bil="bi --local"
alias binit="bi && bundle package && ignore_vendor_ruby"

############################################################
## Heroku
############################################################
# Kudos to @rmm5t for this approach
function heroku_command {
  if [ -z "$*" ]; then
    echo "run console"
  else
    echo "$*"
  fi
}

function hstaging {
  heroku `heroku_command $*` --remote staging
}

function hproduction {
  heroku `heroku_command $*` --remote production
}

alias deploy_hproduction='hproduction maintenance:on && git push production && hproduction run rake db:migrate && hproduction maintenance:off'
alias deploy_hstaging='hstaging maintenance:on && git push staging && hstaging run rake db:migrate && hstaging maintenance:off'

############################################################
## Rails
############################################################

alias ss="spring status && echo && spring stop"
alias tl="tail -F log/development.log"
alias ttr="touch tmp/restart.txt"

 ############################################################
 ## Docker
 ############################################################

 alias d="docker"
 alias dpa=" d ps -a"

 ############################################################
 ## Claude Code
 ############################################################

# alias claude="claude --chrome" # probably not needed, just set via /chrome

############################################################
## Miscellaneous
############################################################

if [ -f /Applications/Emacs.app/Contents/MacOS/Emacs ]; then
  alias emacs='/Applications/Emacs.app/Contents/MacOS/Emacs'
fi

export GREP_COLOR="1;37;41"
alias grep="grep --color=auto"
alias wgeto="wget -q -O -"
alias sha1="openssl dgst -sha1"
alias sha2="openssl dgst -sha256"
alias b64="openssl enc -base64"
alias pretty_json="python -mjson.tool" # Usage: echo '{"json":"obj"}' | pretty_json
alias flushdns='dscacheutil -flushcache'
alias whichliniux='uname -a; cat /etc/*release; cat /etc/issue'
alias rm="rm -iv"
alias psg='ps aux|grep '

# make a dir and enter it (or make a set of dirs and enter the last one)
function mcd {
  mkdir -p "${@}" && cd "${1}";
}

# instant web server in current directory
function serve {
  local port=$1
  : ${port:=3000}
  ruby -rwebrick -e"s = WEBrick::HTTPServer.new(:Port => $port, :DocumentRoot => Dir.pwd, :MimeTypes => WEBrick::HTTPUtils::load_mime_types('/etc/apache2/mime.types')); trap(%q(INT)) { s.shutdown }; s.start"
}
############################################################
