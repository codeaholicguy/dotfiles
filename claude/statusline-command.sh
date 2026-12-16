#!/bin/sh
input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
model=$(echo "$input" | jq -r '.model.display_name // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Effort level, falling back to output style name
effort=$(echo "$input" | jq -r '.effort.level // empty')
if [ -z "$effort" ]; then
  effort=$(echo "$input" | jq -r '.output_style.name // empty')
fi

# Full path with ~ substitution for home directory
dir_str=""
if [ -n "$cwd" ]; then
  home="$HOME"
  case "$cwd" in
    "$home"*) dir_str="~${cwd#$home}" ;;
    *)        dir_str="$cwd" ;;
  esac
fi

# Git branch (skip optional locks)
branch_str=""
if [ -n "$cwd" ] && [ -d "$cwd" ]; then
  branch=$(GIT_OPTIONAL_LOCKS=0 git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    branch_str="($branch)"
  fi
fi

# Model
model_str=""
if [ -n "$model" ]; then
  model_str="[$model]"
fi

# Effort / output style
effort_str=""
if [ -n "$effort" ]; then
  effort_str="{$effort}"
fi

# Context used %
ctx_str=""
if [ -n "$used" ]; then
  ctx_str="ctx:$(printf '%.0f' "$used")%"
fi

# Colors matching dracula theme:
#   bold blue for cwd, yellow for model, magenta for effort,
#   cyan for git branch, pink/magenta for context
printf "\033[1;34m%s\033[0m \033[0;33m%s\033[0m \033[0;35m%s\033[0m \033[0;36m%s\033[0m \033[0;35m%s\033[0m" \
  "$dir_str" "$model_str" "$effort_str" "$branch_str" "$ctx_str"
