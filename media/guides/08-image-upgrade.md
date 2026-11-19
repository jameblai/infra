# Deploy the November 2026 image update

No separate migration command is needed for the default SQLite databases used
by this stack. Prowlarr 2.6.5 → 3.0.2 and Radarr 6.4.4 → 7.0.3 run database
migrations at startup. Radarr's migration 243 converts existing movie-file
media info, so allow extra time on the first start with a large library.
If you configured an external PostgreSQL database outside this repository,
check its version before upgrading: these releases require PostgreSQL 15 or newer.

Jellyfin 12.2 → 12.4 and Recyclarr 8.8.0 → 8.8.1 have no documented manual
migration steps. qBittorrent and Sonarr retain their application versions;
their LinuxServer builds and the Python base image receive refreshed pins.
Gluetun remains pinned to a master build, now `fe0d5d7`, preserving the
port-forwarding support and WireGuard teardown fix required by this stack.

## Back up before starting the new images

1. Stop the stack through `sudo systemctl stop media.service`. Confirm
   `sudo docker compose ps --status running` lists no running services;
   if necessary, run `sudo docker compose stop` before copying databases.
2. Back up `/srv/media/appdata` while the containers are stopped. Keep the
   previous Compose revision with the backup. Back up external databases
   separately if you use them.
3. Update the server checkout to the merged revision. Run
   `sudo docker compose config --quiet`.
4. Pull the new images with `sudo docker compose pull`.
5. Start the stack with `sudo systemctl start media.service`.
6. Check `sudo docker compose ps` and
   `sudo docker compose logs --tail=100 prowlarr radarr jellyfin` for successful
   startup and migration errors. Avoid interrupting database migrations.
7. Complete the [validation checks](07-validation.md), including VPN leak
   protection, forwarded-port synchronization, application connections,
   Recyclarr sync, and Jellyfin playback.

Upgrade and verify individual services in turn if deploying without the
systemd service. When recreating Gluetun, recreate qBittorrent and port-sync
together so both use its new network namespace.

To roll back after a database migration, stop the containers and restore the
matching appdata backup and Compose revision together. If you use external
PostgreSQL databases, restore their matching pre-upgrade backups before
starting the old images too. Merely reverting the image pins can leave older
applications reading an incompatible database.

## Upstream references

- [Prowlarr 3.0.2 release notes](https://github.com/Prowlarr/Prowlarr/releases/tag/v3.0.2.5780)
- [Radarr 7.0.3 release notes](https://github.com/Radarr/Radarr/releases/tag/v7.0.3.10918)
- [Radarr media-info migration](https://github.com/Radarr/Radarr/blob/v7.0.3.10918/src/NzbDrone.Core/Datastore/Migration/243_mediainfo_multiple_streams.cs)
- [Jellyfin 12.3 release notes](https://github.com/jellyfin/jellyfin/releases/tag/v12.3)
- [Jellyfin 12.4 release notes](https://github.com/jellyfin/jellyfin/releases/tag/v12.4)
- [Recyclarr 8.8.1 release notes](https://github.com/recyclarr/recyclarr/releases/tag/v8.8.1)
