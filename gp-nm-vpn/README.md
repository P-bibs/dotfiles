# GlobalProtect (UPenn) VPN in GNOME's VPN switch

Makes a NetworkManager openconnect VPN with `protocol=gp` sign in through
GlobalProtect-openconnect's SSO (`gpauth`, default browser), so it can be
toggled from GNOME Quick Settings and comes back by itself after suspend.

Needs: `globalprotect-openconnect-git` (for `gpauth`), `networkmanager-openconnect`,
`openconnect`, `python-gobject`.

```sh
sudo ./install.sh              # installs everything, creates "UPenn VPN"
sudo ./install.sh --uninstall  # removes it all (keeps the connection)
```

Re-run `install.sh` after editing these files; it copies them into place.

- `gp-nm-auth-dialog` – replaces nm-openconnect's auth dialog: for `protocol=gp`
  runs `gpauth <gateway> --gateway`, then `openconnect --authenticate` to get the
  session cookie. Other VPNs go to the stock dialog. Log: `~/.cache/gp-nm-auth-dialog.log`.
- `nm-vpn-resume.sleep` – systemd-sleep hook: before suspend, disconnects active
  openconnect VPNs with `vpn.persistent=yes`; after resume, reconnects them once
  the network is up. Log: `journalctl -t nm-vpn-resume`.
- `install.sh` – points the openconnect plugin at the wrapper (via an `/etc`
  override if libnm honours it, else by patching the plugin file plus a pacman
  hook that re-patches after updates).

Gotcha: sign in to the gateway (`vag-gw.vpn.upenn.edu`) directly. Going through
the portal needs a second SAML login, and the prelogin cookie is single-use.
