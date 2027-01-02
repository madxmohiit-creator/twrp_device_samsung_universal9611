#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Breez v1: writes ro.breez.* identification properties and declares them in plat_property_contexts.
# Intentionally does NOT override ro.miui.region, ro.product.locale, or persist.sys.timezone
# so Setup Wizard uses the donor EEA defaults and remains freely selectable.
set -Eeuo pipefail

prop="$HYOS_PARTITION_DIR/system/build.prop"
ctx="$HYOS_PARTITION_DIR/system/etc/selinux/plat_property_contexts"
[[ -f $prop && -f $ctx ]] || {
    printf 'Error: system build.prop or plat_property_contexts missing.\n' >&2
    exit 1
}

if ! grep -q '^ro\.breez\.' "$prop"; then
    cat >> "$prop" <<'EOF'

# Breez v1 ROM identity
ro.breez.name=Breez
ro.breez.version=Breez v1
ro.breez.maintainer=Anshul
ro.breez.device=SM-F415F
EOF
fi

if ! grep -q '^ro\.breez\.name ' "$ctx"; then
    cat >> "$ctx" <<'EOF'
ro.breez.name u:object_r:build_prop:s0 exact string
ro.breez.version u:object_r:build_prop:s0 exact string
ro.breez.maintainer u:object_r:build_prop:s0 exact string
ro.breez.device u:object_r:build_prop:s0 exact string
EOF
fi

printf -- '- Breez v1: stamped ro.breez.* (Maintainer: Anshul).\n' >&2
