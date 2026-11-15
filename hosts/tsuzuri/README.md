# Create tsuzuri

Create a Debian VM on ardelia with 8 vCPUs, 12 GiB RAM and a thin-provisioned
100 GiB disk. Discard releases unused blocks back to ardelia. Monitor free space
on the host: the VM's remaining guest capacity does not reserve host storage.

Before creating it:

- Configure `tag:tsuzuri` in Tailscale. Allow perlica to reach SSH and the T3
  port, and remove any policy rules that let tsuzuri reach other tailnet nodes.
- Rebuild ardelia to install `vm-network-filters`. The libvirt filter blocks
  private IPv4 destinations and IPv6 outside Tailscale, while allowing DHCP,
  DNS through `192.168.122.1`, and public IPv4 internet access. It is attached
  only to tsuzuri and cannot be changed by root inside the VM.
- Check that libvirt's default network is active with `virsh net-info default`.

Run from the repository on ardelia:

```sh
nix shell nixpkgs#virt-manager nixpkgs#qemu nixpkgs#libvirt nixpkgs#cloud-utils nixpkgs#curl
sudo env "PATH=$PATH" bash hosts/tsuzuri/create.sh
```

The script verifies the Debian image's SHA512 checksum and refuses to overwrite
an existing VM or disk. If creation fails after allocating the disk, inspect the
disk before manually removing it and retrying. The cloud-init seed remains at
`/var/lib/libvirt/boot/tsuzuri-seed.iso` so it is available across restarts.

The VM uses UEFI firmware and virtio VGA, matching uoacys. Its display is
disabled; administration uses SSH or the serial console.

## Enroll Tailscale

On ardelia, wait for cloud-init through the guest agent:

```sh
sudo virsh -c qemu:///system qemu-agent-command tsuzuri \
  '{"execute":"guest-exec","arguments":{"path":"/usr/bin/cloud-init","arg":["status","--wait"],"capture-output":true}}'
```

This returns a PID. Retrieve its result with `guest-exec-status`, using that PID:

```sh
sudo virsh -c qemu:///system qemu-agent-command tsuzuri \
  '{"execute":"guest-exec-status","arguments":{"pid":123}}'
```

Wait for `exited: true` and exit code 0. Decode `out-data` and `err-data` with
`base64 -d`. Then launch Tailscale login through the same interface:

```sh
sudo virsh -c qemu:///system qemu-agent-command tsuzuri \
  '{"execute":"guest-exec","arguments":{"path":"/usr/bin/tailscale","arg":["up","--advertise-tags=tag:tsuzuri","--accept-routes=false","--ssh=false","--timeout=60s"],"capture-output":true}}'
```

Read that command's result as above and open the login URL. Assign the tag when
approving it. If login times out, rerun the command. No pre-auth key is embedded
in cloud-init. The QEMU guest agent remains the recovery path if enrollment fails.

## Verify before migrating

From perlica, SSH to `jamesblair@tsuzuri`. Check:

```sh
cloud-init status --long
free -h
nproc
sudo ufw status verbose
swapon --show
systemctl is-active qemu-guest-agent tailscaled
sudo sshd -T | grep -E 'passwordauthentication|kbdinteractiveauthentication|permitrootlogin'
```

Expect 8 CPUs, approximately 12 GiB RAM, active zram and disabled SSH password
and root login. Test connections to known open ports on ardelia's LAN and
Tailscale addresses; both must fail. Check that GitHub and package downloads
still work. On ardelia, check `virsh dumpxml tsuzuri` for
`freePageReporting='on'` and no host filesystem mounts. Check
`virsh dominfo tsuzuri` for autostart enabled.

Only then clone dotfiles to `~/dotfiles` and run `scripts/install.sh` inside the
VM. Keep ardelia's tools and T3 state until the migration has been tested.

## Install T3 Code

After `scripts/install.sh` completes, run as `jamesblair` inside tsuzuri:

```sh
bash ~/dotfiles/hosts/tsuzuri/install-t3.sh
```

This installs the official CLI and its systemd user service, enables lingering,
and binds port 3773 to tsuzuri's Tailscale IPv4 address. If that address changes,
rerun the script and restart the service with `t3 service restart`.

From your SSH session, run `t3 pair` and paste the generated pairing URL into
**Add environment** in perlica's T3 app. Keep the URL private. Authenticate
GitHub and the providers inside tsuzuri before testing agent work. Add tsuzuri's
public SSH key to GitHub as a signing key as well as an authentication key
before checking signed commits.
