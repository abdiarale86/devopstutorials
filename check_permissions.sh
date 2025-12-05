#!/bin/bash

# check_permissions.sh - File Permission and Ownership Checker
# A beginner-friendly security tool

# Colors for pretty output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Show usage if user needs help
usage() {
    echo "Usage: $0 <file_path> <expected_permissions>"
    echo "Example: $0 /etc/passwd 644"
    echo ""
    echo "Expected permissions should be in octal format (e.g., 644, 755, 600)"
    exit 3
}

# Must have exactly 2 arguments
if [ $# -ne 2 ]; then
    echo -e "${RED}❌ Error: Invalid number of arguments${NC}"
    usage
fi

# Save arguments with clear names
FILE_PATH="$1"
EXPECTED_PERMS="$2"

# Validate permission format (must be 3 digits, 0-7)
if ! [[ "$EXPECTED_PERMS" =~ ^[0-7]{3}$ ]]; then
    echo -e "${RED}❌ Error: Invalid permission format${NC}"
    echo "Permissions must be 3 octal digits (0-7), e.g., 644, 755"
    exit 3
fi

# Does the file exist?
if [ ! -e "$FILE_PATH" ]; then
    echo -e "${RED}❌ Error: File or directory '$FILE_PATH' does not exist${NC}"
    exit 2
fi

# Get current permissions
CURRENT_PERMS=$(stat -c %a "$FILE_PATH" 2>/dev/null)

# Did that work?
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Error: Unable to read permissions for '$FILE_PATH'${NC}"
    exit 2
fi

# Get owner and current user
FILE_OWNER=$(stat -c %U "$FILE_PATH")
CURRENT_USER=$(whoami)

# Start optimistic - assume everything's good
EXIT_CODE=0

# Print header
echo "=========================================="
echo "File Permission Check Report"
echo "=========================================="
echo "File/Directory: $FILE_PATH"
echo "Current User: $CURRENT_USER"
echo ""

# Determine file type
if [ -f "$FILE_PATH" ]; then
    FILE_TYPE="Regular file"
elif [ -d "$FILE_PATH" ]; then
    FILE_TYPE="Directory"
else
    FILE_TYPE="Special file"
fi
echo "Type: $FILE_TYPE"
echo ""

# Check permissions
echo "Permission Check:"
echo "  Expected: $EXPECTED_PERMS"
echo "  Current:  $CURRENT_PERMS"