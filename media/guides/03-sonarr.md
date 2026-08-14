# Sonarr for anime series

Use Sonarr v4's anime series type and the TRaSH `[Anime] Remux-1080p` profile.
Recyclarr should create and maintain the quality definition, profile, custom
formats, scores, and naming configuration; the root folder, download client,
and per-series choices remain manual.

## Add qBittorrent

In `Settings > Download Clients`, add qBittorrent:

| Field | Value |
| --- | --- |
| Host | `gluetun` |
| Port | `8080` |
| Use SSL | Off |
| URL Base | blank |
| Username/password | qBittorrent WebUI credentials |
| Category | `sonarr` |
| Post-import category | blank |
| Recent priority | Normal or High |
| Older priority | Normal |

Test and save. Enable `Completed Download Handling`. Do not add a remote path
mapping.

## Media management

In `Settings > Media Management`:

- enable episode renaming;
- enable `Use Hardlinks instead of Copy`;
- set `Propers and Repacks` to `Do Not Prefer` so TRaSH custom-format scores
  control them;
- retain `/data/library/tv` as the root folder.

Recyclarr can own the naming and Proper/Repack values. The current TRaSH anime
episode format preserves season/episode and absolute numbering, quality,
custom formats, codecs, audio languages, bit depth, and release group. This is
valuable non-recoverable data when rebuilding the library.

## Add an anime series

For every anime series select:

| Field | Value |
| --- | --- |
| Root folder | `/data/library/tv` |
| Series type | `Anime` |
| Quality profile | `[Anime] Remux-1080p` |
| Monitor | your preference |
| Season folder | enabled |

`Series type: Anime` is essential: Sonarr then searches both absolute and
season/episode numbering. Confirm the series and season mapping before using an
automatic search, especially for long-running shows and specials.

## Implemented preference policy

The guide profile targets the best overall release group, not necessarily dual
audio. The tracked `recyclarr.yml` adds these preferences:

- Anime Dual Audio: `101`, preferring it by roughly one release tier.
- Uncensored: `10`, preferring it within the same release tier.

These remain preferences rather than requirements. The following values are
useful when adjusting the policy later:

| Preference | Score | Effect |
| --- | ---: | --- |
| Anime Dual Audio | `10` | Weaker: prefer within the same release tier |
| Anime Dual Audio | `101` | Implemented: prefer roughly one tier higher |
| Anime Dual Audio | `2000` | Prefer over all normal tiers |
| Uncensored | `10` | Implemented: prefer within a tier |
| Uncensored | `101` | Prefer roughly one tier higher |
| 10bit | `0` | Neutral; rely on group tiers |

Do not set a minimum custom-format score of `2000` unless every accepted release
must be dual audio; that can leave episodes ungrabbed. Recyclarr customization
is covered in [Recyclarr automation](05-recyclarr.md).

Reference: [TRaSH Sonarr anime profile](https://trash-guides.info/Sonarr/sonarr-setup-quality-profiles-anime/).
