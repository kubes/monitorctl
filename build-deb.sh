#!/bin/bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
version="$(awk -F': ' '/^Version:/ {print $2}' "$here/packaging/DEBIAN/control")"
install -Dm755 "$here/monitorctl" "$here/packaging/usr/bin/monitorctl"
dpkg-deb --root-owner-group --build "$here/packaging" "$here/monitorctl_${version}_all.deb"
