# Jellyfin for anime

Jellyfin should consume the organized library, not the download directories.
The existing read-only `/data/library` mount is appropriate and prevents the
media server from modifying files managed by Sonarr and Radarr.

## Initial setup

Open the Jellyfin Tailscale HTTPS service and complete the wizard:

- create a non-obvious administrator username and strong password;
- do not enable unauthenticated remote access;
- set the preferred metadata language and country;
- leave the public port behind the existing Tailscale service rather than
  publishing Jellyfin directly.

## Create separate libraries

Create two libraries under `Dashboard > Libraries`:

| Name | Content type | Folder |
| --- | --- | --- |
| Shows | Shows | `/data/library/tv` |
| Movies | Movies | `/data/library/movies` |

Do not use a mixed-content library. Keep metadata providers consistent with how
Sonarr/Radarr identify titles; the default providers are a good baseline. Add
specialized anime metadata plugins only to solve a demonstrated mismatch, then
test them on a few shows before changing the whole library.

Sonarr's recommended folders (`Series Name (year)/Season 01/...S01E01...`) fit
Jellyfin's show naming rules. Specials belong under `Season 00`; anime metadata
providers sometimes disagree about special numbering, so inspect these
manually when they appear in the wrong order.

## Subtitle and playback preferences

For each user:

- set Japanese as a preferred audio language if original audio is desired;
- set English as the preferred subtitle language;
- choose a subtitle mode that does not force subtitles on dubbed releases if
  that is your preference;
- test ASS/SSA styled subtitles on the actual playback clients. Unsupported
  subtitle rendering can trigger video transcoding.

Avoid server-wide assumptions about all anime being Japanese or all releases
having correctly tagged streams. Good release groups usually tag tracks well,
but user-level preferences are safer.

## Hardware acceleration

The Compose service already passes `/dev/dri` and supplementary groups `26`
and `303`. Verify those are the host `video`/`render` group IDs rather than
assuming they are portable:

```sh
getent group video
getent group render
sudo docker compose exec jellyfin ls -l /dev/dri
sudo docker compose exec jellyfin /usr/lib/jellyfin-ffmpeg/vainfo
```

For a supported Intel GPU, select Intel Quick Sync (preferred on modern Intel)
or VA-API under `Dashboard > Playback > Transcoding`, choose the render device,
and enable only codecs the GPU actually supports. Play a file that must
transcode and confirm the Jellyfin dashboard reports hardware transcoding.
Direct Play is still preferable when clients support the source codec, audio,
container, and subtitles.

## Scan behavior

Run one full library scan after the first Sonarr/Radarr imports. Thereafter,
Jellyfin's filesystem monitoring should notice imports. If not, use a scheduled
library scan; do not give Jellyfin write access merely to make scans work.

References:

- [Jellyfin TV show organization](https://jellyfin.org/docs/general/server/media/shows/)
- [Jellyfin hardware acceleration](https://jellyfin.org/docs/general/post-install/transcoding/hardware-acceleration/)
- [Jellyfin Intel GPU setup](https://jellyfin.org/docs/general/post-install/transcoding/hardware-acceleration/intel/)
