# Media

On ardelia, `media.service` runs [Compose](compose.yaml) from the Nix store.
Jellyfin runs as `jellyfin.service`, using the existing `/srv/media/appdata/jellyfin`
state and a read-only mount at `/data/library`. Its loopback listener is managed
in NixOS.

Edit image pins in Git, deploy through NixOS, and run the
[validation checklist](guides/07-validation.md). Before a database upgrade,
back up appdata: reverting an image without restoring its matching database
can break rollback.

Web UIs bind to loopback and are exposed as named Tailscale Services, not on the
WAN. Keep Gluetun, qBittorrent, and port-sync in the same network namespace.
Proton WireGuard credentials need NAT-PMP enabled. Never publish the torrent
port through Docker: Proton assigns it through the tunnel.

## App settings

| App | Settings |
| --- | --- |
| qBittorrent | Use Web UI credentials and enable localhost auth bypass for port-sync. Download to `/data/torrents`; categories `sonarr` → `/data/torrents/tv` and `radarr` → `/data/torrents/movies`. |
| Prowlarr | Full Sync to `http://sonarr:8989` and `http://radarr:7878` with each app's API key. Use `http://prowlarr:9696` as the Prowlarr URL inside Compose. |
| Sonarr and Radarr | qBittorrent at `gluetun:8080` with the matching category and Completed Download Handling. Use hardlinks and no remote path mappings. Roots are `/data/library/tv` and `/data/library/movies`. Use the Recyclarr-managed `[Anime] Remux-1080p` profile and Sonarr's **Anime** series type. |
| Jellyfin | Separate Shows and Movies libraries at the same roots, read-only. Use VA-API on ardelia's AMD GPU and verify a real transcode. |

The download and library trees share `/srv/media/data` on the host. Keep them
on the same filesystem and preserve media group ownership (GID 994).

## Recyclarr

[recyclarr.yml](recyclarr.yml) owns the anime profile, scores, naming, and
Proper/Repack setting. Dual audio and uncensored are preferences, not
requirements. API keys are in the SOPS-encrypted `secrets/recyclarr.env` at the
repository root. Preview profile changes before letting the weekly sync apply
them. As root on ardelia:

```sh
compose=$(docker inspect -f '{{ index .Config.Labels "com.docker.compose.project.config_files" }}' media-recyclarr-1)
docker compose -f "$compose" run --rm recyclarr sync sonarr --preview
docker compose -f "$compose" run --rm recyclarr sync radarr --preview
```
