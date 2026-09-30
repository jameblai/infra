# Navidrome

Navidrome serves the music library managed by Lidarr. The container sees only
`/srv/media/data/library/music`, mounted read-only at `/music`; it cannot alter
the library or inspect TV, movies, and download directories.

## First start

Deploy the NixOS configuration first so `/srv/media/appdata/navidrome` exists
and the `navidrome` Tailscale Service points to loopback port `4533`. Then start
the container:

```sh
sudo docker compose up -d navidrome
sudo docker compose logs --follow navidrome
```

Open the Navidrome Tailscale HTTPS service and create the administrator account.
This is a personal, new installation, so no Jellyfin users, playlists, ratings,
or play history need to be migrated.

## Scan and metadata

Let the initial scan finish, then compare a few known albums against their
embedded tags. Check artists, album artists, disc and track numbers,
compilations, genres, dates, and artwork. Correct bad tags in the music files;
Navidrome treats those files as the source of library metadata.

To force a complete rescan:

```sh
sudo docker compose run --rm navidrome scan --full
```

Test one lossless track, one lossy track, embedded and external artwork, and any
unusual formats used by the collection. Confirm new Lidarr imports appear in
Navidrome after a scan.

## Backups

Navidrome creates a database backup every day at 03:00 UTC in
`/srv/media/appdata/navidrome/backups` and retains seven copies. These backups
contain Navidrome database state, not the music files or Compose configuration.

## Jellyfin cutover

Run Navidrome beside Jellyfin until the library and clients are confirmed.
Then remove the Music library from Jellyfin's administration UI. Keep Jellyfin
and its appdata because it continues to serve Shows and Movies.

References:

- [Navidrome Docker installation](https://www.navidrome.org/docs/installation/docker/)
- [Navidrome scan command](https://www.navidrome.org/docs/usage/admin/cli/scan/)
- [Navidrome automated backups](https://www.navidrome.org/docs/usage/admin/backup/)
