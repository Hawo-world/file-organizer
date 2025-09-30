set -euo pipefail
IFS=$'\N\T'

#Defaults
TARGET_DIR="${1:-$HOME/Downloads}"  # change when calling if needed!
DRY_RUN=false
VERBOSE=false

usage() {
  cat <<EOF
Usage: $0 [-n] [-v] [-d /path/to/dir]
  -n    dry run (show action but don't move)
  -v    verbose
  -d    target directory (defaults to \$HOME/Downloads)
EOF
  exit 1
}

#parse flags
while getopts ":nvd:" opt; do
  case $0pt in 
    n) DRY_RUN=true ;;
    v) VERBOSE=true ;;
    d) TARGET_DIR="$OPTARG"
    *) usage ;;
  esac
done

#make sure dir exists
if [ ! -d "$TARGET_DIR" ]; then
  echo "Target directory does not exist: $TARGET_DIR" >&2
  exit 2
fi

# choose folder name by extension (lowercased)
extension_to_folder() {
  ext="$1"
  case "$ext" in
    jpg|jpeg|png|gif|bmp|webp|heic) echo "Images" ;;
    pdf|doc|docx|txt|md|rtf|odt) echo "Documents" ;;
    mp4|mkv|mov|avi|webm|flv) echo "Videos" ;;
    mp3|wav|flac|aac|ogg) echo "Audio" ;;
    zip|tar|gz|bz2|7z|rar) echo "Archives" ;;
    sh|bash|py|js|ts|java|c|cpp|go|rs|rb) echo "Code" ;;
    csv|xls|xlsx|ods) echo "Spreadsheets" ;;
    ppt|pptx) echo "Presentations" ;;
    *) echo "Others" ;;
  esac
}
    
log() {
  $VERBOSE && echo "$@"
}

# Iterate files (only regular files)
while IFS= read -r -d '' file; do
  filename="$(basename "$file")"

  # skip if directory
  [ -f "$file" ] || continue

  # extract extension
  if [[ "$filename" == *.* ]]; then
    ext="${filename##*.}"
    # if filename starts with dot (e.g. .bashrc), treat as no-extension
    if [[ "$filename" == .* && "$filename" != *.*.* ]]; then
      ext=""
    fi
  else
    ext=""
  fi

  ext_lc="$(echo "$ext" | tr '[:upper:]' '[:lower:]')"

  if [ -z "$ext_lc" ]; then
    folder="NoExtension"
  else
    folder="$(extension_to_folder "$ext_lc")"
  fi

  dest_dir="$TARGET_DIR/$folder"
  dest_file="$dest_dir/$filename"

  # create dest dir if missing
  if [ ! -d "$dest_dir" ]; then
    log "mkdir -p \"$dest_dir\""
    $DRY_RUN || mkdir -p "$dest_dir"
  fi

  # handle collision
  if [ -e "$dest_file" ]; then
    base="${filename%.*}"
    extpart="${filename##*.}"
    if [ "$extpart" = "$filename" ]; then extpart=""; fi

    i=1
    if [ -n "$extpart" ]; then
      newname="${base} (${i}).${extpart}"
    else
      newname="${base} (${i})"
    fi
    while [ -e "$dest_dir/$newname" ]; do
      i=$((i+1))
      if [ -n "$extpart" ]; then
        newname="${base} (${i}).${extpart}"
      else
        newname="${base} (${i})"
      fi
    done
    dest_file="$dest_dir/$newname"
  fi

  # move
  if $DRY_RUN; then
    echo "DRY RUN: mv \"$file\" \"$dest_file\""
  else
    log "mv -- \"$file\" \"$dest_file\""
    mv -- "$file" "$dest_file"
  fi
done < <(find "$TARGET_DIR" -maxdepth 1 -type f -print0)

echo "Done organizing: $TARGET_DIR"
 
