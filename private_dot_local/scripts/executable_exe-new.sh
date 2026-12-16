#!/usr/bin/env bash
# Create a VM with the existing tag-attached Tailscale WIF integration.
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
remote="new --tag=tailscale-wif --setup-script=/dev/stdin"
for arg in "$@"; do
    case "$arg" in
        --setup-script|--setup-script=*)
            printf 'This helper reserves --setup-script for Tailscale enrollment.\n' >&2
            exit 1
            ;;
    esac
    # SSH joins command arguments; preserve spaces and literal quotes.
    quoted="${arg//\'/\'\\\'\'}"
    remote+=" '$quoted'"
done
exec ssh exe.dev "$remote" < "$script_dir/exe-tailscale-setup.sh"
