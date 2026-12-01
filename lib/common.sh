
#!/usr/bin/env bash

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    echo "This file must be sourced."
    exit 1
fi

require_command() {
    local cmd="$1"

    if ! command -v "$cmd" >/dev/null 2>&1; then
        error "Missing dependency: $cmd"
        return 1
    fi
}

require_git() {
    require_command git
}

require_ssh() {
    require_command ssh
    require_command ssh-keygen
}

validate_email() {
    local email="$1"

    [[ "$email" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ ]]
}

validate_profile() {
    local profile="$1"

    [[ "$profile" =~ ^[a-zA-Z0-9_-]+$ ]]
}

confirm() {
    local answer

    read -r -p "$1 [y/N]: " answer

    [[ "$answer" =~ ^[Yy]$ ]]
}

is_wsl() {
    grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null
}

ensure_directory() {
    local directory="$1"
    local permissions="${2:-700}"

    mkdir -p "$directory"
    chmod "$permissions" "$directory"
}
