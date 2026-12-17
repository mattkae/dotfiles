#!/bin/bash

set -e

# Installs the moonswing shell config and custom themes.
#
# moonswing needs absolute wallpaper paths, so config.toml is kept in the repo
# with an @HOME@ placeholder that is filled in here.

MOONSWING_SRC="$PWD/config/moonswing"
MOONSWING_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/moonswing"
MOONSWING_CONFIG="$MOONSWING_DIR/config.toml"

mkdir -p "$MOONSWING_DIR/themes"

# Only our own themes live in the repo; moonswing rewrites its shipped themes
# (glassy, dracula, ...) on every start.
cp -f "$MOONSWING_SRC"/themes/*.toml "$MOONSWING_DIR/themes/"

MOONSWING_RENDERED=$(mktemp)
# "\\&" keeps a literal "&" in $HOME from being read as sed's match reference.
sed "s|@HOME@|${HOME//&/\\&}|g" "$MOONSWING_SRC/config.toml" > "$MOONSWING_RENDERED"

# moonswing rewrites config.toml when settings change in its UI, so keep the
# previous file around instead of silently dropping those changes.
if [ -f "$MOONSWING_CONFIG" ] && ! cmp -s "$MOONSWING_RENDERED" "$MOONSWING_CONFIG"; then
    info "Backing up existing moonswing config to $MOONSWING_CONFIG.bak"
    cp -f "$MOONSWING_CONFIG" "$MOONSWING_CONFIG.bak"
fi

cp -f "$MOONSWING_RENDERED" "$MOONSWING_CONFIG"
rm -f "$MOONSWING_RENDERED"
