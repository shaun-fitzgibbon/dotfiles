#!/usr/bin/env bash
# First-boot setup for Ubuntu/Debian exe.dev VMs. Never enable token tracing.
set +x
set -euo pipefail

sudo_cmd=()
if [[ "$(id -u)" != 0 ]]; then
    sudo_cmd=(sudo -n)
fi

if ! command -v curl >/dev/null || ! command -v jq >/dev/null; then
    "${sudo_cmd[@]}" apt-get -o DPkg::Lock::Timeout=120 update
    "${sudo_cmd[@]}" env DEBIAN_FRONTEND=noninteractive \
        apt-get -o DPkg::Lock::Timeout=120 install -y curl jq ca-certificates
fi

installer=""
trap 'unset ID_TOKEN; if [[ -n "$installer" ]]; then rm -f "$installer"; fi' EXIT
if ! command -v tailscale >/dev/null; then
    installer="$(mktemp)"
    curl -fsSL https://tailscale.com/install.sh -o "$installer"
    "${sudo_cmd[@]}" sh "$installer"
fi
"${sudo_cmd[@]}" systemctl enable --now tailscaled

EXE_WIF_URL=https://tailscale-wif.int.exe.xyz
META="$(curl --retry 5 --retry-delay 2 --retry-all-errors -fsS "$EXE_WIF_URL/metadata")"
CLIENT_ID="$(printf '%s' "$META" | jq -er '.client_id | select(type == "string" and length > 0)')"
TAGS="$(printf '%s' "$META" | jq -er '.tags // "tag:exe" | select(type == "string" and length > 0)')"
ID_TOKEN="$(curl -fsS "$EXE_WIF_URL/token" | jq -er '.token | select(type == "string" and length > 0)')"

"${sudo_cmd[@]}" tailscale up \
    --client-id="${CLIENT_ID}?ephemeral=true&preauthorized=true" \
    --id-token="$ID_TOKEN" \
    --advertise-tags="$TAGS"
unset ID_TOKEN

tailscale status --json | jq -e '
    if .BackendState == "Running" and ((.TailscaleIPs // []) | length > 0)
    then {state: .BackendState, ips: .TailscaleIPs, hostname: .Self.HostName}
    else error("Tailscale did not reach Running with an assigned IP")
    end
'
