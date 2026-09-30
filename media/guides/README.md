# Anime media stack setup

These guides apply the current TRaSH Guides approach to this repository's
Docker Compose stack. They assume the containers in `compose.yaml`, the shared
host tree at `/srv/media/data`, and access through the existing Tailscale HTTPS
services.

The recommended starting policy is high-quality English-subbed anime at 1080p,
with dual audio and uncensored releases treated as preferences rather than hard
requirements. The Recyclarr guide explains how to change those preferences.

## Read and apply in this order

1. [Stack foundation](00-stack-foundation.md)
2. [qBittorrent](01-qbittorrent.md)
3. [Prowlarr](02-prowlarr.md)
4. [Sonarr](03-sonarr.md)
5. [Radarr](04-radarr.md)
6. [Recyclarr automation](05-recyclarr.md)
7. [Jellyfin](06-jellyfin.md)
8. [Navidrome](07-navidrome.md)
9. [Lidarr](08-lidarr.md)
10. [Soularr and slskd](09-soularr-slskd.md)
11. [End-to-end validation](10-validation.md)

## What Recyclarr can automate

Recyclarr can synchronize the TRaSH quality definitions, guide-backed anime
quality profiles, custom formats and scores, and recommended naming and media
management settings in Sonarr and Radarr. It does not configure Prowlarr,
qBittorrent, root folders, download clients, indexer credentials, or Jellyfin.

Run Recyclarr in preview mode first. A sync deliberately changes settings in
Sonarr and Radarr and may remove or reset values managed by the selected guide
profile.

## Resulting directory layout

```text
/srv/media/data/
├── torrents/
│   ├── movies/
│   ├── music/
│   └── tv/
├── soulseek/
│   ├── complete/
│   └── incomplete/
└── library/
    ├── movies/
    ├── music/
    └── tv/
```

The same tree appears to qBittorrent, Sonarr, Radarr, and Lidarr as `/data`.
Jellyfin sees the read-only library tree as `/data/library`; Navidrome sees only
the read-only music library as `/music`.

## Upstream references

- [TRaSH Docker file and folder structure](https://trash-guides.info/File-and-Folder-Structure/How-to-set-up/Docker/)
- [TRaSH hardlinks and atomic moves](https://trash-guides.info/File-and-Folder-Structure/Hardlinks-and-Instant-Moves/)
- [TRaSH Sonarr anime profile](https://trash-guides.info/Sonarr/sonarr-setup-quality-profiles-anime/)
- [TRaSH Radarr anime profile](https://trash-guides.info/Radarr/radarr-setup-quality-profiles-anime/)
- [Recyclarr quick setup templates](https://recyclarr.dev/guide/guide-configs/)
