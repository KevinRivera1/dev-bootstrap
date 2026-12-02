
#!/usr/bin/env bash

SSH_DIR="$HOME/.ssh"
SSH_KEYS_DIR="$SSH_DIR/dev-bootstrap"
SSH_CONFIG="$SSH_DIR/config"

ssh_init() {
    ensure_directory "$SSH_DIR" 700
    ensure_directory "$SSH_KEYS_DIR" 700

    touch "$SSH_CONFIG"
    chmod 600 "$SSH_CONFIG"
}

ssh_generate_key() {
    require_ssh || return 1

    local profile="${1:-personal}"
    local email="${2:-}"

    validate_profile "$profile" || {
        error "Invalid SSH profile name."
        return 1
    }

    if [[ -z "$email" ]]; then
        read -r -p "SSH email: " email
    fi

    validate_email "$email" || {
        error "Invalid email address."
        return 1
    }

    ssh_init

    local key="$SSH_KEYS_DIR/${profile}_ed25519"

    if [[ -e "$key" || -e "$key.pub" ]]; then
        warning "SSH key already exists."

        if [[ ! -f "$key" || ! -f "$key.pub" ]]; then
            error "Incomplete key pair. Manual recovery required."
            return 1
        fi

        if ! confirm "Keep existing key and configure profile?"; then
            return 1
        fi
    else
        info "Generating Ed25519 key..."

        ssh-keygen \
            -t ed25519 \
            -C "$email" \
            -f "$key" || return 1
    fi

    chmod 600 "$key"
    chmod 644 "$key.pub"

    ssh_configure_profile "$profile" "$key" || return 1

    success "SSH profile configured: $profile"

    # Reuse the identity email for Git's SSH commit signing.
    if declare -F git_signing_enable >/dev/null 2>&1 && command -v git >/dev/null 2>&1; then
        git_signing_enable "$key.pub" "$email" || {
            warning "SSH is ready, but automatic Git signing setup failed."
            return 1
        }
        success "Git SSH commit signing configured automatically."
    else
        warning "Git is unavailable; SSH was configured but commit signing was skipped."
    fi

    # An agent belongs to the caller's session; never start a detached agent
    # here because its environment cannot be exported back to the parent shell.
    if [[ -n "${SSH_AUTH_SOCK:-}" ]] && ssh-add -l >/dev/null 2>&1; then
        ssh-add "$key" || warning "Could not add the key to the current SSH agent."
    else
        warning "No active SSH agent detected. AddKeysToAgent is enabled in SSH config."
    fi

    echo
    info "Public key:"
    cat "$key.pub"

    echo
    info "Register this key at:"
    echo "https://github.com/settings/ssh/new"
}

ssh_configure_profile() {
    local profile="$1"
    local key="$2"

    validate_profile "$profile" || return 1

    [[ -f "$key" ]] || {
        error "Private key does not exist."
        return 1
    }

    ssh_init

    local begin="# >>> dev-bootstrap:$profile >>>"
    local end="# <<< dev-bootstrap:$profile <<<"

    local tmp
    tmp=$(mktemp "$SSH_DIR/config.XXXXXX") || return 1

    if ! awk \
        -v begin="$begin" \
        -v end="$end" '
        $0 == begin { skip=1; next }
        $0 == end { skip=0; next }
        !skip { print }
        ' "$SSH_CONFIG" > "$tmp"; then
        rm -f "$tmp"
        return 1
    fi

    if grep -qF "$begin" "$SSH_CONFIG" &&
       ! grep -qF "$end" "$SSH_CONFIG"; then
        rm -f "$tmp"
        error "Malformed managed SSH block."
        return 1
    fi

    cat >> "$tmp" <<EOF

$begin
Host github-$profile
    HostName github.com
    User git
    IdentityFile $key
    IdentitiesOnly yes
    AddKeysToAgent yes
$end
EOF

    backup_file "$SSH_CONFIG" || {
        rm -f "$tmp"
        return 1
    }

    chmod 600 "$tmp"
    mv "$tmp" "$SSH_CONFIG"

    success "SSH profile configured: github-$profile"
}

ssh_add_key() {
    local profile="${1:-personal}"
    local key="$SSH_KEYS_DIR/${profile}_ed25519"

    validate_profile "$profile" || return 1

    [[ -f "$key" ]] || {
        error "SSH key not found."
        return 1
    }

    require_command ssh-add || return 1

    if [[ -z "${SSH_AUTH_SOCK:-}" ]]; then
        warning "SSH agent unavailable."
        info 'Run: eval "$(ssh-agent -s)"'
        return 1
    fi

    ssh-add "$key"
}

ssh_list_profiles() {
    info "Available SSH profiles"

    local found=0
    local key

    for key in "$SSH_KEYS_DIR"/*_ed25519.pub; do
        [[ -f "$key" ]] || continue

        found=1
        printf ' - %s\n' "$(basename "$key" _ed25519.pub)"
    done

    [[ "$found" -eq 1 ]] ||
        warning "No SSH profiles found."
}

ssh_show_public_key() {
    local profile="${1:-personal}"
    local key="$SSH_KEYS_DIR/${profile}_ed25519.pub"

    validate_profile "$profile" || return 1

    [[ -f "$key" ]] || {
        error "Public key not found."
        return 1
    }

    cat "$key"
}

ssh_test_github() {
    local profile="${1:-personal}"

    validate_profile "$profile" || return 1

    info "Testing GitHub SSH connection"

    ssh -T \
        -o StrictHostKeyChecking=ask \
        "git@github-$profile" || {
            warning "SSH returned a non-zero status. Check the GitHub authentication message."
        }
}

ssh_doctor() {
    info "SSH diagnostics"

    command -v ssh >/dev/null 2>&1 &&
        success "SSH client installed." ||
        warning "SSH client missing."

    [[ -d "$SSH_DIR" ]] &&
        success "SSH directory exists." ||
        warning "SSH directory missing."

    [[ -f "$SSH_CONFIG" ]] &&
        success "SSH config exists." ||
        warning "SSH config missing."

    if [[ -n "${SSH_AUTH_SOCK:-}" ]]; then
        success "SSH agent socket configured."
        ssh-add -l 2>/dev/null ||
            warning "No identities loaded."
    else
        warning "SSH agent unavailable."
    fi

    ssh_list_profiles
}
