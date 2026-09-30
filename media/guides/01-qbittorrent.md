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
  localhost**. `port-sync` uses the localhost API to synchronize Proton VPN's
  forwarded port.
- Disable UPnP/NAT-PMP in qBittorrent; Gluetun owns networking.
- Keep seeding rules appropriate for the trackers you use. Do not enable
  automatic deletion before Sonarr/Radarr have imported the files.

## Proton VPN port forwarding

Set `VPN_PORT_FORWARDING=on` in `/srv/media/secrets/vpn.env`. Gluetun selects a
compatible Proton VPN server and obtains two randomly assigned ports
(`VPN_PORT_FORWARDING_PORTS_COUNT=2` in `compose.yaml`): slskd's native
integration takes the first, qBittorrent takes the second.

Gluetun requests those ports over NAT-PMP through the tunnel, and Proton
only honors NAT-PMP for credentials generated with it enabled. If port
forwarding already works today (one port arrives), your key already has the
permission and the second port needs nothing further -- skip the rest of
this paragraph. Otherwise, regenerate the WireGuard configuration at
`account.proton.me` (VPN → WireGuard configuration) with **NAT-PMP (Port
Forwarding)** ticked under VPN options, then copy the new `PrivateKey` (and
addresses) into `/srv/media/secrets/vpn.env` (mode `0600`). Without this,
the gateway refuses the requests: Gluetun yields no ports, `port-sync`
fail-closes qBittorrent to loopback, and slskd never logs into Soulseek at
all (it waits for a port that never arrives). Not to be confused with the
separate Moderate NAT option, which is not needed.

The `port-sync` service reconciles qBittorrent every 30 seconds: it reads the
second port from Gluetun's control server and pushes it through the WebUI API
as `listen_port` (bound to `tun0`, with UPnP/NAT-PMP off). When no forwarded
port is available, it binds qBittorrent to loopback with `listen_port` 0
until a port returns. Because it polls continuously, it also recovers from
startup races, qBittorrent restarts, and port rotations without manual steps.

Do not set a fixed `TORRENTING_PORT` or publish the torrent port through Docker.
The public ports belong to the Proton VPN tunnel and change whenever the
tunnel reconnects. Assignment by index is stable across rotations: slskd
always takes the first port, qBittorrent always the second.

After recreating the stack, verify that both forwarded ports exist and that
each app holds its own:

```sh
sudo docker compose exec -T gluetun \
  wget -qO- http://127.0.0.1:8000/v1/portforward
sudo docker compose exec -T gluetun \
  wget -qO- http://127.0.0.1:8080/api/v2/app/preferences \
  | jq '{listen_port,current_network_interface,random_port,upnp}'
sudo docker compose logs port-sync --tail 20
```

The control-server reply must list two ports; qBittorrent's `listen_port`
must equal the second one, and `current_network_interface` should be `tun0`
while the VPN is connected. If only one port is listed, the landed server
likely lacks multi-port support: check `PORT_FORWARD_ONLY=on` and that the
WireGuard configuration was generated with NAT-PMP enabled.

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
