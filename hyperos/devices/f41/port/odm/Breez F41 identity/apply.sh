#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Breez v1: replaces donor amethyst ODM marketing/model fields (Redmi Note 14 Pro+ / 24115RA8EC)
# with Samsung Galaxy F41 (SM-F415F). Runs at PRIORITY=920 (after HyperOS ODM properties).
# Leaves ro.product.odm.cert, fingerprints, and region/locale/timezone untouched so Setup Wizard works natively.
set -Eeuo pipefail

prop="$HYOS_PARTITION_DIR/etc/build.prop"
[[ -f $prop && ! -L $prop ]] || {
    printf 'Error: odm/etc/build.prop missing: %s\n' "$prop" >&2
    exit 1
}

tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT

grep -vE '^ro\.product\.odm\.(brand|device|manufacturer|model|name|marketname)=' "$prop" > "$tmp"
cat >> "$tmp" <<'EOF'

# Breez v1: Galaxy F41 (SM-F415F) identity
ro.product.odm.brand=samsung
ro.product.odm.manufacturer=samsung
ro.product.odm.device=f41
ro.product.odm.name=f41
ro.product.odm.model=SM-F415F
ro.product.odm.marketname=Galaxy F41
EOF

cat "$tmp" > "$prop"
printf -- '- Breez v1: ODM identity set to Galaxy F41 (SM-F415F).\n' >&2
