# Prowlarr

Prowlarr manages indexers and synchronizes them to Sonarr and Radarr. It does
not configure their download clients, root folders, or quality profiles.

## Add the applications

In `Settings > Apps`, add Sonarr:

| Field | Value |
| --- | --- |
| Prowlarr Server | `http://prowlarr:9696` |
| Sonarr Server | `http://sonarr:8989` |
| API Key | Sonarr `Settings > General > Security > API Key` |
| Sync Level | `Full Sync` |

Add Radarr similarly with server `http://radarr:7878` and its API key.
Container-to-container traffic stays on the private Docker network, so the
public Tailscale HTTPS names are neither needed nor preferred here.

`Full Sync` lets Prowlarr own the synchronized indexer settings and categories.
Edits made to those indexers directly in Sonarr/Radarr may be overwritten on a
later Prowlarr sync. Test both app entries and then select `Sync App Indexers`.

## Add anime-capable indexers

Add only indexers for which you have legitimate access and permission. For
anime, Nyaa-compatible Torznab indexers are commonly useful. Configure the
categories exposed by each indexer rather than assuming every indexer uses the
same numbers.

For an indexer that exposes them, enable:

- anime TV/episodes for Sonarr;
- anime movies for Radarr;
- `Anime English-Translated` when you want English subtitles/audio;
- exclude raws when English accessibility is required.

The exact labels are indexer definitions, not universal Prowlarr settings. Use
an interactive search to confirm that a known release appears in the expected
app before adding more indexers.

## Priorities and query limits

- Give the most reliable anime indexer the lower numeric priority.
- Set minimum seeders conservatively; obscure and older anime can have small
  swarms.
- Respect API and grab limits. TRaSH has a dedicated
  [limited-API indexer guide](https://trash-guides.info/Prowlarr/prowlarr-setup-limited-api/).
- Avoid duplicate feeds that return the same releases under different names.

## Verify synchronization

After syncing, check `Settings > Indexers` in both Sonarr and Radarr. Each
Prowlarr-managed indexer should test successfully. If a test fails, check the
Prowlarr event/log entry first; do not work around Docker DNS with public URLs.

Reference: [Prowlarr Quick Start Guide](https://wiki.servarr.com/en/prowlarr/quick-start-guide).
