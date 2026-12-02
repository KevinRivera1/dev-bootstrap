#!/usr/bin/env bash

# Guided first-run setup. Existing identities and keys are preserved.
dev_bootstrap_setup() {
    require_git || return 1
    require_ssh || return 1

    info "Dev Bootstrap - guided setup"
    echo
    git_configure || return 1

    local profile email
    read -r -p "SSH profile [personal]: " profile
    profile="${profile:-personal}"
    read -r -p "SSH email [$(git config --global --get user.email || true)]: " email
    email="${email:-$(git config --global --get user.email || true)}"

    validate_email "$email" || {
        error "A valid email is required for the SSH identity."
        return 1
    }

    ssh_generate_key "$profile" "$email" || return 1

    echo
    success "Initial setup completed."
    info "Next: register the public key as an Authentication Key and Signing Key on GitHub."
    info "GitHub SSH settings: https://github.com/settings/ssh/new"
    echo
    git_status
    ssh_doctor
}

dev_bootstrap_status() {
    echo "========== Git =========="
    git_status
    echo
    echo "========== SSH =========="
    ssh_doctor
    echo
    echo "========== Commit signing =========="
    if [[ "$(git config --global --get gpg.format || true)" == ssh && \
          "$(git config --global --get commit.gpgsign || true)" == true ]]; then
        success "SSH commit signing is enabled."
    else
        warning "SSH commit signing is not fully enabled."
    fi
}
