# Stack foundation

The existing Compose mounts already follow the important TRaSH rule: the
download client and Starr apps see one common `/data` filesystem. This permits
hardlinks and atomic moves instead of slow copy-and-delete imports.

## Existing directories

The live host already has the required download and library directories. They
use setgid mode `2775`, so new children inherit group `994`. The LinuxServer
containers use UID `1000`, GID `994`, and `UMASK=002`, keeping new files
group-writable. Do not replace this with mode `777` or `UMASK=000`.

## Use these paths everywhere

| Purpose | Container path |
| --- | --- |
| qBittorrent `sonarr` category save path | `/data/torrents/tv` |
| qBittorrent `radarr` category save path | `/data/torrents/movies` |
| Sonarr root folder | `/data/library/tv` |
| Radarr root folder | `/data/library/movies` |
| qBittorrent `lidarr` category save path | `/data/torrents/music` |
| Lidarr root folder | `/data/library/music` |
| Jellyfin shows library | `/data/library/tv` |
| Jellyfin movies library | `/data/library/movies` |
| Navidrome music library | `/music` |

Never configure a host path such as `/srv/media/data/...` inside an app. Do not
add a remote path mapping: all four importing containers already agree on the
same `/data` paths.

## Single-instance caveat

This stack currently has one Sonarr and one Radarr. That is reasonable while it
is primarily anime. TRaSH recommends separate anime instances when also
managing a substantial conventional TV/movie library, because anime quality
size definitions are instance-wide and anime profiles have specialized merged
qualities and scoring.

If the server becomes mixed-use, add separate `sonarr-anime` and
`radarr-anime` services before syncing anime quality definitions. Separate
root folders, download categories, ports, appdata, and Recyclarr instance
entries as well.

## Check the mounts and permissions

```sh
sudo docker compose exec sonarr sh -c \
  'touch /data/torrents/tv/.write-test && rm /data/torrents/tv/.write-test'
sudo docker compose exec radarr sh -c \
  'touch /data/torrents/movies/.write-test && rm /data/torrents/movies/.write-test'
sudo docker compose exec jellyfin test -r /data/library
sudo docker compose exec navidrome test -r /music
```

Reference: [TRaSH hardlinks and atomic moves](https://trash-guides.info/File-and-Folder-Structure/Hardlinks-and-Instant-Moves/).
