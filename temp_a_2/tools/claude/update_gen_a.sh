#!/bin/bash
set -e

# Check if assets directory exists
if [ ! -d "assets" ]; then
  echo "Error: assets directory not found"
  exit 1
fi

# Find project specific asset directories (ignoring 2.0x, 3.0x, hidden files, and assets itself)
asset_dirs=()
for dir in assets/*/; do
  if [ -d "$dir" ]; then
    basename=$(basename "$dir")
    if [[ "$basename" != "2.0x" && "$basename" != "3.0x" && ! "$basename" =~ ^\. ]]; then
      asset_dirs+=("${dir%/}")
    fi
  fi
done

if [ ${#asset_dirs[@]} -eq 0 ]; then
  echo "Error: Could not find any project specific assets directory in assets/"
  exit 1
fi

echo "Found assets directories: ${asset_dirs[*]}"

# Sort directories
IFS=$'\n' sorted_dirs=($(sort <<<"${asset_dirs[*]}"))
unset IFS

# Generate A.dart content
output="class A {\n // auto gen ,do not edit! \n"

for dir in "${sorted_dirs[@]}"; do
  dir_name=$(basename "$dir")

  # Find files in directory (non-recursive, exclude hidden files)
  files=()
  for file in "$dir"/*; do
    if [ -f "$file" ]; then
      fbname=$(basename "$file")
      [[ ! "$fbname" =~ ^\. ]] && files+=("$file")
    fi
  done

  # Sort files
  IFS=$'\n' sorted_files=($(sort <<<"${files[*]}"))
  unset IFS

  for file in "${sorted_files[@]}"; do
    file_name=$(basename "$file")
    file_name_no_ext="${file_name%.*}"

    # Replace invalid chars with _
    safe_dir_name=$(echo "$dir_name" | sed 's/[^a-zA-Z0-9_]/_/g')
    safe_file_name=$(echo "$file_name_no_ext" | sed 's/[^a-zA-Z0-9_]/_/g')
    var_name="assets_${safe_dir_name}_${safe_file_name}"

    output+="     static final String $var_name=\"$file\";\n"
  done
done

output+="}\n"

# Write to file
mkdir -p lib/gen_a
echo -e "$output" > lib/gen_a/A.dart
echo "✅ 成功更新A.dart文件"
