#!/bin/bash

CONFIG="$HOME/.config/theme-switcher/themes.ini"

mapfile -t THEMES < <(
    grep '^\[' "$CONFIG" | sed 's/\[\(.*\)\]/\1/'
)

echo "Temas disponíveis:"
echo

for i in "${!THEMES[@]}"; do
    echo "[$((i+1))] ${THEMES[$i]}"
done

echo
read -rp "Escolha um tema: " OPTION

INDEX=$((OPTION - 1))

if (( INDEX < 0 || INDEX >= ${#THEMES[@]} )); then
    echo "Opção inválida."
    exit 1
fi

SELECTED="${THEMES[$INDEX]}"

SECTION=$(
    awk "
    /^\[$SELECTED\]/ {flag=1; next}
    /^\[/ {flag=0}
    flag
    " "$CONFIG"
)

GTK_THEME=$(echo "$SECTION" | grep '^gtk=' | cut -d= -f2-)
XFWM_THEME=$(echo "$SECTION" | grep '^xfwm=' | cut -d= -f2-)
ICON_THEME=$(echo "$SECTION" | grep '^icons=' | cut -d= -f2-)
WALLPAPER=$(echo "$SECTION" | grep '^wallpaper=' | cut -d= -f2-)

echo "Aplicando tema: $SELECTED"

xfconf-query -c xsettings -p /Net/ThemeName -s "$GTK_THEME"

xfconf-query -c xfwm4 -p /general/theme -s "$XFWM_THEME"

xfconf-query -c xsettings -p /Net/IconThemeName -s "$ICON_THEME"

for prop in $(xfconf-query -c xfce4-desktop -l | grep last-image); do
    xfconf-query -c xfce4-desktop -p "$prop" -s "$WALLPAPER"
done

xfdesktop --reload

echo "Tema aplicado com sucesso!"
