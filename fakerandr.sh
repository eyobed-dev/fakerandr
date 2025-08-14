#!/bin/bash
# fakerandr - create a virtual/fake monitor using xrandr
# https://github.com/yourusername/fakerandr

# Detect first real connected display
REAL_OUTPUT=$(xrandr | awk '/ connected primary/ {print $1; exit}')
[ -z "$REAL_OUTPUT" ] && REAL_OUTPUT=$(xrandr | awk '/ connected/ && $1 !~ /VIRTUAL/ {print $1; exit}')
if [ -z "$REAL_OUTPUT" ]; then
    echo "Error: No real display detected."
    exit 1
fi

# Detect first virtual display
VIRTUAL_OUTPUT=$(xrandr | awk '/VIRTUAL[0-9]+ connected/ {print $1; exit}')
if [ -z "$VIRTUAL_OUTPUT" ]; then
    echo "Error: No virtual display available. (Your driver must support VIRTUAL outputs)"
    exit 1
fi

# Get default resolution from real monitor’s preferred mode
DEFAULT_RES=$(xrandr | awk -v out="$REAL_OUTPUT" '
    $1 == out {found=1}
    found && /\*/ {print $1; exit}
')

# If user provided resolution, use that; else use default
RESOLUTION="$1"
[ -z "$RESOLUTION" ] && RESOLUTION="$DEFAULT_RES"
RATE=60

# Generate a valid mode name (xrandr stores it literally from cvt output)
MODE_NAME="${RESOLUTION}_${RATE}"

# Function: ensure mode exists
ensure_mode() {
    if ! xrandr | grep -q -w "$RESOLUTION"; then
        echo "Creating mode for $RESOLUTION..."
        MODELINE=$(cvt $(echo $RESOLUTION | tr 'x' ' ') $RATE | grep Modeline | cut -d ' ' -f2-)
        NAME=$(echo "$MODELINE" | awk '{print $1}')
        xrandr --newmode $MODELINE
        xrandr --addmode "$VIRTUAL_OUTPUT" "$NAME"
        MODE_NAME="$NAME"
    else
        # Extract the proper stored mode name
        MODE_NAME=$(xrandr | grep -w "$RESOLUTION" | awk '{print $1; exit}')
    fi
}

case "$1" in
  off)
    xrandr --output "$VIRTUAL_OUTPUT" --off
    echo "[$VIRTUAL_OUTPUT] disabled"
    ;;
  reset)
    xrandr --output "$VIRTUAL_OUTPUT" --off
    xrandr --output "$REAL_OUTPUT" --auto
    echo "[$VIRTUAL_OUTPUT] disabled and [$REAL_OUTPUT] reset"
    ;;
  list)
    echo "Available resolutions for [$REAL_OUTPUT]:"
    xrandr | awk -v out="$REAL_OUTPUT" '
        $1 == out {found=1; next}
        found && $0 ~ /^[[:space:]]+[0-9]+x[0-9]+/ {print $1, ($2=="*"?"<-- preferred":"")}
        found && NF==0 {exit}
    '
    ;;
  *)
    ensure_mode
    xrandr --output "$VIRTUAL_OUTPUT" --mode "$MODE_NAME" --same-as "$REAL_OUTPUT"
    echo "[$VIRTUAL_OUTPUT] enabled and mirroring [$REAL_OUTPUT] at $RESOLUTION"
    ;;
esac
