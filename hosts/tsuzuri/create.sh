#!/usr/bin/env bash
# Create tsuzuri on ardelia. Refuse to replace existing domains or disks.
set -euo pipefail

if [[ ${1:-} == --help ]]; then
  echo 'Usage: sudo bash hosts/tsuzuri/create.sh'
  exit 0
fi
[[ $# == 0 && $EUID == 0 ]] || { echo 'Run as root without arguments.' >&2; exit 1; }
[[ $(hostname -s) == ardelia ]] || { echo 'Create tsuzuri only on ardelia.' >&2; exit 1; }
for tool in virt-install virsh qemu-img cloud-localds curl sha512sum flock; do
  command -v "$tool" >/dev/null || { echo "Missing required tool: $tool" >&2; exit 1; }
done
exec 9>/run/lock/create-tsuzuri.lock
flock -n 9 || { echo 'Another tsuzuri creation is running.' >&2; exit 1; }
export LIBVIRT_DEFAULT_URI=qemu:///system
export LC_ALL=C
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
disk=/var/lib/libvirt/images/tsuzuri.qcow2
if virsh dominfo tsuzuri >/dev/null 2>&1; then
  echo 'tsuzuri already exists; leaving it unchanged.'
  exit 0
fi
virsh nwfilter-dumpxml tsuzuri-isolation >/dev/null || {
  echo 'Apply the vm-network-filters service on ardelia before creating the VM.' >&2
  exit 1
}
[[ ! -e $disk ]] || { echo "Refusing to overwrite $disk." >&2; exit 1; }
if ! virsh net-info default | awk '$1 == "Active:" && $2 == "yes" { active=1 } END { exit !active }'; then
  echo 'Start the default libvirt network before creating tsuzuri.' >&2
  exit 1
fi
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
qemu-img resize "$disk" 100G
seed=/var/lib/libvirt/boot/tsuzuri-seed.iso
printf 'instance-id: tsuzuri\nlocal-hostname: tsuzuri\n' > "$work_dir/meta-data"
cloud-localds "$seed" "$script_dir/user-data.yaml" "$work_dir/meta-data"
virt-install --name tsuzuri \
  --memory 12288 --vcpus 8 --cpu host-passthrough \
  --osinfo debian13 --boot uefi --import \
  --disk "path=$disk,format=qcow2,bus=virtio,discard=unmap" \
  --network network=default,model=virtio,filterref.filter=tsuzuri-isolation \
  --memballoon model=virtio,freePageReporting=on \
  --channel unix,target.type=virtio,target.name=org.qemu.guest_agent.0 \
  --graphics none --video virtio --console pty,target.type=serial \
  --disk "path=$seed,device=cdrom,readonly=on" \
  --autostart --noautoconsole

echo 'tsuzuri is booting. Follow hosts/tsuzuri/README.md to enroll Tailscale and verify isolation.'
