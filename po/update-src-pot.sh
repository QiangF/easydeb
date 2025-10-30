#!/bin/bash
set -e
# 🤖 AI generated
# gettext

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT_DIR/src"
PO_DIR="$ROOT_DIR/po"

# Default values
PACKAGE_NAME="${PACKAGE_NAME:-easydeb}"
PACKAGE_VERSION="${PACKAGE_VERSION:-git}"
BUGS_ADDRESS="${BUGS_ADDRESS:-https://github.com/easydeb/issues}"
COPYRIGHT_HOLDER="${COPYRIGHT_HOLDER:-easydeb authors}"

# Create output directory
mkdir -p "$PO_DIR"

# Find all shell scripts in src/
shopt -s globstar nullglob
sh_files=("$SRC_DIR/"*.sh.in "$SRC_DIR/"*.sh "$SRC_DIR/"**/*.sh)

# Also find executable files with shell shebang
while IFS= read -r f; do
  sh_files+=("$f")
done < <(grep -rIl -E '^#!.*/(ba)?sh( |$)' "$SRC_DIR" 2>/dev/null || true)

# Remove duplicates
readarray -t sh_files < <(printf '%s\n' "${sh_files[@]}" | sort -u)

if [ ${#sh_files[@]} -eq 0 ]; then
  echo "No shell scripts found in $SRC_DIR"
  exit 1
fi

echo "Generating $PO_DIR/easydeb.pot from ${#sh_files[@]} source files..."

# Change to root directory to get relative paths
cd "$ROOT_DIR"

# Generate the POT file with relative paths
xgettext \
  -L Shell \
  --from-code=UTF-8 \
  --keyword=_ \
  --keyword=N_ \
  --keyword=gettext \
  --keyword=ngettext:1,2 \
  --keyword=eval_gettext \
  --keyword=eval_ngettext:1,2 \
  --add-comments=TRANSLATORS: \
  --sort-output \
  --package-name="$PACKAGE_NAME" \
  --package-version="$PACKAGE_VERSION" \
  --msgid-bugs-address="$BUGS_ADDRESS" \
  --copyright-holder="$COPYRIGHT_HOLDER" \
  --output="$PO_DIR/easydeb.pot" \
  --files-from=<(printf '%s\n' "${sh_files[@]}" | sed "s|^$ROOT_DIR/||")

# Change back to original directory
cd - >/dev/null

echo "Source POT generation complete."
