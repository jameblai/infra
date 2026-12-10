#!/usr/bin/env bash
exec bash "$(dirname -- "${BASH_SOURCE[0]}")/../create-vm.sh" tsuzuri "$@"
