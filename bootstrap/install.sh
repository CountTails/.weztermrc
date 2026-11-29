#! /bin/bash

REPO_DIR=$(git rev-parse --show-toplevel)

CONFIG_INSTALL_DIR="$HOME/.config/wezterm"

CONFIG_SRC_DIR="$REPO_DIR/config"

FORCE=false


# Parse the `--force` option
case "${1:-}" in 
  --force)
  FORCE=true
  shift
  ;;
esac

# Check for an existing $DST and bail if force is not specified
if [[ -d $CONFIG_INSTALL_DIR && "$FORCE" != true ]]; then
  echo "Error: $DST exists and --force option not specified" >&2
  exit 1
fi

# Remove existing $DST if force option was specified
if [[ "$FORCE" != false ]]; then
  printf 'Warning: files in "%s" will be overwritten. Continue [y/N] ' "$CONFIG_INSTALL_DIR"
  read -r confirmation

  case "$confirmation" in
    y | Y | yes | YES | Yes)
      ;;
    *)
      echo "Operation cancelled."
      exit 1
      ;;
  esac

  # Copy children of $CONFIG_SRC_DIR to $CONFIG_INSTALL_DIR (forcefully)
  if ! cp -fa -- "$CONFIG_SRC_DIR/." "$CONFIG_INSTALL_DIR"; then
    echo "Error: could not copy $CONFIG_SRC_DIR to $CONFIG_INSTALL_DIR" >&2
    exit 1
  fi

else

  # Create $CONFIG_INSTALL_DIR to prepare for copy installation
  if [[ ! -d "$CONFIG_INSTALL_DIR" ]]; then
    echo "$CONFIG_INSTALL_DIR does not exist; creating... "

    if ! mkdir -vp -- "$CONFIG_INSTALL_DIR"; then
      echo "Error: failed to create $CONFIG_INSTALL_DIR" >&2
      exit 1
    fi
  fi

  # Check that $CONFIG_INSTALL_DIR is an empty directory
  if [ ! -z "$(ls -A $CONFIG_INSTALL_DIR)" ]; then
    echo "Error: $CONFIG_INSTALL_DIR is not an empty directory" >&2
    exit 1
  fi

  # Copy children of $CONFIG_SRC_DIR to $CONFIG_INSTALL_DIR as an archive
  if ! cp -a -- "$CONFIG_SRC_DIR/." "$CONFIG_INSTALL_DIR"; then
    echo "Error: could not copy $CONFIG_SRC_DIR to $CONFIG_INSTALL_DIR" >&2
    exit 1
  fi
  
fi

echo "OK: configuration in $CONFIG_SRC_DIR successfully installed to $CONFIG_INSTALL_DIR"
exit 0
