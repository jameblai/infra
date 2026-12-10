# Media validation

Use a small, legitimately accessible download to test the full path. Run
host commands as root on ardelia.

- Prowlarr tests both app connections and syncs at least one working indexer.
- Sonarr and Radarr test their qBittorrent connection and a known release in
  Interactive Search. Confirm the chosen profile, category, and library root.
- Import one episode and one movie. Compare download and library files with
  `stat -c '%d:%i %h %n' <download> <library-file>`: same device and inode,
  link count at least two.
- In Jellyfin, confirm the right show/movie and playback. Test Direct Play
  and force one transcode; the dashboard must show hardware acceleration.

## VPN and port rotation

Before running downloads, verify the torrent client's egress IP is the VPN's,
not ardelia's WAN IP. During a controlled tunnel interruption, confirm internet
access fails through IPv4, IPv6, and DNS from the shared namespace. An HTTP
failure alone doesn't prove the boundary. Don't bring qBittorrent up on a
different network to troubleshoot it.

With Gluetun healthy:

```sh
docker exec media-gluetun-1 wget -qO- http://127.0.0.1:8000/v1/portforward
docker exec media-gluetun-1 wget -qO- http://127.0.0.1:8080/api/v2/app/preferences
docker logs --tail 20 media-port-sync-1
```

Gluetun should report one forwarded port. qBittorrent's `listen_port` must
match, `current_network_interface` must be `tun0`, and UPnP and random ports
must be off. With a reachable control server reporting no ports, port-sync
should bind qBittorrent to `lo`. If the control server is unreachable,
port-sync holds the last settings; Gluetun's firewall remains the leak barrier.

Repeat after restarting Gluetun and after a host reboot. Verify Sonarr and
Radarr reconnect, the forwarded port reconverges without manual changes, and
the Web UIs are still reachable only on the tailnet.
