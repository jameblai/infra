# Lidarr

Lidarr manages the organized music library at `/data/library/music`. It shares
the same `/data` mount as qBittorrent, Sonarr, and Radarr so imports can use
hardlinks and atomic moves.

## Initial setup

Open the Lidarr Tailscale HTTPS service and configure authentication. Then use
these paths:

| Setting | Value |
| --- | --- |
| Root folder | `/data/library/music` |
| qBittorrent host | `gluetun` |
| qBittorrent port | `8080` |
| qBittorrent category | `lidarr` |
| qBittorrent save path | `/data/torrents/music` |

Do not enter `/srv/media` paths in Lidarr. That path exists only on the host.
Lidarr and qBittorrent both see the shared filesystem as `/data`.

Add Lidarr to Prowlarr under `Settings > Apps` with the internal URL
`http://lidarr:8686`. Use `Full Sync` unless an indexer has a reason to remain
Prowlarr-only.

## Media management

Enable completed download handling and hardlinks. Follow the current community
guide for track naming, quality definitions, metadata profiles, and file
management. Lidarr uses embedded tags heavily, so test naming and tag-writing
settings with one album before importing an existing collection.

The final library belongs to Lidarr. Jellyfin should mount it read-only and use
a dedicated Music library pointed at `/data/library/music`.

## Validate one import

Download one small, legitimately accessible album. Confirm that Lidarr imports
and renames it, then compare a downloaded track with its library entry:

```sh
stat -c '%d:%i %h %n' \
  /srv/media/data/torrents/music/path/to/downloaded-track.flac \
  /srv/media/data/library/music/path/to/imported-track.flac
```

Matching device and inode values confirm a hardlink. A link count of at least
`2` confirms both directory entries still exist.

References:

- [Lidarr community guide](https://wiki.servarr.com/lidarr/community-guide)
- [LinuxServer Lidarr container](https://docs.linuxserver.io/images/docker-lidarr/)
