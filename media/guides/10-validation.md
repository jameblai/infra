# End-to-end validation

Validate with one small, legitimately accessible anime episode and one movie
before enabling broad automatic searches.

## Configuration checks

- Prowlarr tests all three application connections successfully.
- At least one anime indexer is synchronized and tests successfully in Sonarr
  and Radarr.
- Sonarr, Radarr, and Lidarr test qBittorrent at `gluetun:8080` successfully.
- Sonarr has root `/data/library/tv` and category `sonarr`.
- Radarr has root `/data/library/movies` and category `radarr`.
- Lidarr has root `/data/library/music` and category `lidarr`.
- slskd writes completed downloads to `/downloads/complete`.
- Gluetun's control server lists two forwarded ports:
  `sudo docker compose exec -T gluetun wget -qO-
  http://127.0.0.1:8000/v1/portforward`.
- slskd's Soulseek listen port (WebUI or `GET /api/v0/options`) equals the
  first forwarded port; qBittorrent's `listen_port` (WebUI or
  `/api/v2/app/preferences`) equals the second, bound to `tun0`.
- Soularr can reach Lidarr at `http://lidarr:8686` and slskd at
  `http://gluetun:5030`.
- Both apps show `[Anime] Remux-1080p` with TRaSH custom formats and scores.
- New Sonarr titles use series type `Anime`.
- Jellyfin has separate Shows and Movies libraries.
- Navidrome indexes the music library mounted at `/music`.

## Test a release decision

Use `Interactive Search` in Sonarr/Radarr. Inspect several results and confirm:

- rejected raws, low-quality groups, unwanted dubs, or AV1 releases explain the
  expected custom-format rejection;
- good release groups receive the expected tier score;
- dual audio is preferred only to the degree configured;
- size limits are reasonable for the specific title.

Interactive search is the quickest way to distinguish a profile problem from
an indexer/category problem.

## Verify import and hardlinks

After qBittorrent completes and Sonarr/Radarr imports, identify the source and
library paths on the host and compare inode numbers:

```sh
stat -c '%d:%i %h %n' \
  /srv/media/data/torrents/tv/path/to/episode.mkv \
  /srv/media/data/library/tv/path/to/episode.mkv
```

Both files should have the same device and inode; the link count should be at
least `2`. Repeat with a Radarr movie. Different inodes mean the import copied
instead of hardlinking—check mounts, filesystem boundaries, permissions, and
`Use Hardlinks instead of Copy`.

## Verify playback

In Jellyfin, scan the Shows and Movies libraries, then:

1. Confirm the series/movie is matched correctly.
2. Check season, absolute number, special, audio, and subtitle metadata.
3. Direct Play on a capable client.
4. Force one transcode and confirm hardware acceleration in the dashboard.

In Navidrome, wait for the initial scan, then:

1. Confirm artist, album, disc, track, compilation, genre, and artwork metadata.
2. Play one lossless track, one lossy track, and any unusual formats in use.
3. Add a small Lidarr import and confirm it appears after a scan.
4. Confirm `/data/backups` contains scheduled database backups after the first
   03:00 UTC run.

## Verify the VPN boundary

Finally repeat the repository's Gluetun leak and recovery tests. Confirm that
qBittorrent cannot reach the internet while the VPN is down and that Sonarr and
Radarr reconnect to `gluetun:8080` after Gluetun recovers.

Then verify port rotation handling: restart Gluetun and confirm within about
a minute that the control server reports two new ports, slskd logs that the
VPN client is connected with the new first port, `port-sync` logs the
qBittorrent update to the new second port, and both apps hold distinct
ports. While the VPN is down, qBittorrent must sit at `listen_port` 0 on
`lo` and slskd must show Soulseek disconnected; both must reconverge
without manual steps once the tunnel is back.

Once all checks pass, enable normal monitoring and the Recyclarr schedule.
