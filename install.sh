#!/bin/bash

THEME_NAME="MilkGrub"

# Check /boot/grub or /boot/grub2 existence
if [ -d "/boot/grub/" ]; then
    THEME_DIR="/boot/grub/themes/$THEME_NAME"
elif [ -d "/boot/grub2/" ]; then
    THEME_DIR="/boot/grub2/themes/$THEME_NAME"
else
    echo "Error: could not find /boot/grub or /boot/grub2" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if we're in the right directory
if [ ! -f "$SCRIPT_DIR/theme.txt" ] || [ ! -d "$SCRIPT_DIR/icons" ]; then
    if [ -d "$SCRIPT_DIR/MilkGrub" ] && [ -f "$SCRIPT_DIR/MilkGrub/theme.txt" ]; then
        SCRIPT_DIR="$SCRIPT_DIR/MilkGrub"
    else
        echo "Error: Please run this script from inside the MilkGrub theme directory" >&2
        echo "or place the script in the parent folder of MilkGrub directory" >&2
        exit 1
    fi
fi

# Check root
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Run as root" >&2
    exit 1
fi

# Resolution selection
echo "Select display resolution:"
echo "1) Full HD (1920x1080)"
echo "2) 2K (2560x1440)"
echo "3) 4K (3840x2160)"
echo "q) Cancel"

res_choice=""
until [ "$res_choice" -ge 1 ] 2>/dev/null && [ "$res_choice" -le 3 ] 2>/dev/null || [ "$res_choice" = q ]; do
    read -p "Enter choice [1-3]: " res_choice
done

case $res_choice in
    1) GFXMODE="1920x1080x32" ;;
    2) GFXMODE="2560x1440x32" ;;
    3) GFXMODE="3840x2160x32" ;;
    q) echo "Cancelled"; exit 0 ;;
esac

# Install theme
echo "Installing GRUB theme with $GFXMODE resolution..."
mkdir -p "$THEME_DIR"
cp -r "$SCRIPT_DIR"/* "$THEME_DIR/"

# Update GRUB config
sed -i '/GRUB_TERMINAL_OUTPUT=/d' /etc/default/grub
sed -i '/GRUB_THEME=/d' /etc/default/grub
sed -i '/GRUB_GFXMODE=/d' /etc/default/grub

echo 'GRUB_TERMINAL_OUTPUT="gfxterm"' >> /etc/default/grub
echo "GRUB_THEME=\"$THEME_DIR/theme.txt\"" >> /etc/default/grub
echo "GRUB_GFXMODE=\"$GFXMODE\"" >> /etc/default/grub

# Update GRUB
if command -v update-grub &> /dev/null; then
    update-grub
elif command -v grub-mkconfig &> /dev/null; then
    grub-mkconfig -o /boot/grub/grub.cfg
elif command -v grub2-mkconfig &> /dev/null; then
    grub2-mkconfig -o /boot/grub2/grub.cfg
else
    echo "Error: Could not find update-grub, grub-mkconfig, or grub2-mkconfig" >&2
    exit 1
fi

echo "Theme installed successfully with $GFXMODE resolution!"
