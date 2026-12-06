#!/usr/bin/env sh
set -e
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
MIRROR=https://github.com/stepchowfun/docuum/releases/download

dl()
{
    app=$1
    ver=$2
    os=$3
    arch=$4
    dotexe=${5:-}
    platform="${arch}-${os}"
    url="${MIRROR}/v${ver}/${app}-${platform}${dotexe}"
    lfile="${DIR}/${app}-${ver}-${platform}${dotexe}"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "bad or missing checksum for ${url}: '${sum}'" >&2
        exit 1
    fi
    rm -f "$lfile"
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    app=$1
    ver=$2
    printf "  '%s':\n" "$ver"
    # aarch64 binaries are published from 0.25.1 on
    dl "$app" "$ver" apple-darwin aarch64
    dl "$app" "$ver" apple-darwin x86_64
    dl "$app" "$ver" unknown-linux-gnu aarch64
    dl "$app" "$ver" unknown-linux-gnu x86_64
    dl "$app" "$ver" unknown-linux-musl aarch64
    dl "$app" "$ver" unknown-linux-musl x86_64
    dl "$app" "$ver" pc-windows-msvc aarch64 .exe
    dl "$app" "$ver" pc-windows-msvc x86_64 .exe
}

for v in "${@:-0.27.4}"; do
    dl_ver docuum "$v"
done
