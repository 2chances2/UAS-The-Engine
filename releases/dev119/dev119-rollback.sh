#!/data/data/com.termux/files/usr/bin/bash
set -eu
D="$HOME/dev119-stage"; H="$HOME/.termux/boot/90-tcl-advanced-system"
cd "$D"; sha256sum -c backup-manifest.sha256
cmp "$H" dev119-boot90.candidate || { echo 'Current hook differs; refuse overwrite'; exit 2; }
cp -p 90-tcl-advanced-system.original "$H.dev119-tmp"; mv -f "$H.dev119-tmp" "$H"; cmp "$H" 90-tcl-advanced-system.original
echo 'Original hook restored; no reboot'
