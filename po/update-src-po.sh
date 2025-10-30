#!/bin/bash
set -e

# 🤖 AI generated
# gettext

# Update PO files for easydeb translations
# Usage: ./update-translations-po.sh [LANGUAGES...]
# If no languages are specified, updates all existing translations

# Default languages if none provided
DEFAULT_LANGUAGES=(fr de)  # Add more as needed
LANGUAGES=("${@:-${DEFAULT_LANGUAGES[@]}}")

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PO_DIR="$SCRIPT_DIR"
POT_FILE="$PO_DIR/easydeb.pot"

# Check for required commands
for cmd in msginit msgmerge; do
    command -v "$cmd" >/dev/null 2>&1 || { 
        echo >&2 "Error: $cmd is required but not installed."; 
        exit 1; 
    }
done

# Ensure the POT file exists
if [ ! -f "$POT_FILE" ]; then
    echo "Error: $POT_FILE not found. Run update-src-pot.sh first." >&2
    exit 1
fi

# Create PO directory if it doesn't exist
mkdir -p "$PO_DIR/easydeb"

# Update PO files
echo "Updating translations from $POT_FILE"

for lang in "${LANGUAGES[@]}"; do
    po_file="$PO_DIR/easydeb/${lang}.po"
    
    if [ -f "$po_file" ]; then
        echo "Updating $po_file..."
        msgmerge --update --backup=none "$po_file" "$POT_FILE"
    else
        echo "Creating new translation: $po_file"
        msginit --no-translator --input="$POT_FILE" --locale="$lang" --output-file="$po_file"
        # Set the correct header values
        sed -i "s/Language: \\n/Language: $lang\\n/" "$po_file"
        sed -i "s/Content-Type: text\/plain; charset=CHARSET\\n/Content-Type: text\/plain; charset=UTF-8\\n/" "$po_file"
    fi
done

echo "Translation update complete."
