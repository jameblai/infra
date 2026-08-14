# Recyclarr automation

This repository defines Recyclarr v8 in `compose.yaml` and keeps its managed
anime policy in `recyclarr.yml`. Recyclarr synchronizes current TRaSH
quality definitions, guide-backed profiles, custom formats and scores, naming,
and Proper/Repack handling into Sonarr and Radarr.

The commands below are intentionally manual. Review each preview before running
the corresponding sync.

## Compatibility with the NixOS media service

The NixOS configuration in `~/dotfiles` runs this checkout as one Docker
Compose project through `media.service`. The Recyclarr service follows its
existing expectations:

- it uses UID `1000` and media GID `994`;
- persistent state is stored below `/srv/media/appdata`;
- secrets are stored below `/srv/media/secrets` and outside Git;
- no host port or Tailscale service is required;
- the final deployment is performed through `media.service`.

The NixOS tmpfiles rules do not currently create the Recyclarr appdata
directory or its secrets file. Create both before restarting `media.service`.
No change to `~/dotfiles` is required.

## Managed anime policy

The tracked `recyclarr.yml` creates and maintains:

| Application | Guide-backed profile | Profile TRaSH ID |
| --- | --- | --- |
| Sonarr | `[Anime] Remux-1080p` | `20e0fc959f1f1704bed501f23bdae76f` |
| Radarr | `[Anime] Remux-1080p` | `722b624f9af1e492284c4bc842153a38` |

Both instances use the anime quality definition and current guide-default
custom-format groups. Recyclarr has exclusive control of scores in these
profiles through `reset_unmatched_scores`.

Two preferences override the guide defaults:

| Preference | Score | Meaning |
| --- | ---: | --- |
| Anime Dual Audio | `101` | Prefer by roughly one release tier |
| Uncensored | `10` | Prefer within the same release tier |

These are preferences, not requirements. The profile minimum score remains at
the guide default, so a good subtitled release is still eligible when dual
audio is unavailable.

Recyclarr also enables recommended naming and sets Proper/Repack handling to
`Do Not Prefer`. That does not reject repacks; TRaSH custom formats and scores
decide whether a repack is an upgrade.

## 1. Create state and secrets

Create the persistent directory with the ownership expected by the Compose
service:

```sh
sudo install -d -o 1000 -g 994 -m 0770 /srv/media/appdata/recyclarr
```

Create the secrets file, then edit it without copying its values into this
repository:

```sh
sudo touch /srv/media/secrets/recyclarr.yml
sudo chown 1000:994 /srv/media/secrets/recyclarr.yml
sudo chmod 0600 /srv/media/secrets/recyclarr.yml
sudoedit /srv/media/secrets/recyclarr.yml
```

Enter the following YAML using the API keys from
`Settings > General > Security` in Sonarr and Radarr:

```yaml
sonarr_anime_base_url: http://sonarr:8989
sonarr_anime_api_key: replace-with-sonarr-api-key
radarr_anime_base_url: http://radarr:7878
radarr_anime_api_key: replace-with-radarr-api-key
```

The names follow Recyclarr's implicit
`<instance>_base_url`/`<instance>_api_key` convention. They must continue to
match the `sonarr_anime` and `radarr_anime` instance names in the tracked
policy.

## 2. Back up the applications

Before the first sync, create backups from `System > Backup > Backup Now` in
both Sonarr and Radarr.

Removing Recyclarr later does not undo synchronized settings. Restore these
backups if the initial result is not acceptable.

## 3. Validate and preview

From this repository:

```sh
sudo docker compose config --quiet
sudo docker compose run --rm recyclarr config list local
sudo docker compose run --rm recyclarr sync sonarr --preview --log debug
sudo docker compose run --rm recyclarr sync radarr --preview --log debug
```

Review every profile creation, score, quality merge, size limit, naming change,
and unmatched-score reset. Preview mode reads the current Starr configuration
but does not write changes.

## 4. Apply one application at a time

Apply Sonarr first:

```sh
sudo docker compose run --rm recyclarr sync sonarr
```

In Sonarr, assign the existing anime series from `Any` to
`[Anime] Remux-1080p`. Use Interactive Search on one episode and inspect its
accepted/rejected reasons and custom-format scores.

When Sonarr behaves as expected, apply Radarr:

```sh
sudo docker compose run --rm recyclarr sync radarr
```

Confirm the new Radarr profile and scores. When adding the first anime film,
select `[Anime] Remux-1080p` and validate it with Interactive Search before
downloading.

## 5. Enable scheduled synchronization

The Compose service runs Recyclarr every Sunday at 04:00 UTC. Once both manual
syncs are validated, restart the NixOS-managed stack so `media.service` owns the
complete deployed Compose project:

```sh
sudo systemctl restart media.service
sudo systemctl status media.service --no-pager
sudo docker compose ps recyclarr
```

Recyclarr does not configure root folders, download clients, indexers, or
per-title profile assignments. It does not search, download, or rename existing
files.

References:

- [Recyclarr Docker installation](https://recyclarr.dev/guide/installation/docker/)
- [Recyclarr quality profiles](https://recyclarr.dev/reference/configuration/quality-profiles/)
- [Recyclarr value substitution](https://recyclarr.dev/reference/configuration/value-substitution/)
- [TRaSH Sonarr anime profile](https://trash-guides.info/Sonarr/sonarr-setup-quality-profiles-anime/)
- [TRaSH Radarr anime profile](https://trash-guides.info/Radarr/radarr-setup-quality-profiles-anime/)
