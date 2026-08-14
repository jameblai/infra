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
- `Tools > Options > Web UI`: enable **Bypass authentication for clients on
  localhost**. Gluetun uses the localhost API to synchronize Proton VPN's
  forwarded port.
- Disable UPnP/NAT-PMP in qBittorrent; Gluetun owns networking.
- Keep seeding rules appropriate for the trackers you use. Do not enable
  automatic deletion before Sonarr/Radarr have imported the files.

## Proton VPN port forwarding

Set `VPN_PORT_FORWARDING=on` in `/srv/media/secrets/vpn.env`. Gluetun selects a
compatible Proton VPN server, obtains its randomly assigned port, and updates
qBittorrent through the WebUI API. When the VPN disconnects, Gluetun binds
qBittorrent to loopback until a new forwarded port is available.

Do not set a fixed `TORRENTING_PORT` or publish the torrent port through Docker.
The public port belongs to the Proton VPN tunnel and can change whenever the
tunnel reconnects.

After recreating Gluetun and qBittorrent, verify that the forwarded port and
qBittorrent listening port match:

```sh
sudo docker compose exec -T gluetun cat /tmp/gluetun/forwarded_port
sudo docker compose exec -T gluetun \
  wget -qO- http://127.0.0.1:8080/api/v2/app/preferences \
  | jq '{listen_port,current_network_interface,random_port,upnp}'
```

The first command's port must equal `listen_port`, and
`current_network_interface` should be `tun0` while the VPN is connected.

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
