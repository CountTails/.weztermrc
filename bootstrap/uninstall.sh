#! /bin/bash

CONFIG_INSTALL_DIR="$HOME/.config/wezterm"

FORCE=false

# Parse the `--force` option
case "${1:-}" in
--force)
    FORCE=true
    shift
    ;;
esac

# Check that $DST exists
if [[ ! -d "$CONFIG_INSTALL_DIR" ]]; then
  echo "Error no such directory ($CONFIG_INSTALL_DIR)" >&2
  exit 1
fi

# Require confirmation unless explicitly skipped
if [[ "$FORCE" != true ]]; then
  printf 'Warning: "%s" will be removed permanently. Continue [y/N] ' "$CONFIG_INSTALL_DIR"
  read -r confirmation

  case "$confirmation" in
    y | Y | yes | YES | Yes)
      ;;
    *)
      echo "Operation cancelled."
      exit 1
      ;;
  esac
fi

# Remove $DST
if ! rm -rvf -- "$CONFIG_INSTALL_DIR"; then
  echo "Error: failed to remove directory ($CONFIG_INSTALL_DIR)" >&2
  exit 1
fi

echo "OK: removed $CONFIG_INSTALL_DIR successfully"
exit 0
