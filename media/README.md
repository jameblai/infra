# Media

Docker Compose stack for Gluetun, qBittorrent, Prowlarr, Sonarr, Radarr,
Recyclarr, and Jellyfin on `ardelia`. Jellyfin serves shows and movies. Runtime data and secrets live under
`/srv/media`. WebUI ports bind only to loopback and are exposed as named
Tailscale Services at `https://<service>.<tailnet>.ts.net`.

## Setup

1. Deploy the NixOS configuration to provision `/srv/media`.
2. Copy `.env.example` to `/srv/media/secrets/vpn.env`, fill in the WireGuard
   values, and set its mode to `0600`.
3. From this checkout, validate and start the stack:

   ```sh
   sudo docker compose config --quiet
   sudo systemctl start media.service
   ```

Do not publish expanded `docker compose config` output; it can contain values
from the VPN environment file.

Before adding real downloads, verify that Gluetun uses the VPN exit IP; IPv4,
IPv6, and DNS all fail closed while the tunnel reconnects; and qBittorrent
recovers without leaking traffic after both a Gluetun restart and a host reboot.

Images are pinned by version and digest. For manual deployments, update and
verify one service at a time; do not use in-app or unattended container updates.
See the
[November 2026 upgrade notes](guides/08-image-upgrade.md) for migration and
backup requirements for the current image update.

For the anime-focused TRaSH Guides configuration and Recyclarr automation plan,
start with [`guides/README.md`](guides/README.md).
