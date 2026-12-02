#! bash oh-my-bash.module
# Oh My Bash! theme "devcontainers": the prompt of the bash theme of common-utils (scripts/bash_theme_snippet.sh),
# which is also the one of its "devcontainers" theme for Oh My Zsh!:
#   user ➜ directory (branch ✗) $
# The arrow is red when the last command failed. Set `git config devcontainers-theme.hide-status 1` to hide the branch,
# and `git config devcontainers-theme.show-dirty 1` to show the ✗ of a dirty repository.

export PROMPT_DIRTRIM=4

function _omb_theme_PROMPT_COMMAND() {
    local exit_code=$?
    local green='\[\033[0;32m\]' cyan='\[\033[0;36m\]' reset='\[\033[0m\]'
    local red_bold='\[\033[1;31m\]' yellow_bold='\[\033[1;33m\]' blue_bold='\[\033[1;34m\]'
    local userpart arrow gitpart="" branch

    if [ -n "${GITHUB_USER:-}" ]; then
        userpart="${green}@${GITHUB_USER} "
    else
        userpart="${green}\u "
    fi

    if [ "${exit_code}" -ne 0 ]; then
        arrow="${red_bold}➜"
    else
        arrow="${reset}➜"
    fi

    if [ "$(git config --get devcontainers-theme.hide-status 2>/dev/null)" != 1 ] && [ "$(git config --get codespaces-theme.hide-status 2>/dev/null)" != 1 ]; then
        branch="$(git --no-optional-locks symbolic-ref --short HEAD 2>/dev/null || git --no-optional-locks rev-parse --short HEAD 2>/dev/null)"
        if [ -n "${branch}" ]; then
            gitpart="${cyan}(${red_bold}${branch}"
            if [ "$(git config --get devcontainers-theme.show-dirty 2>/dev/null)" = 1 ] && \
                git --no-optional-locks ls-files --error-unmatch -m --directory --no-empty-directory -o --exclude-standard ":/*" > /dev/null 2>&1; then
                gitpart+=" ${yellow_bold}✗"
            fi
            gitpart+="${cyan}) "
        fi
    fi

    PS1="${userpart}${arrow} ${blue_bold}\w ${gitpart}${reset}\$ "
}

_omb_util_add_prompt_command _omb_theme_PROMPT_COMMAND
