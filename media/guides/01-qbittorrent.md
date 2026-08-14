# qBittorrent

qBittorrent shares Gluetun's network namespace in this stack. Sonarr and Radarr
must therefore connect to the hostname `gluetun` on port `8080`, not to a
`qbittorrent` hostname.

## Initial settings

Open the qBittorrent WebUI through its Tailscale HTTPS service and set:

- `Tools > Options > Downloads > Default Save Path`:
  `/data/torrents`
- `Tools > Options > Downloads > Keep incomplete torrents in`:
  `/data/torrents/incomplete` (optional; create it first)
- `Tools > Options > Web UI`: set a strong username and password.
- Disable UPnP/NAT-PMP in qBittorrent; Gluetun owns networking.
- Keep seeding rules appropriate for the trackers you use. Do not enable
  automatic deletion before Sonarr/Radarr have imported the files.

## Categories

Create these categories under `Categories > Add category`:

| Category | Save path |
| --- | --- |
| `sonarr` | `/data/torrents/tv` |
| `radarr` | `/data/torrents/movies` |

Use exactly these category names later in the Starr apps. Category-specific
paths prevent anime series and movies from sharing an import queue.

## Network check

From Sonarr and Radarr, `gluetun:8080` should be reachable:

```sh
sudo docker compose exec sonarr curl -fsS -o /dev/null http://gluetun:8080
sudo docker compose exec radarr curl -fsS -o /dev/null http://gluetun:8080
```

An HTTP authentication response still proves the route is working. A connection
failure means the Gluetun health, firewall input port, or Compose network needs
attention.

Keep the existing VPN leak tests from the repository `README.md`; the media
configuration does not replace them.
