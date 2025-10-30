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
BUGS_ADDRESS="${BUGS_ADDRESS:-https://github.com/exponentialmatrix/easydeb/issues}"
COPYRIGHT_HOLDER="${COPYRIGHT_HOLDER:-easydeb authors}"

# Create output directory
mkdir -p "$PO_DIR"

# Find all source files in src/
shopt -s globstar nullglob
sh_files=("$SRC_DIR/"*.sh.in "$SRC_DIR/"*.sh "$SRC_DIR/"**/*.sh)

# Find shell scripts
sh_files=("$SRC_DIR/"*.sh "$SRC_DIR/"**/*.sh)
# Find Python files
py_files=("$SRC_DIR/"*.py "$SRC_DIR/"**/*.py)
# Find Perl files (including the easydeb-template script)
pl_files=("$SRC_DIR/"*.pl "$SRC_DIR/"**/*.pl "$SRC_DIR/easydeb-template")

# Also find executable files with shebangs
while IFS= read -r f; do
  sh_files+=("$f")
done < <(grep -rIl -E '^#!.*/(ba)?sh( |$)' "$SRC_DIR" 2>/dev/null || true)

while IFS= read -r f; do
  py_files+=("$f")
done < <(grep -rIl -E '^#!.*/python[0-9.]*' "$SRC_DIR" 2>/dev/null || true)

while IFS= read -r f; do
  pl_files+=("$f")
done < <(grep -rIl -E '^#!.*/perl' "$SRC_DIR" 2>/dev/null || true)

# Remove duplicates from each file list
readarray -t sh_files < <(printf '%s\n' "${sh_files[@]}" | sort -u)
readarray -t py_files < <(printf '%s\n' "${py_files[@]}" | sort -u)
readarray -t pl_files < <(printf '%s\n' "${pl_files[@]}" | sort -u)

echo "Found ${#sh_files[@]} shell files, ${#py_files[@]} Python files, and ${#pl_files[@]} Perl files"

# Change to root directory to get relative paths
cd "$ROOT_DIR"

# Create a temporary directory for intermediate POT files
temp_dir=$(mktemp -d)
trap 'rm -rf "$temp_dir"' EXIT

# Function to create a POT file for a specific language
create_pot() {
  local lang=$1
  local output="$temp_dir/$lang.pot"
  local files_var="${lang}_files[@]"
  local files=("${!files_var}")
  
  if [ ${#files[@]} -eq 0 ]; then
    echo "No $lang files found, skipping..."
    touch "$output"
    return 0
  fi
  
  echo "Processing ${#files[@]} $lang files..."
  
  # Create a temporary file list
  local file_list="$temp_dir/${lang}_files.txt"
  printf '%s\n' "${files[@]}" | sed "s|^$ROOT_DIR/||" > "$file_list"
  
  case $lang in
    sh)
      xgettext \
        --from-code=UTF-8 \
        --language=Shell \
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
        --output="$output" \
        --files-from="$file_list" \
        --no-location || true
      ;;
    py)
      xgettext \
        --from-code=UTF-8 \
        --language=Python \
        --keyword=_ \
        --keyword=N_ \
        --keyword=gettext \
        --keyword=ngettext:1,2 \
        --keyword=pgettext:1c,2 \
        --keyword=npgettext:1c,2,3 \
        --add-comments=TRANSLATORS: \
        --sort-output \
        --package-name="$PACKAGE_NAME" \
        --package-version="$PACKAGE_VERSION" \
        --msgid-bugs-address="$BUGS_ADDRESS" \
        --copyright-holder="$COPYRIGHT_HOLDER" \
        --output="$output" \
        --files-from="$file_list" \
        --no-location || true
      ;;
    pl)
      # For Perl files, we need to handle both the gettext function and the custom gettext wrapper
      xgettext \
        --from-code=UTF-8 \
        --language=Perl \
        --keyword=gettext \
        --keyword=gettext_quote \
        --keyword=__ \
        --keyword=__x \
        --keyword=__n:1,2 \
        --keyword=__nx:1,2 \
        --keyword=__xn \
        --keyword=N__ \
        --add-comments=TRANSLATORS: \
        --sort-output \
        --package-name="$PACKAGE_NAME" \
        --package-version="$PACKAGE_VERSION" \
        --msgid-bugs-address="$BUGS_ADDRESS" \
        --copyright-holder="$COPYRIGHT_HOLDER" \
        --output="$output" \
        --files-from="$file_list" \
        --no-location || true
      ;;
  esac
  
  if [ -s "$output" ]; then
    echo "Created $lang.pot with $(wc -l < "$output") lines"
  else
    echo "Warning: No strings found in $lang files"
    touch "$output"
  fi
}

# Create POT files for each language
create_pot sh
create_pot py
create_pot pl

# Combine all POT files
echo "Combining POT files..."
msgcat --sort-output --output-file="$PO_DIR/easydeb.pot" "$temp_dir/"*.pot

if [ -s "$PO_DIR/easydeb.pot" ]; then
  echo "Successfully created $PO_DIR/easydeb.pot with $(wc -l < "$PO_DIR/easydeb.pot") lines"
  echo "First 5 lines of the POT file:"
  head -n 5 "$PO_DIR/easydeb.pot"
else
  echo "Error: Failed to create POT file"
  exit 1
fi

echo "Source POT generation complete."
