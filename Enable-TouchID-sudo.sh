#!/bin/bash
#
# Enable-TouchID-sudo.sh
#
# Author:   Ellie Romero (https://github.com/SudoSunshine)
# Version:  1.0
# Updated:  2026-12-21
#
# Enables Touch ID for sudo in Terminal. Creates /etc/pam.d/sudo_local from
# Apple's template and turns on the pam_tid.so line. sudo_local survives macOS
# updates.
#
# Run:      sudo ./Enable-TouchID-sudo.sh
# Requires: macOS with Touch ID, run as root
#
# Parameters: none
#
# Exit codes:
#   0  Touch ID enabled, or already enabled
#   1  Template missing, or the change did not take effect
################################################################################

# ============================================================================
# 1. Settings
# ============================================================================

PAM_DIR="/etc/pam.d"
TEMPLATE_FILE="${PAM_DIR}/sudo_local.template"
TARGET_FILE="${PAM_DIR}/sudo_local"

# ============================================================================
# 2. Helpers
# ============================================================================

# 2.1 check_template: exit 1 if Apple's sudo_local template is missing.
check_template() {
    if [[ ! -f "$TEMPLATE_FILE" ]]; then
        echo "Error: Template file not found at $TEMPLATE_FILE"
        exit 1
    fi
}

# 2.2 create_sudo_local: copy the template to sudo_local if it does not exist yet.
create_sudo_local() {
    if [[ ! -f "$TARGET_FILE" ]]; then
        echo "Creating $TARGET_FILE from template..."
        cp "$TEMPLATE_FILE" "$TARGET_FILE"
    else
        echo "$TARGET_FILE already exists, checking configuration..."
    fi
}

# 2.3 check_if_enabled: exit 0 if the pam_tid.so line is already active.
check_if_enabled() {
    if grep -q "^auth[[:space:]]*sufficient[[:space:]]*pam_tid.so" "$TARGET_FILE"; then
        echo "Touch ID already enabled in sudo_local"
        exit 0
    fi
}

# 2.4 enable_touch_id: uncomment the pam_tid.so line in sudo_local.
enable_touch_id() {
    echo "Enabling Touch ID for sudo..."
    sed -i '' 's/^#[[:space:]]*\(auth[[:space:]]*sufficient[[:space:]]*pam_tid\.so\)/\1/' "$TARGET_FILE"
}

# 2.5 verify_configuration: exit 0 if the pam_tid.so line is active, otherwise exit 1.
verify_configuration() {
    if grep -q "^auth[[:space:]]*sufficient[[:space:]]*pam_tid.so" "$TARGET_FILE"; then
        echo "Successfully enabled Touch ID for sudo"
        exit 0
    else
        echo "Error: Failed to enable Touch ID"
        exit 1
    fi
}

# ============================================================================
# 3. Main
# ============================================================================

echo "=========================================="
echo "Touch ID for sudo - Configuration Script"
echo "=========================================="

check_template
create_sudo_local
check_if_enabled
enable_touch_id
verify_configuration
