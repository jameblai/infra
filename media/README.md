# Media

Docker Compose stack for Gluetun, qBittorrent, Prowlarr, Sonarr, Radarr, Lidarr,
slskd, Soularr, Navidrome, and Jellyfin on `ardelia`. Navidrome serves music;
Jellyfin serves shows and movies. Runtime data and secrets live under
`/srv/media`. WebUI ports bind only to loopback and are exposed as named
Tailscale Services at `https://<service>.<tailnet>.ts.net`.

## Setup

1. Deploy the NixOS configuration to provision `/srv/media`.
2. Copy `.env.example` to `/srv/media/secrets/vpn.env`, fill in the WireGuard
   values, and set its mode to `0600`.
3. Copy `slskd.env.example` to `/srv/media/secrets/slskd.env` and
   `soularr.ini.example` to `/srv/media/appdata/soularr/config.ini`. Replace
   every `change-me` value and set both files to mode `0600`.
4. From this checkout, validate and start the stack:

   ```sh
   sudo docker compose config --quiet
   sudo systemctl start media.service
   ```

Do not publish expanded `docker compose config` output; it can contain values
from the VPN environment file.

Before adding real downloads, verify that Gluetun uses the VPN exit IP; IPv4,
IPv6, and DNS all fail closed while the tunnel reconnects; and qBittorrent
recovers without leaking traffic after both a Gluetun restart and a host reboot.

Images are pinned by version and digest. Update and verify one service at a
time; do not use in-app or unattended container updates.

For the anime-focused TRaSH Guides configuration and Recyclarr automation plan,
start with [`guides/README.md`](guides/README.md).
