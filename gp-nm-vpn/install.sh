#!/bin/sh
# Install the GlobalProtect SSO sign-in wrapper for GNOME/NetworkManager VPNs.
# Run with sudo from this directory:  sudo ./install.sh
# Undo with:                          sudo ./install.sh --uninstall
set -eu
cd "$(dirname "$0")"

LIBDIR=/usr/local/lib/gp-nm
NAME_SRC=/usr/lib/NetworkManager/VPN/nm-openconnect-service.name
NAME_ETC=/etc/NetworkManager/VPN/nm-openconnect-service.name
HOOK=/etc/pacman.d/hooks/gp-nm-auth-dialog.hook
OLD_DISPATCH=/etc/NetworkManager/dispatcher.d/90-vpn-resume
SLEEP_HOOK=/usr/lib/systemd/system-sleep/nm-vpn-resume
WRAPPER=$LIBDIR/gp-nm-auth-dialog

[ "$(id -u)" = 0 ] || { echo "run with sudo" >&2; exit 1; }

if [ "${1:-}" = --uninstall ]; then
    rm -f "$NAME_ETC" "$HOOK" "$OLD_DISPATCH" "$SLEEP_HOOK" "$WRAPPER" "$LIBDIR/patch-name-file"
    rmdir "$LIBDIR" 2>/dev/null || true
    # undo the fallback patch, if it was applied
    sed -i "s|^auth-dialog=$WRAPPER\$|auth-dialog=/usr/lib/nm-openconnect-auth-dialog|" "$NAME_SRC"
    echo "uninstalled"
    exit 0
fi

install -Dm755 gp-nm-auth-dialog "$WRAPPER"
install -Dm755 nm-vpn-resume.sleep "$SLEEP_HOOK"
rm -f "$OLD_DISPATCH"; rm -rf /run/nm-vpn-resume  # from the first version

# Preferred: an /etc override of the plugin file, which package updates
# never touch. libnm loads /etc/NetworkManager/VPN before /usr/lib.
mkdir -p /etc/NetworkManager/VPN
sed "s|^auth-dialog=.*|auth-dialog=$WRAPPER|" "$NAME_SRC" > "$NAME_ETC"
chmod 644 "$NAME_ETC"

check() {
    python3 -I -c 'import gi; gi.require_version("NM","1.0"); from gi.repository import NM
p=NM.VpnPluginInfo.list_find_by_service(NM.VpnPluginInfo.list_load(),"org.freedesktop.NetworkManager.openconnect")
print(p.get_auth_dialog())'
}

if [ "$(check)" = "$WRAPPER" ]; then
    echo "OK: /etc override is active"
else
    echo "/etc override not picked up; patching $NAME_SRC and adding a pacman hook"
    rm -f "$NAME_ETC"
    install -Dm755 /dev/stdin "$LIBDIR/patch-name-file" <<EOF
#!/bin/sh
sed -i 's|^auth-dialog=.*|auth-dialog=$WRAPPER|' $NAME_SRC
EOF
    "$LIBDIR/patch-name-file"
    install -Dm644 /dev/stdin "$HOOK" <<EOF
[Trigger]
Operation = Install
Operation = Upgrade
Type = Path
Target = usr/lib/NetworkManager/VPN/nm-openconnect-service.name

[Action]
Description = Pointing the openconnect VPN sign-in at the GlobalProtect SSO wrapper...
When = PostTransaction
Exec = $LIBDIR/patch-name-file
EOF
    [ "$(check)" = "$WRAPPER" ] && echo "OK: patched" || { echo "FAILED to activate wrapper" >&2; exit 1; }
fi
if ! nmcli -g connection.uuid con show "UPenn VPN" >/dev/null 2>&1; then
    nmcli con add type vpn vpn-type openconnect con-name "UPenn VPN" \
        connection.autoconnect no vpn.persistent yes \
        vpn.data "protocol=gp, gateway=vag-gw.vpn.upenn.edu, cookie-flags=2, gateway-flags=2, gwcert-flags=2, resolve-flags=2"
fi
echo "Installed. Switch on 'UPenn VPN' in GNOME's quick settings to test."
