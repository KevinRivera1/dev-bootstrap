
#!/usr/bin/env bash

backup_file() {
    local file="$1"

    if [[ ! -e "$file" ]]; then
        return 0
    fi

    local backup_dir="$HOME/.local/state/dev-bootstrap/backups"
    local timestamp

    timestamp=$(date '+%Y%m%d-%H%M%S')

    mkdir -p "$backup_dir"
    chmod 700 "$backup_dir"

    local destination
    destination="$backup_dir/$(basename "$file").$timestamp.bak"

    cp -p "$file" "$destination" || return 1

    chmod 600 "$destination"

    success "Backup created: $destination"
}
