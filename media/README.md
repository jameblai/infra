# Media

On ardelia, `media.service` runs Gluetun, qBittorrent, and port-sync in
[Compose](compose.yaml) from the Nix store. Jellyfin, Prowlarr, Radarr, Sonarr,
and Recyclarr run as native NixOS services (`jellyfin.service`,
`prowlarr.service`, `radarr.service`, `sonarr.service`, and `recyclarr.timer`)
using `/srv/media/appdata/<app>`. Sonarr and Radarr bind-mount `/srv/media/data`
at `/data`; Jellyfin mounts `/srv/media/data/library` read-only at
`/data/library`.

Edit image pins or flake locks in Git, deploy through NixOS, and run the
[validation checklist](guides/07-validation.md). Before a database upgrade,
back up appdata: reverting a package or image without restoring its matching
database can break rollback.

Web UIs bind to loopback (`127.0.0.1`) and are exposed as named Tailscale
Services, not on the LAN or WAN. Keep Gluetun, qBittorrent, and port-sync in
the same network namespace. Proton WireGuard credentials need NAT-PMP enabled.
Never publish the torrent port through Docker: Proton assigns it through the
tunnel.

## App settings

| App | Settings |
| --- | --- |
| qBittorrent | Use Web UI credentials and enable localhost auth bypass for port-sync. Download to `/data/torrents`; categories `sonarr` → `/data/torrents/tv` and `radarr` → `/data/torrents/movies`. |
| Prowlarr | Full Sync to `http://127.0.0.1:8989` and `http://127.0.0.1:7878` with each app's API key. Use `http://127.0.0.1:9696` as the Prowlarr URL. |
| Sonarr and Radarr | qBittorrent at `127.0.0.1:8080` with the matching category and Completed Download Handling. Use hardlinks and no remote path mappings. Roots are `/data/library/tv` and `/data/library/movies`. Use the Recyclarr-managed `[Anime] Remux-1080p` profile and Sonarr's **Anime** series type. |
| Jellyfin | Separate Shows and Movies libraries at `/data/library/tv` and `/data/library/movies`, read-only. Use VA-API on ardelia's AMD GPU and verify a real transcode. |

The download and library trees share `/srv/media/data` on the host. Keep them
on the same filesystem and preserve `media` group ownership (GID 994, umask
`0002`).

## Recyclarr

[recyclarr.yml](recyclarr.yml) (deployed to `/etc/recyclarr/recyclarr.yml`)
owns the anime profile, scores, naming, and Proper/Repack setting. Dual audio
and uncensored are preferences, not requirements. API keys are in the
SOPS-encrypted `secrets/recyclarr.env` at the repository root. Preview profile
changes before letting `recyclarr.timer` apply them. As root on ardelia:

```sh
systemd-run --wait --pipe -p User=jamesblair -p Group=media \
  -p EnvironmentFile=/run/secrets/recyclarr.env \
  -E RECYCLARR_CONFIG_DIR=/srv/media/appdata/recyclarr \
  -E RECYCLARR_DATA_DIR=/srv/media/appdata/recyclarr \
  recyclarr sync sonarr --preview --config /etc/recyclarr/recyclarr.yml

systemd-run --wait --pipe -p User=jamesblair -p Group=media \
  -p EnvironmentFile=/run/secrets/recyclarr.env \
  -E RECYCLARR_CONFIG_DIR=/srv/media/appdata/recyclarr \
  -E RECYCLARR_DATA_DIR=/srv/media/appdata/recyclarr \
  recyclarr sync radarr --preview --config /etc/recyclarr/recyclarr.yml
```
