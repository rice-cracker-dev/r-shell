#!/usr/bin/env bash

script_dir=$(dirname "$(realpath "$0")")
tmp_path="/tmp/r-clipboard"
cb_type="$1"
cb_state="$CLIPBOARD_STATE"
img_ext=$(echo "$cb_type" | awk -F'/' '{print $2}')

if [[ $cb_type = image && -z $img_ext ]]; then
  echo "image type must have an extension"
  exit 1
fi

if [[ -z $cb_state ]]; then
  wl-paste -t "$cb_type" -w bash "${script_dir}/clipboard-handler.sh" "$cb_type"
  exit
fi

mkdir -p "$tmp_path"

if [[ $cb_state != data ]]; then
  exit 0
fi

if [[ $cb_type = image* ]]; then
  img_file=$(mktemp)
  img_checksum=$(tee "$img_file" | md5sum | head -c 20)
  img_path="${tmp_path}/${img_checksum}.${img_ext}"
  echo "saving $img_path"

  mv "$img_file" "$img_path"
  wl-copy -t text/uri-list "file://$img_path"
else
  stash store
fi
