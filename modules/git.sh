
#!/usr/bin/env bash

git_configure() {
    require_git || return 1

    info "Git configuration"

    local name email editor

    read -r -p "Git author name: " name
    read -r -p "Git email: " email

    [[ -n "$name" ]] || {
        error "Git name cannot be empty."
        return 1
    }

    validate_email "$email" || {
        error "Invalid email address."
        return 1
    }

    read -r -p "Git editor [vim]: " editor
    editor="${editor:-vim}"

    local config_file="$HOME/.gitconfig"

    backup_file "$config_file" || return 1

    git config --global user.name "$name"
    git config --global user.email "$email"

    git config --global init.defaultBranch main
    git config --global core.editor "$editor"
    git config --global pull.rebase false
    git config --global fetch.prune true
    git config --global push.autoSetupRemote true

    success "Git identity configured."

    git_status
}

git_status() {
    require_git || return 1

    echo
    info "Current Git configuration"

    printf "Name: "
    git config --global --get user.name || true

    printf "Email: "
    git config --global --get user.email || true

    printf "Branch: "
    git config --global --get init.defaultBranch || true

    printf "Editor: "
    git config --global --get core.editor || true
}

git_signing_enable() {
    require_git || return 1

    local public_key="${1/#\~/$HOME}"
    local email="$2"

    [[ -f "$public_key" ]] || {
        error "Public key not found: $public_key"
        return 1
    }

    validate_email "$email" || {
        error "Invalid signing email."
        return 1
    }

    local config_dir="$HOME/.config/dev-bootstrap"
    local allowed="$config_dir/allowed_signers"

    ensure_directory "$config_dir" 700

    touch "$allowed"
    chmod 600 "$allowed"

    backup_file "$allowed" || return 1

    local key_data
    key_data=$(cat "$public_key") || return 1

    local entry="$email $key_data"

    if ! grep -Fxq "$entry" "$allowed"; then
        printf '%s\n' "$entry" >> "$allowed"
    fi

    public_key="$(realpath "$public_key")" || return 1

    git config --global gpg.format ssh
    git config --global user.signingkey "$public_key"
    git config --global gpg.ssh.allowedsignersfile "$allowed"
    git config --global commit.gpgsign true

    success "SSH commit signing enabled."
}

git_signing_disable() {
    require_git || return 1

    git config --global commit.gpgsign false

    success "Automatic Git commit signing disabled. Signing key settings were preserved."
}

git_doctor() {
    require_git || return 1

    info "Git diagnostics"

    git --version

    local name email

    name=$(git config --global --get user.name || true)
    email=$(git config --global --get user.email || true)

    [[ -n "$name" ]] && success "Git name configured." ||
        warning "Git name missing."

    [[ -n "$email" ]] && success "Git email configured." ||
        warning "Git email missing."

    git config --global --get init.defaultBranch ||
        warning "Default branch not configured."

    if git config --global --get commit.gpgsign |
        grep -qx true; then
        success "Commit signing enabled."
    else
        warning "Commit signing disabled."
    fi
}
