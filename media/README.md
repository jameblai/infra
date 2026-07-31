# Media

Docker Compose definition for the media stack on `ardelia`.

Runtime application data, downloads, libraries, and secrets are deliberately
kept outside this repository under `/srv/media`. Native NixOS Caddy provides
the reverse proxy and is configured in the separate dotfiles repository.

## Services

- Gluetun
- qBittorrent
- Prowlarr
- Sonarr
- Radarr
- Jellyfin

Only loopback WebUI ports are published:

| Service | Host endpoint |
| --- | --- |
| qBittorrent | `http://127.0.0.1:8080` |
| Radarr | `http://127.0.0.1:7878` |
| Jellyfin | `http://127.0.0.1:8096` |
| Sonarr | `http://127.0.0.1:8989` |
| Prowlarr | `http://127.0.0.1:9696` |

qBittorrent has no independent network. It shares Gluetun's network namespace
and its WebUI port is published by Gluetun.

## Before first start

1. Provision `/srv/media` through the NixOS configuration.
2. Copy `.env.example` to `/srv/media/secrets/vpn.env`.
3. Fill in the provider-specific WireGuard values.
4. Set the secret file to mode `0600`.
5. Validate the configuration locally:

   ```sh
   sudo docker compose config --quiet
   ```

6. Start the stack through `media-compose.service` or manually:

   ```sh
   sudo docker compose up --detach
   ```

Do not paste or publish the expanded output of `docker compose config`; Compose
may include values read from the environment file.

## Initial application configuration

- Change qBittorrent's generated WebUI password immediately.
- In qBittorrent advanced settings, bind the network interface to `tun0`.
- Disable qBittorrent UPnP and NAT-PMP.
- Configure qBittorrent categories and save paths:
  - Movies: `/data/torrents/movies`
  - TV: `/data/torrents/tv`
  - Incomplete: `/data/torrents/incomplete`
- Configure Sonarr and Radarr's qBittorrent client as
  `http://gluetun:8080`.
- Use `/data/library/tv` as Sonarr's root folder.
- Use `/data/library/movies` as Radarr's root folder.
- Connect Prowlarr to Sonarr and Radarr using the Compose service names and
  their normal ports.
- Enable VA-API in Jellyfin and select the appropriate `/dev/dri/renderD*`
  render device.

## Required VPN test

Do not add real downloads until all of these have been demonstrated:

1. Traffic from Gluetun's namespace reports the VPN exit IP.
2. IPv4, IPv6, and DNS traffic all fail when the VPN tunnel is interrupted.
3. No temporary non-VPN route appears while Gluetun reconnects.
4. qBittorrent recovers correctly after Gluetun is restarted or recreated.
5. The tests still pass after a host reboot.

Provider-side port forwarding is intentionally not configured yet. Its setup
depends on the selected provider and whether the assigned port is static or
dynamic.

## Updates

Images are pinned by version and multi-architecture manifest digest. Update one
service at a time, review its release notes, update both tag and digest, then
recreate it and verify its health before committing the change.

Do not update applications from inside their WebUIs and do not use an
unattended container updater.
