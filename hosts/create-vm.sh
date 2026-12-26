#!/usr/bin/env bash
set -euo pipefail

vm=${1:-}
# The VMs' memory adds up to more than ardelia has. Each returns free pages through
# freePageReporting, and zram on ardelia absorbs overlapping peaks.
cpu_shares=100
case "$vm" in
  asobi)
    memory=6144 vcpus=4 disk_size=50G lan_interface=eno1
    network="type=direct,source=$lan_interface,source_mode=bridge,model=virtio"
    ;;
  tsuzuri)
    memory=20480 vcpus=12 disk_size=100G filter=tsuzuri-isolation
    network=network=default,model=virtio,filterref.filter=$filter
    ;;
  kyoko)
    memory=8192 vcpus=4 cpu_shares=50 disk_size=200G filter=kyoko-isolation
    network=network=default,model=virtio,filterref.filter=$filter
    ;;
  *) echo 'Usage: bash hosts/create-vm.sh {asobi|kyoko|tsuzuri}' >&2; exit 1 ;;
esac
shift

if [[ ${1:-} == --help ]]; then
  echo "Usage (as root on ardelia): bash hosts/$vm/create.sh"
  exit 0
fi
[[ $# == 0 && $EUID == 0 ]] || { echo 'Run as root without arguments.' >&2; exit 1; }
[[ $(hostname -s) == ardelia ]] || { echo "Create $vm only on ardelia." >&2; exit 1; }
for tool in virt-install virsh qemu-img cloud-localds curl sha512sum flock; do
  command -v "$tool" >/dev/null || { echo "Missing required tool: $tool" >&2; exit 1; }
done
exec 9>"/run/lock/create-$vm.lock"
flock -n 9 || { echo "Another $vm creation is running." >&2; exit 1; }
export LIBVIRT_DEFAULT_URI=qemu:///system LC_ALL=C

if virsh dominfo "$vm" >/dev/null 2>&1; then
  echo "$vm already exists; leaving it unchanged."
  exit 0
fi

disk=/var/lib/libvirt/images/$vm.qcow2
[[ ! -e $disk ]] || { echo "Refusing to overwrite $disk." >&2; exit 1; }
if [[ $vm == asobi ]]; then
  [[ -e /sys/class/net/$lan_interface ]] || { echo "Missing LAN interface $lan_interface." >&2; exit 1; }
else
  virsh nwfilter-dumpxml "$filter" >/dev/null || {
    echo 'Apply the vm-network-filters service on ardelia before creating the VM.' >&2
    exit 1
  }
  if ! virsh net-info default | awk '$1 == "Active:" && $2 == "yes" { active=1 } END { exit !active }'; then
    echo "Start the default libvirt network before creating $vm." >&2
    exit 1
  fi
fi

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

mkdir -p /var/lib/libvirt/{images,boot}
qemu-img convert -f qcow2 -O qcow2 "$work_dir/$image" "$disk"
qemu-img resize "$disk" "$disk_size"
seed=/var/lib/libvirt/boot/$vm-seed.iso
printf 'instance-id: %s\nlocal-hostname: %s\n' "$vm" "$vm" > "$work_dir/meta-data"
hosts_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cloud-localds "$seed" "$hosts_dir/$vm/user-data.yaml" "$work_dir/meta-data"
virt-install --name "$vm" \
  --memory "$memory" --vcpus "$vcpus" --cpu host-passthrough --cputune shares="$cpu_shares" \
  --osinfo debian13 --boot uefi --import \
  --disk "path=$disk,format=qcow2,bus=virtio,discard=unmap" \
  --network "$network" \
  --memballoon model=virtio,freePageReporting=on \
  --channel unix,target.type=virtio,target.name=org.qemu.guest_agent.0 \
  --graphics none --video virtio --console pty,target.type=serial \
  --disk "path=$seed,device=cdrom,readonly=on" \
  --autostart --noautoconsole

echo "$vm is booting."
