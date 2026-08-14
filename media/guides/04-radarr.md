# Radarr for anime movies

Use the TRaSH `[Anime] Remux-1080p` profile for anime films. Do not put episodic
OVAs or specials in Radarr merely because they are feature-length; follow the
metadata provider's classification so Sonarr and Jellyfin agree.

## Add qBittorrent

In `Settings > Download Clients`, add qBittorrent:

| Field | Value |
| --- | --- |
| Host | `gluetun` |
| Port | `8080` |
| Use SSL | Off |
| URL Base | blank |
| Username/password | qBittorrent WebUI credentials |
| Category | `radarr` |

Test and save. Enable `Completed Download Handling`. Do not add a remote path
mapping.

## Media management

In `Settings > Media Management`:

- enable movie renaming;
- enable `Use Hardlinks instead of Copy`;
- set `Propers and Repacks` to `Do Not Prefer`;
- retain `/data/library/movies` as the root folder.

TRaSH naming keeps the movie title/year and non-recoverable release metadata,
including edition, quality, custom formats, audio/video information, and
release group. Let Recyclarr synchronize the exact current guide naming keys.

## Add an anime movie

Use:

| Field | Value |
| --- | --- |
| Root folder | `/data/library/movies` |
| Quality profile | `[Anime] Remux-1080p` |
| Minimum availability | Released (safe default) |
| Monitor | Movie Only |

The tracked `recyclarr.yml` uses TRaSH's default anime scoring plus Dual Audio `101` and
Uncensored `10`. Dual audio is therefore preferred by roughly one tier without
being required. A hard minimum can make rare movies impossible to grab, so the
profile minimum score remains at the guide default.

## Profile scope

The anime profile merges qualities so custom-format scores can choose between
anime release tiers. Do not manually reorder or unmerge it after Recyclarr
syncs. If you want WEB-only releases, create a separate profile rather than
altering the Recyclarr-managed profile in place.

TRaSH recommends a separate Radarr instance when one server manages both anime
and conventional films at scale. With this primarily-anime stack, a single
instance is a practical starting point.

Reference: [TRaSH Radarr anime profile](https://trash-guides.info/Radarr/radarr-setup-quality-profiles-anime/).
