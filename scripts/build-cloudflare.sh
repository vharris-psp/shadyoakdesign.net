#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

dotnet_command="$(command -v dotnet || true)"
has_net_10=false
if [[ -n "$dotnet_command" ]] &&
   "$dotnet_command" --list-sdks | awk '{print $1}' | grep -q '^10\.0\.'; then
  has_net_10=true
fi

if [[ "$has_net_10" == false ]]; then
  dotnet_root="$repo_root/.cloudflare/dotnet"
  installer="$repo_root/.cloudflare/dotnet-install.sh"
  mkdir -p "$dotnet_root"
  curl --fail --silent --show-error --location \
    https://dot.net/v1/dotnet-install.sh \
    --output "$installer"
  chmod +x "$installer"
  "$installer" --version "10.0.100" --install-dir "$dotnet_root"
  dotnet_command="$dotnet_root/dotnet"
fi

rm -rf "$repo_root/artifacts/cloudflare"

"$dotnet_command" publish shadyoakdesign.net.csproj \
  --configuration Release \
  --property:CloudflareStaticBuild=true \
  --output artifacts/cloudflare
