# Uoacys network isolation

Ardelia's `vm-network-filters` systemd service installs the shared rules in
`modules/nixos/vm-isolation.xml`, then the per-VM filter definitions.
`uoacys-isolation` references that shared baseline; it has no extra exceptions.
Filter UUIDs are retained in source so repeated definitions update the existing
filters rather than attempting to create conflicting ones.

The existing domain's network interface now contains:

```xml
<filterref filter='uoacys-isolation'/>
```

Preserve this reference when recreating or editing the domain. Nix installs the
filter definitions; libvirt's persistent domain XML stores the attachment.
The `uoacys/infra` repository continues to manage applications inside the guest.

The baseline permits DHCP, DNS through `192.168.122.1`, and public IPv4 internet
access. It blocks other private IPv4 destinations and IPv6 on the virtual NIC.
Tailscale policy separately controls traffic inside its encrypted connections.
Direct Tailscale connections to LAN peers can fall back to relay connections
because private underlay destinations are blocked.

The filter was attached to the running guest without rebooting it. DHCP-only
address learning was refreshed with `dhcpcd -n enp1s0` through the QEMU guest
agent. The original domain and interface definitions are saved on ardelia under
`/tmp/uoacys-network-filter/`. Guest-agent access is independent of networking.

Verified after attachment and after repeating the filter installer:

- Direct SSH connections from uoacys to ardelia's bridge and LAN addresses,
  and to tsuzuri's NAT address, fail.
- Public HTTPS, the Headscale endpoint, and read access to the S3 restic
  repository work.
- All containers remain running; containers with health checks remain healthy.
- The public SSO, CTFd, Listmonk, Outline and Kaneo endpoints return their
  pre-change HTTP statuses through Cloudflare Tunnel.
- Uoacys retains Tailscale SSH and `tag:prod`. Tsuzuri's T3 endpoint remains
  reachable and its internet access works.

The GitHub deployment workflow was not triggered. Headscale connectivity and
Tailscale SSH configuration were checked, but a fresh CI-to-VM SSH session was
not exercised because no CI peer was connected during verification.
