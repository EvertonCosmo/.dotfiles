function wt --description "select a git worktree"
  set -l dir (git worktree list | fzf --height=40% --reverse | awk '{print $1}')
  if test -n "$dir"
    cd "$dir"
  end 
end
