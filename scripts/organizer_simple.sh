#!/usr/bin/env bash

# Directory to organize (default Downloads)
TARGET_DIR="${1:-$HOME/Downloads}"

# Loop through files in TARGET_DIR
for file in "$TARGET_DIR"/*; do
  [ -f "$file" ] || continue  # skip non-files
  filename=$(basename "$file")
  ext="${filename##*.}"
  ext_lc=$(echo "$ext" | tr '[:upper:]' '[:lower:]')

  # Determine folder
  case "$ext_lc" in
    jpg|jpeg|png|gif|bmp|webp|heic) folder="Images" ;;
    pdf|doc|docx|txt|md|rtf|odt) folder="Documents" ;;
    mp4|mkv|mov|avi|webm) folder="Videos" ;;
    mp3|wav|flac|aac|ogg) folder="Audio" ;;
    zip|tar|gz|bz2|7z|rar) folder="Archives" ;;
    py|sh|js|java|c|cpp|go|rb) folder="Code" ;;
    *) folder="Others" ;;
  esac

  mkdir -p "$TARGET_DIR/$folder"
  mv "$file" "$TARGET_DIR/$folder/$filename"
done

echo "Done organizing $TARGET_DIR"
