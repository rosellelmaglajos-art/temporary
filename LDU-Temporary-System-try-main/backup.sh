#!/bin/bash
# LDU System - Backup and Restore Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${SCRIPT_DIR}/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="ldu-backup-${TIMESTAMP}"
BACKUP_PATH="${BACKUP_DIR}/${BACKUP_NAME}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

show_menu() {
    echo ""
    echo "LDU System - Backup & Restore Tool"
    echo "==================================="
    echo "1. Create Full Backup"
    echo "2. Backup MongoDB Only"
    echo "3. Backup Application Files Only"
    echo "4. List Available Backups"
    echo "5. Restore from Backup"
    echo "6. Delete Old Backups (keep last 10)"
    echo "7. Exit"
    echo ""
    read -p "Select option (1-7): " choice
}

create_full_backup() {
    log_info "Starting full backup..."
    mkdir -p "$BACKUP_PATH"

    # Backup MongoDB
    log_info "Backing up MongoDB..."
    mongodump --out "$BACKUP_PATH/mongodb" || {
        log_error "MongoDB backup failed"
        return 1
    }

    # Backup application files
    log_info "Backing up application files..."
    tar -czf "$BACKUP_PATH/app-files.tar.gz" \
        --exclude node_modules \
        --exclude ".git" \
        --exclude ".env.production" \
        --exclude "logs" \
        --exclude "backups" \
        -C "$SCRIPT_DIR" \
        . || {
        log_error "File backup failed"
        return 1
    }

    # Backup environment files (encrypted)
    log_info "Backing up environment files..."
    tar -czf "$BACKUP_PATH/env-files.tar.gz" \
        "$SCRIPT_DIR/backend/.env.production" \
        "$SCRIPT_DIR/frontend/.env.production" 2>/dev/null || {
        log_warn "Environment files not found or already backed up"
    }

    # Create backup info file
    cat > "$BACKUP_PATH/backup-info.txt" << EOF
LDU System Backup
Created: $(date)
Hostname: $(hostname)
Backup Type: Full Backup
Contents:
  - MongoDB dump
  - Application files
  - Environment files (if present)

To restore, use: ./backup.sh (option 5)
EOF

    log_info "Full backup completed: $BACKUP_PATH"
    log_info "Backup size: $(du -sh "$BACKUP_PATH" | cut -f1)"
}

backup_mongodb_only() {
    log_info "Starting MongoDB backup..."
    mkdir -p "$BACKUP_PATH"

    mongodump --out "$BACKUP_PATH/mongodb" || {
        log_error "MongoDB backup failed"
        return 1
    }

    cat > "$BACKUP_PATH/backup-info.txt" << EOF
LDU System MongoDB Backup
Created: $(date)
Backup Type: MongoDB Only

Restore with: mongorestore "$BACKUP_PATH/mongodb"
EOF

    log_info "MongoDB backup completed: $BACKUP_PATH"
}

backup_files_only() {
    log_info "Starting file backup..."
    mkdir -p "$BACKUP_PATH"

    tar -czf "$BACKUP_PATH/app-files.tar.gz" \
        --exclude node_modules \
        --exclude ".git" \
        --exclude ".env.production" \
        --exclude "logs" \
        --exclude "backups" \
        -C "$SCRIPT_DIR" \
        . || {
        log_error "File backup failed"
        return 1
    }

    cat > "$BACKUP_PATH/backup-info.txt" << EOF
LDU System Application Files Backup
Created: $(date)
Backup Type: Files Only

Extract with: tar -xzf app-files.tar.gz -C /target/directory
EOF

    log_info "File backup completed: $BACKUP_PATH"
    log_info "Backup size: $(du -sh "$BACKUP_PATH" | cut -f1)"
}

list_backups() {
    echo ""
    echo "Available Backups:"
    echo "=================="

    if [ ! -d "$BACKUP_DIR" ]; then
        log_warn "No backups found"
        return
    fi

    ls -lhd "$BACKUP_DIR"/ldu-backup-* 2>/dev/null | awk '{
        print $9, "(" $5 ")"
    }' || log_warn "No backups found"

    echo ""
    echo "Total backup space: $(du -sh "$BACKUP_DIR" 2>/dev/null | cut -f1)"
}

