#!/usr/bin/env bash
# Create asobi on ardelia. Refuse to replace existing domains or disks.
set -euo pipefail

if [[ ${1:-} == --help ]]; then
  echo 'Usage: sudo bash hosts/asobi/create.sh'
  exit 0
fi
[[ $# == 0 && $EUID == 0 ]] || { echo 'Run as root without arguments.' >&2; exit 1; }
[[ $(hostname -s) == ardelia ]] || { echo 'Create asobi only on ardelia.' >&2; exit 1; }
for tool in virt-install virsh qemu-img cloud-localds curl sha512sum flock; do
  command -v "$tool" >/dev/null || { echo "Missing required tool: $tool" >&2; exit 1; }
done
exec 9>/run/lock/create-asobi.lock
flock -n 9 || { echo 'Another asobi creation is running.' >&2; exit 1; }
export LIBVIRT_DEFAULT_URI=qemu:///system
export LC_ALL=C
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
disk=/var/lib/libvirt/images/asobi.qcow2
lan_interface=eno1
if virsh dominfo asobi >/dev/null 2>&1; then
  echo 'asobi already exists; leaving it unchanged.'
  exit 0
fi
[[ ! -e $disk ]] || { echo "Refusing to overwrite $disk." >&2; exit 1; }
[[ -e /sys/class/net/$lan_interface ]] || { echo "Missing LAN interface $lan_interface." >&2; exit 1; }
# Use generic: Debian currently does not publish genericcloud in every release.
image=debian-13-generic-amd64.qcow2
image_url=https://cloud.debian.org/images/cloud/trixie/latest
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
curl -fL --retry 3 "$image_url/$image" -o "$work_dir/$image"
curl -fsSL --retry 3 "$image_url/SHA512SUMS" -o "$work_dir/SHA512SUMS"
(
  cd "$work_dir"
  awk -v image="$image" '$2 == image' SHA512SUMS > image.sha512
  sha512sum --check --strict image.sha512
)
mkdir -p /var/lib/libvirt/images
# Thin disk with no backing file; discard can release unused host storage.
qemu-img convert -f qcow2 -O qcow2 "$work_dir/$image" "$disk"
qemu-img resize "$disk" 50G
seed=/var/lib/libvirt/boot/asobi-seed.iso
printf 'instance-id: asobi\nlocal-hostname: asobi\n' > "$work_dir/meta-data"
cloud-localds "$seed" "$script_dir/user-data.yaml" "$work_dir/meta-data"
# Macvtap gives asobi its own LAN address for the router's 25565 forward.
# Ardelia and asobi cannot reach each other over it; admin goes through Tailscale.
virt-install --name asobi \
  --memory 6144 --vcpus 4 --cpu host-passthrough \
  --osinfo debian13 --boot uefi --import \
  --disk "path=$disk,format=qcow2,bus=virtio,discard=unmap" \
  --network "type=direct,source=$lan_interface,source_mode=bridge,model=virtio" \
  --memballoon model=virtio,freePageReporting=on \
  --channel unix,target.type=virtio,target.name=org.qemu.guest_agent.0 \
  --graphics none --video virtio --console pty,target.type=serial \
  --disk "path=$seed,device=cdrom,readonly=on" \
  --autostart --noautoconsole

echo 'asobi is booting. Follow hosts/asobi/README.md to set a password and enroll Tailscale.'
