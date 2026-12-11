#!/usr/bin/env bash
set -euo pipefail

[[ $# -ge 2 ]] || { echo 'Usage: bash hosts/guest-exec.sh <vm> <command>' >&2; exit 1; }
vm=$1; shift
export LIBVIRT_DEFAULT_URI=qemu:///system

request=$(jq -nc --arg c "$*" '{execute: "guest-exec", arguments: {path: "/bin/sh", arg: ["-c", $c], "capture-output": true}}')
pid=$(virsh qemu-agent-command "$vm" "$request" | jq -r '.return.pid')
[[ $pid =~ ^[0-9]+$ ]] || { echo "guest-exec failed on $vm" >&2; exit 1; }

for _ in $(seq 60); do
  status=$(virsh qemu-agent-command "$vm" "{\"execute\":\"guest-exec-status\",\"arguments\":{\"pid\":$pid}}")
  [[ $(jq -r '.return.exited' <<<"$status") == true ]] && break
  sleep 1
done
[[ $(jq -r '.return.exited' <<<"$status") == true ]] || { echo "Command still running on $vm after 60s" >&2; exit 1; }

jq -r '.return["out-data"] // empty' <<<"$status" | base64 -d
jq -r '.return["err-data"] // empty' <<<"$status" | base64 -d >&2
exit "$(jq -r '.return.exitcode // 0' <<<"$status")"