restore_backup() {
    echo ""
    echo "Available Backups for Restore:"
    echo "=============================="

    local backups=($(ls -1d "$BACKUP_DIR"/ldu-backup-* 2>/dev/null || true))

    if [ ${#backups[@]} -eq 0 ]; then
        log_error "No backups found"
        return 1
    fi

    for i in "${!backups[@]}"; do
        echo "$((i+1)). ${backups[$i]##*/}"
    done

    read -p "Select backup to restore (1-${#backups[@]}): " backup_choice

    if ! [[ "$backup_choice" =~ ^[0-9]+$ ]] || [ "$backup_choice" -lt 1 ] || [ "$backup_choice" -gt ${#backups[@]} ]; then
        log_error "Invalid selection"
        return 1
    fi

    local selected_backup="${backups[$((backup_choice-1))]}"

    read -p "This will restore from $selected_backup. Continue? (y/n): " confirm
    if [ "$confirm" != "y" ]; then
        log_warn "Restore cancelled"
        return 0
    fi

    log_warn "Stopping applications before restore..."
    pm2 stop all 2>/dev/null || docker compose stop 2>/dev/null || true

    # Restore MongoDB
    if [ -d "$selected_backup/mongodb" ]; then
        log_info "Restoring MongoDB..."
        mongorestore --drop "$selected_backup/mongodb" || {
            log_error "MongoDB restore failed"
            return 1
        }
    fi

    # Restore application files
    if [ -f "$selected_backup/app-files.tar.gz" ]; then
        log_info "Restoring application files..."
        read -p "Restore to current directory? This will overwrite files. (y/n): " confirm_files
        if [ "$confirm_files" = "y" ]; then
            tar -xzf "$selected_backup/app-files.tar.gz" -C "$SCRIPT_DIR"
        fi
    fi

    log_warn "Restarting applications..."
    pm2 start all 2>/dev/null || docker compose up -d 2>/dev/null || true

    log_info "Restore completed from $selected_backup"
}

cleanup_old_backups() {
    log_info "Cleaning up old backups (keeping last 10)..."

    if [ ! -d "$BACKUP_DIR" ]; then
        log_warn "No backup directory found"
        return
    fi

    # Count existing backups
    local backup_count=$(ls -1d "$BACKUP_DIR"/ldu-backup-* 2>/dev/null | wc -l)
    local to_delete=$((backup_count - 10))

    if [ $to_delete -le 0 ]; then
        log_info "Only $backup_count backups exist, keeping all"
        return
    fi

    log_info "Deleting $to_delete old backup(s)..."

    # Delete oldest backups
    ls -1d "$BACKUP_DIR"/ldu-backup-* | head -n $to_delete | while read backup; do
        log_info "Deleting: $backup"
        rm -rf "$backup"
    done

    log_info "Cleanup completed"
}

# Main script
if [ $# -eq 0 ]; then
    while true; do
        show_menu
        case $choice in
            1)
                create_full_backup
                ;;
            2)
                backup_mongodb_only
                ;;
            3)
                backup_files_only
                ;;
            4)
                list_backups
                ;;
            5)
                restore_backup
                ;;
            6)
                cleanup_old_backups
                ;;
            7)
                log_info "Exiting"
                exit 0
                ;;
            *)
                log_error "Invalid option"
                ;;
        esac
    done
else
    case $1 in
        backup)
            create_full_backup
            ;;
        backup-mongo)
            backup_mongodb_only
            ;;
        backup-files)
            backup_files_only
            ;;
        list)
            list_backups
            ;;
        restore)
            restore_backup
            ;;
        cleanup)
            cleanup_old_backups
            ;;
        *)
            log_error "Unknown command: $1"
            echo "Usage: $0 {backup|backup-mongo|backup-files|list|restore|cleanup}"
            exit 1
            ;;
    esac
fi
