#!/usr/bin/env bash

# Iterate over the elements of icons_by_file_extension and check if there are missed filetypes.
# $VIMRUNTIME specifies neovim runtime path, defaults to "/usr/share/nvim/runtime" if unset.

: "${VIMRUNTIME:=/usr/share/nvim/runtime}"

exit_value=0

while read -r key; do
  # Search for the key in the filetype to icon table
  line=$(grep -F "\"$key\"" "lua/nvim-web-devicons/filetypes.lua")
  if [ -z "$line" ]; then
    escaped_key=$(printf '%s' "$key" | sed 's/[.[\*^$()+?{|]/\\&/g')
    if [ -f "${VIMRUNTIME}/syntax/$key.vim" ] || {
      [ -f "${VIMRUNTIME}/lua/vim/filetype.lua" ] &&
        grep -Eq "^[[:space:]]*[^-].*([^=]=|return)[[:space:]]*['\"]${escaped_key}['\"]([[:space:],}]|$)" "${VIMRUNTIME}/lua/vim/filetype.lua"
    }; then
      echo -e "\e[33mPlease add \"$key\" to Lua table in lua/nvim-web-devicons/filetypes.lua.\e[0m" &&
        exit_value=1
    fi
  fi
done < <(
  sed -nr 's/[[:space:]]{2}\["(.*)"\].*/\1/p' lua/nvim-web-devicons/default/icons_by_file_extension.lua
)

exit $exit_value
